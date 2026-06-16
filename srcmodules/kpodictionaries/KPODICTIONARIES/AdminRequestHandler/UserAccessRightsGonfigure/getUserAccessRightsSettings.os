package KPODICTIONARIES::AdminRequestHandler::UserAccessRightsGonfigure

public object getUserAccessRightsSettings inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object prgCtx	= .PrgSession()
		string sqlStm = "select * from [KPO_DictsPerm] "
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm, false)
		if !res.ok
			return .err(ctxOut, res.errMsg)
		end
		
		return .ok(ctxOut, res.data)
	end
end