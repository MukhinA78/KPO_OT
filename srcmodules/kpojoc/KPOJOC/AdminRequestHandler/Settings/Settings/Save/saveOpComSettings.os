package KPOJOC::AdminRequestHandler::Settings::Settings::Save

public object saveOpComSettings inherits KPOJOC::AdminRequestHandler::AdminRequestHandler
	override	List	fPrototype = {
		{ 'data', stringType, '{}', true, '{}' }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic 	settings = web.FromJSON( web.unescape( r.data ) )
		
		settings.approvalNumberAttr = ( Type( settings.approvalNumberAttr ) == StringType ) ?
				Str.StringToInteger( settings.approvalNumberAttr ) : settings.approvalNumberAttr
		settings.approvalTemplateFolderID = ( Type( settings.approvalTemplateFolderID ) == StringType ) ?
				Str.StringToInteger( settings.approvalTemplateFolderID ) : settings.approvalTemplateFolderID
		settings.defauld_document_type = ( Type( settings.defauld_document_type ) == StringType ) ?
				Str.StringToInteger( settings.defauld_document_type ) : settings.defauld_document_type
		settings.docTypeAttr = ( Type( settings.docTypeAttr ) == StringType ) ?
				Str.StringToInteger( settings.docTypeAttr ) : settings.docTypeAttr
		settings.docTypeCategory = ( Type( settings.docTypeCategory ) == StringType ) ?
				Str.StringToInteger( settings.docTypeCategory ) : settings.docTypeCategory
		settings.mainOpComFolderID = ( Type( settings.mainOpComFolderID ) == StringType ) ?
				Str.StringToInteger( settings.mainOpComFolderID ) : settings.mainOpComFolderID
		settings.approvalNumberCategory = ( Type( settings.approvalNumberCategory ) == StringType ) ?
				Str.StringToInteger( settings.approvalNumberCategory ) : settings.approvalNumberCategory
		settings.sentAllParticipantsAttr = ( Type( settings.sentAllParticipantsAttr ) == StringType ) ?
				Str.StringToInteger( settings.sentAllParticipantsAttr ) : settings.sentAllParticipantsAttr
		settings.sentAllParticipantsCategory = ( Type( settings.sentAllParticipantsCategory ) == StringType ) ?
				Str.StringToInteger( settings.sentAllParticipantsCategory ) : settings.sentAllParticipantsCategory
		settings.status_approved = ( Type( settings.status_approved ) == StringType ) ?
				Str.StringToInteger( settings.status_approved ) : settings.status_approved
		settings.status_draft = ( Type( settings.status_draft ) == StringType ) ?
				Str.StringToInteger( settings.status_draft ) : settings.status_draft
		settings.status_rejected = ( Type( settings.status_rejected ) == StringType ) ?
				Str.StringToInteger( settings.status_rejected ) : settings.status_rejected
		settings.status_open = ( Type( settings.status_open ) == StringType ) ?
				Str.StringToInteger( settings.status_open ) : settings.status_open
		settings.status_closed = ( Type( settings.status_closed ) == StringType ) ?
				Str.StringToInteger( settings.status_closed ) : settings.status_closed
		settings.statusAttr = ( Type( settings.statusAttr ) == StringType ) ?
				Str.StringToInteger( settings.statusAttr ) : settings.statusAttr
		settings.statusCategory = ( Type( settings.statusCategory ) == StringType ) ?
				Str.StringToInteger( settings.statusCategory ) : settings.statusCategory
		settings.tempForApprovedFolderID = ( Type( settings.tempForApprovedFolderID ) == StringType ) ?
				Str.StringToInteger( settings.tempForApprovedFolderID ) : settings.tempForApprovedFolderID
		settings.tempForDraftFolderID = ( Type( settings.tempForDraftFolderID ) == StringType ) ?
				Str.StringToInteger( settings.tempForDraftFolderID ) : settings.tempForDraftFolderID
		settings.tempForRejectedFolderID = ( Type( settings.tempForRejectedFolderID ) == StringType ) ?
				Str.StringToInteger( settings.tempForRejectedFolderID ) : settings.tempForRejectedFolderID
				
		settings.tempForOpenFolderID = ( Type( settings.tempForOpenFolderID ) == StringType ) ?
				Str.StringToInteger( settings.tempForOpenFolderID ) : settings.tempForOpenFolderID
		settings.tempForClosedFolderID = ( Type( settings.tempForClosedFolderID ) == StringType ) ?
				Str.StringToInteger( settings.tempForClosedFolderID ) : settings.tempForClosedFolderID		
				
		settings.titleAttr = ( Type( settings.titleAttr ) == StringType ) ?
				Str.StringToInteger( settings.titleAttr ) : settings.titleAttr
		settings.titleCategory = ( Type( settings.titleCategory ) == StringType ) ?
				Str.StringToInteger( settings.titleCategory ) : settings.titleCategory
		settings.yearAttr = ( Type( settings.yearAttr ) == StringType ) ? 
				Str.StringToInteger( settings.yearAttr ) : settings.yearAttr
		settings.yearCategory = ( Type( settings.yearCategory ) == StringType ) ? 
				Str.StringToInteger( settings.yearCategory ) : settings.yearCategory
				
		settings.opComMapID = ( Type( settings.opComMapID ) == StringType ) ? 
				Str.StringToInteger( settings.opComMapID ) : settings.opComMapID
		settings.reportsConfigID = ( Type( settings.reportsConfigID ) == StringType ) ? 
				Str.StringToInteger( settings.reportsConfigID ) : settings.reportsConfigID
		settings.yearTemplateFolderID = ( Type( settings.yearTemplateFolderID ) == StringType ) ? 
				Str.StringToInteger( settings.yearTemplateFolderID ) : settings.yearTemplateFolderID
				
		Assoc		ret = Assoc{'ok':true, 'errMsg':''}
		String		sData = Str.ValueToString( settings )
		Dynamic		res = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'JOCResolutions', 'OpComSettings', sData )
		
		if IsUndefined( res ) or IsError( res )
			ret = Assoc{'ok':false, 'errMsg':[PME_ATTACHMENTS_HTML_LABEL.SaveSettingsErrorXLATEMsg]}
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
