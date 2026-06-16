package KPODICTIONARIES::AdminRequestHandler::DictSetup

public object EditAccssesGroups inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	
	override	Boolean	fEnabled = true
	override	String	fHTMLFile = 'settings\editAccssesGroups.html'
	public		Dynamic	fActualLolcale
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		String		actualLocale = '_en_US'
		actualLocale	= $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		.fActualLolcale = actualLocale
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem("webadmin").HTMLPrefix()
		guiComponents.title.SetPictogram(icon)
		guiComponents.title.SetPictogramAlt([WebDoc_HTMLLabel.SelectIcon])
		guiComponents.title.SetTitle1([KPODICTIONARIES.AccesGroupForEditDictsContentSetup])
		guiComponents.title.SetUserNameDisplay(false)
		guiComponents.title.SetChickletClickable(false)
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Menu.SetIsEnabled(true)
		guiComponents.livelink.SetContentHTMLFile(.Module('KPODICTIONARIES').HTMLPrefix(), .fHTMLFile)
		pageManager.SetContentComponents({guiComponents.livelink } )
		pageManager.SetTitleString([KPODICTIONARIES.AccesGroupForEditDictsContentSetup])
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end