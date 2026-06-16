package PAWDPATCHES

public object PAWDPatchesAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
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
		section_0.heading = [PAWD_PATCHES.HeaderSettings]
		sections.( section_0.heading ) = section_0	
		
		section_1.anchorHREF = scriptName + "?func=pawdadminpatches.constantsSettings"
		section_1.heading = [PAWD_PATCHES.constantsSettings]
		section_1.text = [PAWD_PATCHES.constantsSettingsDescr]
		section_0.sections.( section_1.heading ) = section_1
		
		section_2.anchorHREF = scriptName + "?func=pawdadminpatches.DeleteCategoryForPOCSettings"
		section_2.heading = [PAWD_PATCHES.DeleteCategoryForPOC]
		section_2.text = [PAWD_PATCHES.DeleteCategoryForPOCDescr]
		section_0.sections.( section_2.heading ) = section_2
		
		section_3.anchorHREF = scriptName + "?func=pawdadminpatches.searchRegionCastomisation"
		section_3.heading = [PAWD_PATCHES.searchRegionCastomisation]
		section_3.text = [PAWD_PATCHES.searchRegionCastomisationDescr]
		section_0.sections.( section_3.heading ) = section_3
		
		
		section_4.anchorHREF = scriptName + "?func=pawdadminpatches.dbsettings"
		section_4.heading = "04. " + [PAWD_PATCHES.dbSettings]
		section_4.text = [PAWD_PATCHES.dbSettingsDescr]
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
