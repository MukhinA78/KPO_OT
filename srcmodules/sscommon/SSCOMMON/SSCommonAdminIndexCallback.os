package SSCOMMON

public object SSCommonAdminIndexCallback inherits WEBADMIN::AdminIndexCallback

	override	Boolean	fEnabled = true
	
	override function Assoc Execute( \
					Object	prgCtx, \
					Record	request )
					
		Dynamic	apiError
		String	errMsg
		Assoc	retVal
		Assoc	sections
		
		Boolean	ok = TRUE
		String	scriptName = request.SCRIPT_NAME
		
		Assoc	section_sscommon = ._NewSection()
		section_sscommon.anchorName = "SSCOMMON"
		section_sscommon.heading = [SSCOMMON.CommonFunctionsAdminstration]
		sections.(section_sscommon.heading ) = section_sscommon
		
		Assoc	section_dbSettings = ._NewSection()
		section_dbSettings.anchorHREF = Str.Format( "%1?func=sscommon.dbSettings", scriptName )
		section_dbSettings.heading = "DB settings"
		section_dbSettings.text = "Create, drop DB objects"
		section_sscommon.sections.( section_dbSettings.heading ) = section_dbSettings
		
		Assoc	section_OpenLinksSettings = ._NewSection()
		section_OpenLinksSettings.anchorHREF = scriptName + "?func=sscommon.OpenLinksSettings"
		section_OpenLinksSettings.heading = [SSCOMMON.OpenLinksSettings]
		section_OpenLinksSettings.text = [SSCOMMON.OpenLinksSettingsDescr]
		section_sscommon.sections.( section_OpenLinksSettings.heading ) = section_OpenLinksSettings
		
		Assoc	section_LogSettings = ._NewSection()
		section_LogSettings.anchorHREF = scriptName + "?func=sscommon.LogSettings"
		section_LogSettings.heading = [SSCOMMON.LogSettings]
		section_LogSettings.text = [SSCOMMON.LogSettingsDescr]
		section_sscommon.sections.( section_LogSettings.heading ) = section_LogSettings
		
		
		if ( IsUndefined( retVal.ok ) )
			
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end

end
