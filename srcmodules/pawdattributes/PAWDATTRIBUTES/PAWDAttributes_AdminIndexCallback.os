package PAWDATTRIBUTES

public object PAWDAttributes_AdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	override	Boolean	fEnabled = true;
	override function Assoc Execute( \
		Object	prgCtx, \
		Record	request )
		
		Dynamic	apiError
		String	errMsg,
				scriptName = request.SCRIPT_NAME
		
		Boolean	ok = true
		Assoc	retVal, sections, 
				section_0 	= ._NewSection(),
				section_1 = ._NewSection(),
				section_2 = ._NewSection(),
				section_3 = ._NewSection(),
				section_4 = ._NewSection(),
				section_5 = ._NewSection(),
				section_6 = ._NewSection(),
				section_7 = ._NewSection(),
				section_8 = ._NewSection(),
				section_9 = ._NewSection(),
				//section_10 = ._NewSection(),
				section_11 = ._NewSection(),
				section_12 = ._NewSection()
		
		section_0.anchorName = "section_0"
		section_0.heading = [PAWDATTRIBUTES_HTML_LABEL.HeaderSettings]
		sections.( section_0.heading ) = section_0	
		
		section_1.anchorHREF = scriptName + "?func=pawdatrributesadmin.dbsettings"
		section_1.heading = [PAWDATTRIBUTES_HTML_LABEL.dbSettings]
		section_1.text = [PAWDATTRIBUTES_HTML_LABEL.dbSettingsDescr]
		section_0.sections.( section_1.heading ) = section_1
		
		section_2.anchorHREF = scriptName + "?func=pawdatrributesadmin.sapattrmappingsettings"
		section_2.heading = [PAWDATTRIBUTES_HTML_LABEL.sapattrmappingsettings]
		section_2.text = [PAWDATTRIBUTES_HTML_LABEL.sapattrmappingsettingsDescr]
		section_0.sections.( section_2.heading ) = section_2
		
		section_3.anchorHREF = scriptName + "?func=pawdatrributesadmin.attrmappingcategorysettings"
		section_3.heading = [PAWDATTRIBUTES_HTML_LABEL.attrmappingcategorysettings]
		section_3.text = [PAWDATTRIBUTES_HTML_LABEL.attrmappingcategorysettingsDescr]
		section_0.sections.( section_3.heading ) = section_3
		
		section_4.anchorHREF = scriptName + "?func=pawdatrributesadmin.docnumberpermsettings"
		section_4.heading = [PAWDATTRIBUTES_HTML_LABEL.docnumberpermsettings]
		section_4.text = [PAWDATTRIBUTES_HTML_LABEL.docnumberpermsettingsDescr]
		section_0.sections.( section_4.heading ) = section_4
		
		section_5.anchorHREF = scriptName + "?func=pawdatrributesadmin.globalsettingsget"
		section_5.heading = [PAWDATTRIBUTES_HTML_LABEL.globalsettings]
		section_5.text = [PAWDATTRIBUTES_HTML_LABEL.globalsettingsdescr]
		section_0.sections.( section_5.heading ) = section_5
		
		section_6.anchorHREF = scriptName + "?func=pawdatrributesadmin.regnumbersettings"
		section_6.heading = [PAWDATTRIBUTES_HTML_LABEL.regnumbersettings]
		section_6.text = [PAWDATTRIBUTES_HTML_LABEL.regnumbersettingsdescr]
		section_0.sections.( section_6.heading ) = section_6
		
		section_7.anchorHREF = scriptName + "?func=pawdatrributesadmin.relatedattrsettings"
		section_7.heading = [PAWDATTRIBUTES_HTML_LABEL.relatedattrsettings]
		section_7.text = [PAWDATTRIBUTES_HTML_LABEL.relatedattrsettingsdescr]
		section_0.sections.( section_7.heading ) = section_7
		
		section_8.anchorHREF = scriptName + "?func=pawdatrributesadmin.sapcalcfuncsettings"
		section_8.heading = [PAWDATTRIBUTES_HTML_LABEL.sapcalcfuncsettings]
		section_8.text = [PAWDATTRIBUTES_HTML_LABEL.sapcalcfuncsettingsdescr]
		section_0.sections.( section_8.heading ) = section_8
		
		section_9.anchorHREF = scriptName + "?func=pawdatrributesadmin.procurementContractsProfileCatSettings"
		section_9.heading = [PAWDATTRIBUTES_HTML_LABEL.ProcurementContractsProfileCatSettings]
		section_9.text = [PAWDATTRIBUTES_HTML_LABEL.ProcurementContractsProfileCatSettingsDescr]
		section_0.sections.( section_9.heading ) = section_9  
		/*
		section_10.anchorHREF = scriptName + "?func=pawdatrributesadmin.systemNameAttributeSettings"
		section_10.heading = [PAWDATTRIBUTES_HTML_LABEL.SystemNameAttributeSettings]
		section_10.text = [PAWDATTRIBUTES_HTML_LABEL.SystemNameAttributeSettingsDescr]
		section_0.sections.( section_10.heading ) = section_10
		*/
		section_11.anchorHREF = scriptName + "?func=pawdatrributesadmin.aksPrcCopyBWPRSettings"
		section_11.heading = [PAWDATTRIBUTES_HTML_LABEL.aksPrcCopyBWPRSettings]
		section_11.text = [PAWDATTRIBUTES_HTML_LABEL.aksPrcCopyBWPRSettingsDescr]
		section_0.sections.( section_11.heading ) = section_11
		
		section_12.anchorHREF = scriptName + "?func=pawdatrributesadmin.copyBWAttrToActionsSettings"
		section_12.heading = [PAWDATTRIBUTES_HTML_LABEL.copyBWAttrToActionsSettings]
		section_12.text = [PAWDATTRIBUTES_HTML_LABEL.copyBWAttrToActionsSettingsDescr]
		section_0.sections.( section_12.heading ) = section_12
		
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end		
		return retVal
	end
end
