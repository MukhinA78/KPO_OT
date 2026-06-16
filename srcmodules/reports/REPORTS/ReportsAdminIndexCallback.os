package REPORTS

public object ReportsAdminIndexCallback inherits WEBADMIN::AdminIndexCallback

	override	Boolean	fEnabled = TRUE
	
	override function Assoc Execute( Object prgCtx, Record request )

		Assoc		retVal
		Assoc		sections
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok				 = TRUE
		String		scriptName		 = request.SCRIPT_NAME
		
		Assoc 		section_1 	= ._NewSection()
		Assoc 		section_1_1 = ._NewSection()
		Assoc 		section_1_2 = ._NewSection()
		
		section_1.anchorName						= "Reports"
		section_1.heading							= [REPORTS.ModuleSettings]
		sections.(section_1.heading )				= section_1
		
		section_1_1.anchorHREF						= Str.Format( "%1?func=admin.ReportsBuilder", scriptName )
		section_1_1.heading							= [REPORTS.ReportsBuilder]
		section_1_1.text							= [REPORTS.ReportsBuilderText]
		section_1.sections.( section_1_1.heading ) 	= section_1_1
		
		section_1_2.anchorHREF						= Str.Format( "%1?func=reports.dbSettings", scriptName )
		section_1_2.heading							= [REPORTS.DbSettings]
		section_1_2.text							= [REPORTS.DbSettings]
		section_1.sections.( section_1_2.heading ) 	= section_1_2
		
		if ( IsUndefined( retVal.ok ) )
			
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end
end