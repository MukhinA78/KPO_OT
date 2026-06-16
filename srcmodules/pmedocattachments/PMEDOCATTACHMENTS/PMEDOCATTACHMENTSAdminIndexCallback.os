package PMEDOCATTACHMENTS

public object PMEDOCATTACHMENTSAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	
	override	Boolean	fEnabled = true
	
	override function Assoc Execute( \
		Object	prgCtx, \
		Record	request )
		
		Dynamic		apiError
		String		errMsg
		Assoc		retVal, sections
		Boolean		ok = TRUE
		String		scriptName = request.SCRIPT_NAME
		
		Assoc section_0 = ._NewSection() 
		section_0.anchorName = "kpo_subattachments_"
		section_0.heading = [PME_ATTACHMENTS_HTML_LABEL.AttachmentsModuleAdministration]
		sections.( section_0.heading ) = section_0
		
		Assoc section_1 = ._NewSection()
		section_1.anchorHREF = scriptName + "?func=pmeattachmentsadmin.settings"
		section_1.text = [PME_ATTACHMENTS_HTML_LABEL.AttachmentsModuleAdministration]
		section_1.heading = [PME_ATTACHMENTS_HTML_LABEL.SettingsModuleAdministration]
		section_0.sections.( section_1.heading ) = section_1
		//sections.sections.( section_1.heading ) = section_1
		
		Assoc section_2 = ._NewSection()
		section_2.anchorHREF = scriptName + "?func=pmeattachmentsadmin.dbsettings"
		section_2.text = [PME_ATTACHMENTS_HTML_LABEL.KPOAttachSettingsDescr]
		section_2.heading = [PME_ATTACHMENTS_HTML_LABEL.KPOAttachSettings]
		section_0.sections.( section_2.heading ) = section_2
		
		Assoc section_3 = ._NewSection()
		section_3.anchorHREF = scriptName + "?func=pmeattachmentsadmin.updateSubAttachmentsRights"
		section_3.text = [PME_ATTACHMENTS_HTML_LABEL.updateSubAttachmentsRights]
		section_3.heading = [PME_ATTACHMENTS_HTML_LABEL.updateSubAttachmentsRights]
		section_0.sections.( section_3.heading ) = section_3
		
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end
end
