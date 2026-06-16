package PAWDATTRIBUTES::AdminLLRequestHandler::procurementContractsProfileCatSettings

public object saveProcurementContractsProfileCatSettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	.PrgSession()
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		Assoc		ret
		
		if(	dataForSave )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'ProcurementContractsProfileCatSettings', Web.FromJSON( r.data ) )
			ret = Assoc{'ok':true, 'errMsg':''}
		else
			ret = Assoc{"ok":false, "errMsg":"Incorrect saved data"}
		end
		String		resultStr = $SSCOMMON.Utils.toJSON( ret )
		return		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
