package WAREHOUSEDOCS

public object WareHouseDocsAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	override	Boolean	fEnabled = true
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
		
		section_0.anchorName = "section_0"
		section_0.heading = [WAREHOUSEDOCS_HTML_LABEL.WarehousedocsModuleSetting]
		sections.( section_0.heading ) = section_0
		
		section_1.anchorHREF = scriptName + "?func=warhouseadmin.Settings"
		section_1.heading = "1. " + "Module settings"
		section_1.text = "Module settings"
		section_0.sections.( section_1.heading ) = section_1
		
		section_2.anchorHREF = scriptName + "?func=warhouseadmin.dbConfigure"
		section_2.heading = "2. " + [WAREHOUSEDOCS_HTML_LABEL.dbConfigure]
		section_2.text = [WAREHOUSEDOCS_HTML_LABEL.dbConfigure]
		section_0.sections.( section_2.heading ) = section_2
		
		section_3.anchorHREF = scriptName + "?func=warhouseadmin.CRTAgentSettings"
		section_3.heading = "3. " + [WAREHOUSEDOCS_HTML_LABEL.CRTAgentSetting]
		section_3.text = [WAREHOUSEDOCS_HTML_LABEL.CRTAgentSettingDescr]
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