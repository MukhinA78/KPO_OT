package KPOHR::AdminRequestHandlers::DB

public object dbSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override	String	fHTMLFile = 'DBSettings\dbSettings.html'
	public		Dynamic	fDBData;
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		confAssoc
		integer		i = 1
		confAssoc.scriptsFolderPath = $Kernel.ModuleSubsystem.GetItem('KPOHR').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()
		confAssoc.data = Assoc.CreateAssoc()
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPOHR_XML_Attributes_Map"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPOHR_XML_Attributes_Map.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPOHR_XML_Attributes_Map.sql"
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPOHR_XML_EmployeeAttributes_Map"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPOHR_XML_EmployeeAttributes_Map.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPOHR_XML_EmployeeAttributes_Map.sql"
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPOHR_XML_Dictionaries_Map"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPOHR_XML_Dictionaries_Map.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPOHR_XML_Dictionaries_Map.sql"
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_HR_PermissionsMapping"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_HR_PermissionsMapping.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_HR_PermissionsMapping.sql"
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_Binders_TO_Workspaces_History"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_Binders_TO_Workspaces_History.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_Binders_TO_Workspaces_History.sql"
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_HR_Classification_Cache"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_HR_Classification_Cache.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_HR_Classification_Cache.sql"
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_HR_CV_Exported_History"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_HR_CV_Exported_History.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_HR_CV_Exported_History.sql"
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_HR_RoleChange_History"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_HR_RoleChange_History.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_HR_RoleChange_History.sql"
		.fDBData = confAssoc
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "KPOHR module DB settings" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOHR' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "KPOHR module DB settings" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
