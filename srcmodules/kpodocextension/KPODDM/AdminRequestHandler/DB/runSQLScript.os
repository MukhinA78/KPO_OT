package KPODDM::AdminRequestHandler::DB

public object runSQLScript inherits KPODDM::AdminRequestHandler::DB::AdminRequestHandlerBaseDB
	override Boolean fEnabled = true
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .RunSQLScript(prgCtx, request.scriptName, .schemaName)
		
		$KPODDM.Utils.sendJSON(ctxOut, this, res)
		return Undefined
	end
end