package KPOPOSTPREAWARD::AdminLLRequestHandler::DB

public object dbsettings inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'db/index.html'
	public		Assoc	fDBData;
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		confAssoc
		integer		i = 1
		confAssoc.scriptsFolderPath = $Kernel.ModuleSubsystem.GetItem('KPOPOSTPREAWARD').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()
		confAssoc.data = Assoc.CreateAssoc()
		
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_PPA_ScoresMap"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_PPA_ScoresMap.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_PPA_ScoresMap.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_PPA_ScoresData"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_PPA_ScoresData.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_PPA_ScoresData.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_PPA_ScoresHistory"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_PPA_ScoresHistory.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_PPA_ScoresHistory.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_PPA_ReportsHistory"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_PPA_ReportsHistory.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_PPA_ReportsHistory.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_PPA_WFHistory"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_PPA_WFHistory.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_PPA_WFHistory.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_PPA_UMDelegates"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_PPA_UMDelegates.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_PPA_UMDelegates.sql"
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
		guiComponents.title.SetTitle1( [KPONOTIFICATIONS_XLATE.DBSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOPOSTPREAWARD' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPONOTIFICATIONS_XLATE.DBSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
