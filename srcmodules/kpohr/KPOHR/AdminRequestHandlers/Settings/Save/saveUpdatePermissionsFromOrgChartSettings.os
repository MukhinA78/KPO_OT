package KPOHR::AdminRequestHandlers::Settings::Save

public Object saveUpdatePermissionsFromOrgChartSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		String		resultStr		
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		Assoc		result = Assoc{"ok": true, "errMsg":""}
		if(	dataForSave )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpohr', 'UpdatePermissionsFromOrgChartAgentSettings', Web.FromJSON( r.data ) );			
			result = Assoc{'ok':true, 'errMsg':''};
		else
			result = Assoc{"ok":false, "errMsg":"Incorrect saved data"};
		end
		resultStr = $SSCOMMON.Utils.toJSON( result );
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr );
	end
end
