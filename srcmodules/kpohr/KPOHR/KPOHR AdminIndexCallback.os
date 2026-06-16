package KPOHR

public object #'KPOHR AdminIndexCallback'# inherits WEBADMIN::AdminIndexCallback
	override	Boolean	fEnabled = TRUE

	override function Assoc Execute( \
		Object	prgCtx, \
		Record	request )
		
		Dynamic		apiError
		String		errMsg
		Assoc		retVal
		Assoc		sections
		
		Boolean		ok = TRUE
		String		scriptName = request.SCRIPT_NAME
		Assoc		section_kpohr = ._NewSection()
		
		section_kpohr.anchorName = "kpohr_"
		section_kpohr.heading = [KPOHR.HeaderSettings]
		sections.( section_kpohr.heading ) = section_kpohr
		
		Assoc section_kpohr_1 = ._NewSection()
		section_kpohr_1.anchorHREF = scriptName + "?func=kpohr.settings"
		section_kpohr_1.text = "Personnel register, create position, XML map, ..."
		section_kpohr_1.heading = "HR module settings"
		section_kpohr.sections.( section_kpohr_1.heading ) = section_kpohr_1
		
		Assoc section_kpohr_2 = ._NewSection()
		section_kpohr_2.anchorHREF = scriptName + "?func=kpohr.dbSettings"
		section_kpohr_2.text = "Create, drop DB objects"
		section_kpohr_2.heading = "DB settings"
		section_kpohr.sections.( section_kpohr_2.heading ) = section_kpohr_2
		
		
		if ( IsUndefined( retVal.ok ) )
				
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end
end
