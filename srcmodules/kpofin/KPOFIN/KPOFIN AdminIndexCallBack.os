package KPOFIN

public object #'KPOFIN AdminIndexCallBack'# inherits WEBADMIN::AdminIndexCallback
	
	override	Boolean	fEnabled = true
	
	override function Assoc Execute( \
		Object	prgCtx, \
		Record	request )
		
		Dynamic		apiError
		String		errMsg
		Assoc		retVal
		Assoc		sections
		
		Boolean		ok = TRUE
		String		scriptName = request.SCRIPT_NAME
		Assoc		section_kpofin = ._NewSection()
		
		section_kpofin.anchorName = "kpofin_"
		section_kpofin.heading = [KPOFIN.HeaderSettings]
		sections.( section_kpofin.heading ) = section_kpofin
		
		Assoc section_kpofin_1 = ._NewSection()
		section_kpofin_1.anchorHREF = scriptName + "?func=kpofin.dbSettings"
		section_kpofin_1.text = "Create, drop DB objects"
		section_kpofin_1.heading = "DB settings"
		section_kpofin.sections.( section_kpofin_1.heading ) = section_kpofin_1
		
		Assoc section_kpofin_2 = ._NewSection()
		section_kpofin_2.anchorHREF = scriptName + "?func=kpofin.settings"
		section_kpofin_2.text = "Settings for module"
		section_kpofin_2.heading = "FINANCE module settings"
		section_kpofin.sections.( section_kpofin_2.heading ) = section_kpofin_2
		
		Assoc section_kpofin_3 = ._NewSection()
		section_kpofin_3.anchorHREF = scriptName + "?func=kpofin.moveCompoundsToBWs"
		section_kpofin_3.text = "Utility for move archive compounds to business workspaces"
		section_kpofin_3.heading = "MoveCompoundsToBWs"
		section_kpofin.sections.( section_kpofin_3.heading ) = section_kpofin_3
		
		if ( IsUndefined( retVal.ok ) )	
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end
end
