package KPOTRANSMITTALEXTENSION::AdminLLRequestHandlers::FixEmptyUsers

public object FixEmptyUsers inherits KPOTRANSMITTALEXTENSION::AdminLLRequestHandler

	override	Dynamic	fHTMLFile = 'FixEmptyUsers\index.html'
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem("webadmin").HTMLPrefix()
		guiComponents.title.SetPictogram(icon)
		guiComponents.title.SetPictogramAlt([WebDoc_HTMLLabel.SelectIcon])
		guiComponents.title.SetTitle1("Fix Empty Users")
		guiComponents.title.SetUserNameDisplay(false)
		guiComponents.title.SetChickletClickable(false)
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Menu.SetIsEnabled(true)
		guiComponents.livelink.SetContentHTMLFile(.Module('KPOTRANSMITTALEXTENSION').HTMLPrefix(), .fHTMLFile)
		pageManager.SetContentComponents({ guiComponents.livelink })
		pageManager.SetTitleString("Fix Empty Users")
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
