package KPOMARKETING::AdminLLRequestHandler::WFClassificationSettings

public Object SaveWFClassListSettings inherits KPOMARKETING::AdminLLRequestHandler::KPOMarketingAdminRequestHandler
	
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx	 = .PrgSession();
		Assoc		savedSettings = Assoc{ 'classifications':web.fromJSON( request.classifications ) }
		Assoc		ret = Assoc{'ok':true, 'errMsg':''}
		String		sData = Str.ValueToString( savedSettings )
		Dynamic		res = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'KPOMARKETING', 'WFClassificationList', sData )
		
		if IsUndefined( res ) or IsError( res )
			ret = Assoc{'ok':false, 'errMsg':[KPOMARKETING_HTML_LABEL.SaveClassificationSettingsError]}
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end