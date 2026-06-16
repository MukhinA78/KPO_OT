package KPOTRANSMITTALEXTENSION

public object AdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	
	override	Boolean	fEnabled = true
	
	override function Assoc Execute( Object prgCtx, Record request )
		
		Assoc		retVal, sections
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok				 = TRUE
		String		scriptName		 = request.SCRIPT_NAME
		
		//	Section 1.
		Assoc section_kpotrans = ._NewSection()
		section_kpotrans.anchorName = "kpotransext"
		section_kpotrans.heading = [TRANSMITTALEXTENSION_ADMLABEL.TransmittalSettingsHead]
		sections.( section_kpotrans.heading ) = section_kpotrans
		
		// Section 1.1
		Assoc section_kpotrans_1 = ._NewSection()
		section_kpotrans_1.anchorHREF = scriptName + "?func=kpotransext.generalsettings"
		section_kpotrans_1.text = [TRANSMITTALEXTENSION_ADMLABEL.TransmittalSettingsText] 
		section_kpotrans_1.heading = [TRANSMITTALEXTENSION_ADMLABEL.TransmittalSettings]
		section_kpotrans.sections.( section_kpotrans_1.heading ) = section_kpotrans_1
		
		// Section 1.2
		Assoc section_kpotrans_2 = ._NewSection()
		section_kpotrans_2.anchorHREF = scriptName + "?func=kpotransext.Settings"
		section_kpotrans_2.text = "Settings for module"
		section_kpotrans_2.heading = "EDPM module settings"
		section_kpotrans.sections.( section_kpotrans_2.heading ) = section_kpotrans_2
		
		// Section 1.3
		Assoc section_kpotrans_3 = ._NewSection()
		section_kpotrans_3.anchorHREF = scriptName + "?func=kpotransext.FixEmptyUsers"
		section_kpotrans_3.text = "Fix Empty Users"
		section_kpotrans_3.heading = "Fix Empty Users"
		section_kpotrans.sections.( section_kpotrans_3.heading ) = section_kpotrans_3
		
		if ( IsUndefined( retVal.ok ) )
			
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end
end