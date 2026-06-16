package KPODDM::AdminRequestHandler::DB

public object dropDBSchema inherits KPODDM::AdminRequestHandler::DB::AdminRequestHandlerBaseDB
	override Boolean fEnabled = true
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .DropSchema(prgCtx, .schemaName)
		
		$KPODDM.Utils.sendJSON(ctxOut, this, res)
		return Undefined
	end
	
	private function Assoc DropSchema(Object prgCtx, String schemaName)
		Assoc DBObjectRegistry = .GetDBObjectRegistry(schemaName)
		List executedScripts = {}
		
		Integer i
		for i = Length(DBObjectRegistry) downto 1
			Assoc item = DBObjectRegistry.(i)
			
			Assoc res = .RunSQLScript(prgCtx, item.DeleteScriptName, schemaName)
			if !res.ok
				return $KPODDM.err("Failed to drop DB object %1 using script %2. Error: %3", {item.FullDBObjectName, item.DeleteScriptName, res.errMsg})
			end
			
			executedScripts = {@executedScripts, item.DeleteScriptName}
		end
		
		return $KPODDM.ok(executedScripts)
	end
end