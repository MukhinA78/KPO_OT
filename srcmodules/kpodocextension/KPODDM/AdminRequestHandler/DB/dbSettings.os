package KPODDM::AdminRequestHandler::DB

public object dbSettings inherits KPODDM::AdminRequestHandler::DB::AdminRequestHandlerBaseDB
	override Boolean fEnabled = true
	override String fHTMLFile = 'KPODDM\settings\dbSettings.html'
	public Dynamic fDBData

	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		Assoc DBObjectRegistry = .GetDBObjectRegistry(.schemaName)
		
		Assoc confAssoc = Assoc.CreateAssoc()
		confAssoc.schemaName = .schemaName

		confAssoc.data = Assoc.CreateAssoc()			
		
		Integer i = 1
		for i = 1 to Length(DBObjectRegistry)
			Assoc item = DBObjectRegistry.(i)
			item.isExists = .GetDBObjectStatus(prgCtx, item.SchemaName, item.DBObjectType, item.DBObjectName)
		
			item.isAbsent = !item.isExists
			item.StatusText = item.isExists ? "Installed" : "Not installed"
		
			confAssoc.data.(i) = item
		end
		
		confAssoc.commands = Assoc.CreateAssoc() // Служебные скрипты. Это не DB-объекты, поэтому в отдельном блоке
		confAssoc.commands.installAllFunc = "kpoddm.installDBSchema"
		confAssoc.commands.dropAllFunc = "kpoddm.dropDBSchema"
		
		Assoc serviceScripts = .GetServiceScriptRegistry()
		confAssoc.commands.seedDataScript = serviceScripts.seedData
		confAssoc.commands.runMigrationsScript = serviceScripts.runMigrations

		.fDBData = confAssoc
		return undefined
	end
	
	override function SubclassExecuteComponents()

		Object pageManager = .GetPageManager()
		Object guiComponents = .fGUIComponents
		Dynamic icon = .Img() + "style/images/admin_icon32.png"
		String webAdminPrefix = $Kernel.ModuleSubsystem.GetItem("webadmin").HTMLPrefix()

		guiComponents.title.SetPictogram(icon)
		guiComponents.title.SetPictogramAlt([WebDoc_HTMLLabel.SelectIcon])
		guiComponents.title.SetTitle1([KPODDM.DBSettingsDescr])
		guiComponents.title.SetUserNameDisplay(false)
		guiComponents.title.SetChickletClickable(false)

		guiComponents.Search.SetIsEnabled(false)
		guiComponents.Menu.SetIsEnabled(true)

		guiComponents.livelink.SetContentHTMLFile(.Module('KPODOCEXTENSION').HTMLPrefix(), .fHTMLFile)

		pageManager.SetContentComponents({ guiComponents.livelink })
		pageManager.SetTitleString([KPODDM.DBSettingsDescr])

		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end