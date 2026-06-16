package PMEDOCATTACHMENTS::AdminRequestHandler::Request

public object saveSettings inherits PMEDOCATTACHMENTS::AdminRequestHandler::AdminRequestHandler
	override	List	fPrototype = { { 'updateRights', BooleanType, 0, FALSE, 0 }, { 'attachmentFolder', IntegerType, 0, FALSE, 0 } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession();
		Assoc		savedSettings = Assoc{ 'updateRights': r.updateRights, 'attachmentsFolderID':r.attachmentFolder, 'classifications':web.fromJSON( r.classifications ) }		
		Assoc		ret = Assoc{'ok':true, 'errMsg':''}
		String		sData = Str.ValueToString( savedSettings )
		Dynamic		res = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'PMEDOCATTACHMENTS', 'settings', sData )
		
		if IsUndefined( res ) or IsError( res )		
			ret = Assoc{'ok':false, 'errMsg':[PME_ATTACHMENTS_HTML_LABEL.SaveSettingsErrorXLATEMsg]}
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
