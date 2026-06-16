package SSEMAILSUPPORT::Admin

public object #'SS EMailSupport AdminIndexCallback'# inherits SSEMAILSUPPORT::Admin::AdminIndexCallback
	
	override	Boolean	fEnabled = true
	
	override function Assoc Execute( \
		Object	prgCtx, \
		Record	request )
		
		Dynamic	apiError
		Boolean	ok = true
		String	errMsg, scriptName = request.SCRIPT_NAME
		Assoc	retVal, sections,
				section_ss = ._NewSection()
		
		section_ss.anchorName = [SSEMAILSUPPORT_LABELS.ModuleName]
		section_ss.heading = [SSEMAILSUPPORT_LABELS.ModuleName]
		sections.( section_ss.heading ) = section_ss
		
		Assoc section_ss_1 = ._NewSection()
		section_ss_1.anchorHREF = scriptName + "?func=ssemailsupport.SetupEmailTemplates"
		section_ss_1.text = [SSEMAILSUPPORT_LABELS.SetupTemplates]
		section_ss_1.heading = [SSEMAILSUPPORT_LABELS.SetupTemplatesDesc]
		section_ss.sections.( section_ss_1.heading ) = section_ss_1
		
		Assoc section_ss_2 = ._NewSection()
		section_ss_2.anchorHREF = scriptName + "?func=ssemailsupport.dbsettings"
		section_ss_2.text = [SSCOMMON.DBSchemaInstall]	
		section_ss_2.heading = [SSCOMMON.DBSchemaInstall]
		
		section_ss.sections.( section_ss_2.heading ) = section_ss_2
		
		if ( IsUndefined( retVal.ok ) )
			
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end

end
