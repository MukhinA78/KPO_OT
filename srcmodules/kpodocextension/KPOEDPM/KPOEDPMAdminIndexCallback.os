package KPOEDPM

public Object KPOEDPMAdminIndexCallback inherits WEBADMIN::AdminIndexCallback

	override	Boolean	fEnabled = True

	override function Assoc Execute(\
		Object		prgCtx,\
		Record		request )

		Dynamic	apiError
		String	errMsg
		Assoc	retVal
		Assoc	sections

		Boolean	ok = TRUE
		String	scriptName = request.SCRIPT_NAME

		Assoc	section_1   = ._NewSection()
		Assoc	section_1_1 = ._NewSection()
		Assoc	section_1_2 = ._NewSection()
		Assoc	section_1_3 = ._NewSection()
		Assoc	section_1_4 = ._NewSection()
		
		//	Section 1
		section_1.anchorName = "KPOEDPMSettings"
		section_1.heading = [KPOEDPM_HTML_LABEL.ModuleSettings]
		sections.( section_1.heading ) = section_1
		
		// Section 1_1
		section_1_1.anchorHREF = Str.Format( "%1?func=kpoedpm.DBSettings", scriptName )
		section_1_1.heading = [KPOEDPM_HTML_LABEL.DBSettings]
		section_1_1.text = [KPOEDPM_HTML_LABEL.DBSettings]
		section_1.sections.( section_1_1.heading ) = section_1_1
		
		// Section 1_2
		section_1_2.heading = "SQ Settings"
		section_1_2.text = "SQ Settings"
		section_1_2.anchorHREF = Str.Format( "%1?func=kpoedpm.Settings", scriptName )
		section_1.sections.( section_1_2.heading ) = section_1_2
		
		// Section 1_3
		section_1_3.anchorHREF = Str.Format( "%1?func=kpoedpm.HarvestIntegrationSettings", scriptName )
		section_1_3.heading = [KPOEDPM_HTML_LABEL.HarvestIntegrationSettings]
		section_1_3.text = [KPOEDPM_HTML_LABEL.HarvestIntegrationSettings]
		section_1.sections.( section_1_3.heading ) = section_1_3
		
		// Section 1_4
		section_1_4.anchorHREF = Str.Format( "%1?func=kpoedpm.EDPMSettings", scriptName )
		section_1_4.heading = [KPOEDPM_HTML_LABEL.EDPMSettings]
		section_1_4.text = [KPOEDPM_HTML_LABEL.EDPMSettings]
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
