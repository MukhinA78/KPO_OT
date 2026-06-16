package KPOJOC::AdminRequestHandler::Settings::Settings::Save

public object saveJOCSettings inherits KPOJOC::AdminRequestHandler::AdminRequestHandler
	override	List	fPrototype = { 
		{ 'data', stringType, '{}', true, '{}' }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic 	settings = web.FromJSON( web.unescape( r.data ) ) 
		
		settings.resolutionNumberAttr = ( Type( settings.resolutionNumberAttr ) == StringType ) ?
				Str.StringToInteger( settings.resolutionNumberAttr ) : settings.resolutionNumberAttr
		settings.resolutionNumberCategory = ( Type( settings.resolutionNumberCategory ) == StringType ) ?
				Str.StringToInteger( settings.resolutionNumberCategory ) : settings.resolutionNumberCategory
		settings.resolutionTemplateFolderID = ( Type( settings.resolutionTemplateFolderID ) == StringType ) ?
				Str.StringToInteger( settings.resolutionTemplateFolderID ) : settings.resolutionTemplateFolderID
		settings.joc_resolution_type = ( Type( settings.joc_resolution_type ) == StringType ) ?
				Str.StringToInteger( settings.joc_resolution_type ) : settings.joc_resolution_type
		settings.docTypeAttr = ( Type( settings.docTypeAttr ) == StringType ) ?
				Str.StringToInteger( settings.docTypeAttr ) : settings.docTypeAttr
		settings.docTypeCategory = ( Type( settings.docTypeCategory ) == StringType ) ?
				Str.StringToInteger( settings.docTypeCategory ) : settings.docTypeCategory
		settings.mainResolutionFolderID = ( Type( settings.mainResolutionFolderID ) == StringType ) ?
				Str.StringToInteger( settings.mainResolutionFolderID ) : settings.mainResolutionFolderID
		settings.sentAllParticipantsAttr = ( Type( settings.sentAllParticipantsAttr ) == StringType ) ?
				Str.StringToInteger( settings.sentAllParticipantsAttr ) : settings.sentAllParticipantsAttr
		settings.sentAllParticipantsCategory = ( Type( settings.sentAllParticipantsCategory ) == StringType ) ?
				Str.StringToInteger( settings.sentAllParticipantsCategory ) : settings.sentAllParticipantsCategory
		settings.status_approved = ( Type( settings.status_approved ) == StringType ) ?
				Str.StringToInteger( settings.status_approved ) : settings.status_approved
		settings.status_draft = ( Type( settings.status_draft ) == StringType ) ?
				Str.StringToInteger( settings.status_draft ) : settings.status_draft
		settings.status_executed = ( Type( settings.status_executed ) == StringType ) ?
				Str.StringToInteger( settings.status_executed ) : settings.status_executed	
		settings.status_withdrawn = ( Type( settings.status_withdrawn ) == StringType ) ?
				Str.StringToInteger( settings.status_withdrawn ) : settings.status_withdrawn
		settings.status_rejected = ( Type( settings.status_rejected ) == StringType ) ?
				Str.StringToInteger( settings.status_rejected ) : settings.status_rejected		
		settings.statusAttr = ( Type( settings.statusAttr ) == StringType ) ?
				Str.StringToInteger( settings.statusAttr ) : settings.statusAttr
		settings.statusCategory = ( Type( settings.statusCategory ) == StringType ) ?
				Str.StringToInteger( settings.statusCategory ) : settings.statusCategory
		settings.tempForExecutedFolderID = ( Type( settings.tempForExecutedFolderID ) == StringType ) ?
				Str.StringToInteger( settings.tempForExecutedFolderID ) : settings.tempForExecutedFolderID
		settings.tempForDraftFolderID = ( Type( settings.tempForDraftFolderID ) == StringType ) ?
				Str.StringToInteger( settings.tempForDraftFolderID ) : settings.tempForDraftFolderID
		settings.tempForRejectedFolderID = ( Type( settings.tempForRejectedFolderID ) == StringType ) ?
				Str.StringToInteger( settings.tempForRejectedFolderID ) : settings.tempForRejectedFolderID
		settings.titleAttr = ( Type( settings.titleAttr ) == StringType ) ?
				Str.StringToInteger( settings.titleAttr ) : settings.titleAttr
		settings.titleCategory = ( Type( settings.titleCategory ) == StringType ) ?
				Str.StringToInteger( settings.titleCategory ) : settings.titleCategory
		settings.yearAttr = ( Type( settings.yearAttr ) == StringType ) ? 
				Str.StringToInteger( settings.yearAttr ) : settings.yearAttr
		settings.yearCategory = ( Type( settings.yearCategory ) == StringType ) ? 
				Str.StringToInteger( settings.yearCategory ) : settings.yearCategory
		
		settings.resolutionMapID = ( Type( settings.resolutionMapID ) == StringType ) ? 
				Str.StringToInteger( settings.resolutionMapID ) : settings.resolutionMapID
		settings.reportsConfigID = ( Type( settings.reportsConfigID ) == StringType ) ? 
				Str.StringToInteger( settings.reportsConfigID ) : settings.reportsConfigID
		settings.yearTemplateFolderID = ( Type( settings.yearTemplateFolderID ) == StringType ) ? 
				Str.StringToInteger( settings.yearTemplateFolderID ) : settings.yearTemplateFolderID
		
		Assoc		ret = Assoc{'ok':true, 'errMsg':''}
		String		sData = Str.ValueToString( settings )
		Dynamic		res = CAPI.IniPut(prgCtx.fDbConnect.fLogin, 'JOCResolutions', 'settings', sData )
		
		if IsUndefined( res ) or IsError( res )		
			ret = Assoc{'ok':false, 'errMsg':[PME_ATTACHMENTS_HTML_LABEL.SaveSettingsErrorXLATEMsg]}
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
