package KPOJOC

public object KPOJOCAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	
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
		Assoc	kpojoc_0 = ._NewSection()
		Assoc	kpojoc_resolution = ._NewSection()
		Assoc	kpojoc_createyears = ._NewSection()
		Assoc	kpojoc_dbConfigure = ._NewSection()
		Assoc	kpojoc_userProxyAgent = ._NewSection()
		
		kpojoc_0.anchorName = "kpojoc_0"
		kpojoc_0.heading = [KPOJOC.ModuleSettings]
		sections.( kpojoc_0.heading ) = kpojoc_0
		
		kpojoc_resolution.anchorHREF = scriptName + "?func=kpojoc.settings"
		kpojoc_resolution.text = [KPOJOC.TitleSettings]
		kpojoc_resolution.heading = [KPOJOC.TitleSettings]
		kpojoc_0.sections.( kpojoc_resolution.heading ) = kpojoc_resolution
		
		kpojoc_createyears.anchorHREF = scriptName + "?func=kpojoc.CreateYeartFolders"
		kpojoc_createyears.text = [KPOJOC.CreateYeartFoldersSettings]
		kpojoc_createyears.heading = [KPOJOC.CreateYeartFoldersSettings]
		kpojoc_0.sections.( kpojoc_createyears.heading ) = kpojoc_createyears
		
		kpojoc_dbConfigure.anchorHREF = scriptName + "?func=kpojoc.dbSettings"
		kpojoc_dbConfigure.text = "Create, drop DB objects"
		kpojoc_dbConfigure.heading = "DB settings"
		kpojoc_0.sections.( kpojoc_dbConfigure.heading ) = kpojoc_dbConfigure
		
		kpojoc_userProxyAgent.anchorHREF = scriptName + "?func=kpojoc.userProxyAgentSettings"
		kpojoc_userProxyAgent.text = "User proxy agent settings"
		kpojoc_userProxyAgent.heading = "User proxy agent settings"
		kpojoc_0.sections.( kpojoc_userProxyAgent.heading ) = kpojoc_userProxyAgent
		
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end		
		return retVal
	end
end
