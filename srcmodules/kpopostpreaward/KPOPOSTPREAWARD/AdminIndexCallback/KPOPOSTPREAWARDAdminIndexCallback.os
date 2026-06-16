package KPOPOSTPREAWARD::AdminIndexCallback

public object KPOPOSTPREAWARDAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	
	override	Boolean	fEnabled = true
	
	override function Assoc Execute( \
		Object	prgCtx, \
		Record	request )
		
		Dynamic		apiError
		String		errMsg
		Assoc		retVal
		Assoc		sections
		String		scriptName = request.SCRIPT_NAME
		
		Boolean		ok = true
		Assoc		section_kponotify 	= ._NewSection()
		Assoc		section_kponotify_1 = ._NewSection()
		Assoc		section_kponotify_2 = ._NewSection()
		
		section_kponotify.anchorName = "kpopostpreaward_"
		section_kponotify.heading = [PAWDPREAWARD_XLATE.HeaderSettings]
		sections.( section_kponotify.heading ) = section_kponotify	
		
		section_kponotify_1.anchorHREF = scriptName + "?func=postpreaward.dbsettings"
		section_kponotify_1.heading = "1. " + [PAWDPREAWARD_XLATE.DBSettings]
		section_kponotify_1.text = [PAWDPREAWARD_XLATE.DBSettings]
		section_kponotify.sections.( section_kponotify_1.heading ) = section_kponotify_1
		
		section_kponotify_2.anchorHREF = scriptName + "?func=postpreaward.settings"
		section_kponotify_2.heading = "2. " + [PAWDPREAWARD_XLATE.MainSettings]
		section_kponotify_2.text = [PAWDPREAWARD_XLATE.MainSettings]
		section_kponotify.sections.( section_kponotify_2.heading ) = section_kponotify_2
		
		if ( IsUndefined( retVal.ok ) )
			
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		
		return retVal
	end
end
