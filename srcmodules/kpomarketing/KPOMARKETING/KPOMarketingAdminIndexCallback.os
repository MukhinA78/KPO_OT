package KPOMARKETING

public Object KPOMarketingAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	
	override	Boolean	fEnabled = TRUE
	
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
		
		//	Section 1
		section_1.anchorName = "KPOMarketingSettings" 
		section_1.heading = [KPOMARKETING_HTML_LABEL.ModuleSettings]
		sections.( section_1.heading ) = section_1
		
		// Section 1_1
		section_1_1.anchorHREF = Str.Format( "%1?func=kpomarketing.CDTSIntegrationSettings", scriptName )
		
		section_1_1.heading = [KPOMARKETING_HTML_LABEL.CDTSSettings]
		section_1_1.text = [KPOMARKETING_HTML_LABEL.CDTSSettings]
		section_1.sections.( section_1_1.heading ) = section_1_1
		
		section_1.sections.(section_1_1.heading) = section_1_1
		
		// Section 1_2
		section_1_2.anchorHREF 						= Str.Format( "%1?func=kpomarketing.dbSettings", scriptName )
		section_1_2.heading 						= [KPOMARKETING.DbSettings]
		section_1_2.text							= [KPOMARKETING.DbSettings]
		
		section_1.sections.( section_1_2.heading ) = section_1_2
		
		// Section 1_3
		section_1_3.anchorHREF 						= Str.Format( "%1?func=kpomarketing.WFClassificationListSettings", scriptName )
		section_1_3.heading 						= [KPOMARKETING.WFClassificationSettings]
		section_1_3.text							= [KPOMARKETING.WFClassificationSettings]
		
		section_1.sections.( section_1_3.heading ) = section_1_3
		
		if ( IsUndefined( retVal.ok ) )
			
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end
end