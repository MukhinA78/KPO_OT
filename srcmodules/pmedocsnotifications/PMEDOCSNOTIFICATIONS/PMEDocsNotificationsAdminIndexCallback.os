package PMEDOCSNOTIFICATIONS

public object PMEDocsNotificationsAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	override	Boolean	fEnabled = true
	override function Assoc Execute( Object	prgCtx, Record	r )
							
		Dynamic	apiError
		String	errMsg
		Assoc	retVal
		Assoc	sections
		
		Boolean	ok = TRUE
		String	scriptName = r.SCRIPT_NAME
		
		Assoc 	section_1 = ._NewSection()
		Assoc 	section_1_1 = ._NewSection()
		//Assoc 	section_1_2 = ._NewSection()
		Assoc 	section_1_3 = ._NewSection()		
		Assoc 	section_1_4 = ._NewSection()		
	
		section_1.anchorName = "PmeDocsNotifications"
		section_1.heading = [PMEDOCSNOTIFICATIONS_LABEL.HeaderSettings]
		sections.( section_1.heading ) = section_1		
	
		section_1_1.anchorHREF = Str.Format( "%1?func=pmenotif.nofifysettings", scriptName )
		section_1_1.heading = "1. " + [PMEDOCSNOTIFICATIONS_LABEL.AgentSettings]
		section_1_1.text = [PMEDOCSNOTIFICATIONS_LABEL.AgentSettingsDescr]
		section_1.sections.( section_1_1.heading ) = section_1_1
		
		//section_1_2.anchorHREF = Str.Format( "%1?func=pmenotif.AgentSettings", scriptName )
		//section_1_2.heading = "0. " + [PMEDOCSNOTIFICATIONS_LABEL.AgentSettings]
		//section_1_2.text = [PMEDOCSNOTIFICATIONS_LABEL.AgentSettingsDescr]
		//section_1.sections.( section_1_2.heading ) = section_1_2
		
		section_1_3.anchorHREF = Str.Format( "%1?func=pmenotif.AgentErrorLog", scriptName )
		section_1_3.heading = "2. " + [PMEDOCSNOTIFICATIONS_LABEL.AgentErrorLog]
		section_1_3.text = [PMEDOCSNOTIFICATIONS_LABEL.AgentErrorLogDescr]
		section_1.sections.( section_1_3.heading ) = section_1_3
		
		section_1_4.anchorHREF = Str.Format( "%1?func=pmenotif.configuredb", scriptName )
		section_1_4.heading = "3. " + [PMEDOCSNOTIFICATIONS_LABEL.Agentconfiguredb]
		section_1_4.text = [PMEDOCSNOTIFICATIONS_LABEL.AgentconfiguredbDescr]
		section_1.sections.( section_1_4.heading ) = section_1_4

		if ( IsUndefined( retVal.ok ) )	
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end
end
