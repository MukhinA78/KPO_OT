package KPOINTEGRATIONS::AdminLLRequestHandler::Reports

public object saveAdditionalReportsSettings inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = TRUE
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		string		strDataForSave = r.data
		dynamic		dataForSave = Web.FromJSON( strDataForSave )
		CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'AdditionalReportsParameters', dataForSave )
		String		resultStr = Web.ToJSON( assoc{ "ok":true } )
		return		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
