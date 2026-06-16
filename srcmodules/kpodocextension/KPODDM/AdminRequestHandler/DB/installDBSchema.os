package KPODDM::AdminRequestHandler::DB

public Object installDBSchema inherits KPODDM::AdminRequestHandler::DB::AdminRequestHandlerBaseDB
	override Boolean fEnabled = true
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .InstallSchema(prgCtx, .schemaName)

		$KPODDM.Utils.sendJSON(ctxOut, this, res)
		return Undefined
	end
	
	private function Assoc InstallSchema(Object prgCtx, String schemaName)
		Assoc DBObjectRegistry = .GetDBObjectRegistry(schemaName)
		List executedScripts = {}
		
		Integer i
		Assoc res
		for i = 1 to Length(DBObjectRegistry)
			Assoc item = DBObjectRegistry.(i)

			res = .RunSQLScript(prgCtx, item.InstallScriptName, schemaName, /*transaction*/true)
			if !res.ok
				return $KPODDM.err("Failed to install DB object %1 using script %2. Error: %3", {item.FullDBObjectName, item.InstallScriptName, res.errMsg})
			end

			executedScripts = {@executedScripts, item.InstallScriptName}
		end

		// Миграции безопасные и идемпотентные, поэтому можно запускать после установки объектов
		Assoc serviceScripts = .GetServiceScriptRegistry()
		
		res = .RunSQLScript(prgCtx, serviceScripts.runMigrations, schemaName)
		if !res.ok
			return $KPODDM.err("KPODDM DB objects were installed, but migrations failed. Error: %1", res.errMsg)
		end
		
		executedScripts = {@executedScripts, serviceScripts.runMigrations}
		return $KPODDM.ok(executedScripts)
	end
end
