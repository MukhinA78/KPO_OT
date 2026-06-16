package KPOINTEGRATIONS::AdminLLRequestHandler::DB

public object dbConfigure inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'DB/index.html'
	public		Assoc	fDBData;
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		confAssoc
		integer		i = 1
		confAssoc.scriptsFolderPath = $Kernel.ModuleSubsystem.GetItem('KPOINTEGRATIONS').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()
		confAssoc.data = Assoc.CreateAssoc()
		
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPOFolderOrganizeSettings"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPOFolderOrganizeSettings.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPOFolderOrganizeSettings.sql"
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_DeleteNodesLog"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_DeleteNodesLog.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_DeleteNodesLog.sql"
		
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_PSR_Settings"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_PSR_Settings.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_PSR_Settings.sql"
		
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "PMEDOCS_UNILINK"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_PMEDOCS_UNILINK.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_PMEDOCS_UNILINK.sql"
		
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPO_SignDelete_History"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPO_SignDelete_History.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPO_SignDelete_History.sql"
		
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "kpo_category_update_queue"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_kpo_category_update_queue.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_kpo_category_update_queue.sql"
		
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "kpo_category_update_queues_info"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_kpo_category_update_queues_info.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_kpo_category_update_queues_info.sql"
		
		.fDBData = confAssoc
		return undefined
	end
	override function SubclassExecuteComponents()		
		Object		pageManager = .GetPageManager();
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png";
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix();
		guiComponents.title.SetPictogram( icon );
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] );
		guiComponents.title.SetTitle1( [KPOINTEGRATIONS_HTML_LABEL.dbConfigure] );
		guiComponents.title.SetUserNameDisplay( false );
		guiComponents.title.SetChickletClickable( false );		
		guiComponents.Search.SetIsEnabled( false );
		guiComponents.Menu.SetIsEnabled( true );				
		guiComponents.livelink.SetContentHTMLFile( .Module( 'kpointegrations' ).HTMLPrefix(), .fHTMLFile );
		pageManager.SetContentComponents( { guiComponents.livelink } );
		pageManager.SetTitleString( [KPOINTEGRATIONS_HTML_LABEL.dbConfigure] );
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html";
	end
end
