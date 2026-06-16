package PAWDPERMTEMPLATES

public object PAWDPERMTEMPLATES_AdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	override	Boolean	fEnabled = true;
	override function Assoc Execute( \
		Object	prgCtx, \
		Record	request )		
		
		Assoc	retVal
		Assoc	sections
		Dynamic	apiError
		String	errMsg
		String	scriptName = request.SCRIPT_NAME
		
		
		Boolean	ok = TRUE
		Assoc	section_0 	= ._NewSection()
		Assoc	section_1 = ._NewSection()
		Assoc	section_2 = ._NewSection()
		Assoc	section_3 = ._NewSection()
		Assoc	section_4 = ._NewSection()

		section_0.anchorName = "section_0"
		section_0.heading = [PAWDPERMTEMPLATES_HTML_LABEL.HeaderSettings]
		sections.( section_0.heading ) = section_0	
	
		section_1.anchorHREF = scriptName + "?func=pawdpermtemplatesadmin.templatessettings"
		section_1.heading = [PAWDPERMTEMPLATES_HTML_LABEL.templatessettings]
		section_1.text = [PAWDPERMTEMPLATES_HTML_LABEL.templatessettingsdescr]
		section_0.sections.( section_1.heading ) = section_1
		
		section_2.anchorHREF = scriptName + "?func=pawdpermtemplatesadmin.dbsettings"
		section_2.heading = [PAWDPERMTEMPLATES_HTML_LABEL.dbsettings]
		section_2.text = [PAWDPERMTEMPLATES_HTML_LABEL.dbsettingsdescr]
		section_0.sections.( section_2.heading ) = section_2
		
		section_3.anchorHREF = scriptName + "?func=pawdpermtemplatesadmin.permissionsDFSettings"
		section_3.heading = [PAWDPERMTEMPLATES_HTML_LABEL.permissionsDFSettings]
		section_3.text = [PAWDPERMTEMPLATES_HTML_LABEL.permissionsDFSettingsDescr]
		section_0.sections.( section_3.heading ) = section_3
		
		section_4.anchorHREF = scriptName + "?func=PAWDPERMTEMPLATES.ExclusionUsersSetup"
		section_4.heading = [PAWDPERMTEMPLATES_HTML_LABEL.ExclusionUsersSetup]
		section_4.text = [PAWDPERMTEMPLATES_HTML_LABEL.ExclusionUsersSetupDescr]
		section_0.sections.( section_4.heading ) = section_4
		
		
		
		if ( IsUndefined( retVal.ok ) )				
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections		
		end		
		return retVal
	end
end
