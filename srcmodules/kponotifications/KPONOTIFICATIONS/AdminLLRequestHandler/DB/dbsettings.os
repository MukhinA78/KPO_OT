package KPONOTIFICATIONS::AdminLLRequestHandler::DB

public object dbsettings inherits KPONOTIFICATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'DB/index.html'
	public		Assoc	fDBData;
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		confAssoc
		integer		i = 1
		confAssoc.scriptsFolderPath = $Kernel.ModuleSubsystem.GetItem('KPONOTIFICATIONS').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()
		confAssoc.data = Assoc.CreateAssoc()
		
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsMap"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsMap.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsMap.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsAttrsMap"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsAttrsMap.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsAttrsMap.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsConditions"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsConditions.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsConditions.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsWFConditions"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsWFConditions.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsWFConditions.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsRecipientsMap"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsRecipientsMap.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsRecipientsMap.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsQueueWrite"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsQueueWrite.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsQueueWrite.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsSent"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsSent.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsSent.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsSentLog"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsSentLog.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsSentLog.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsLog"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsLog.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsLog.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsActionsMap"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsActionsMap.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsActionsMap.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsCcMap"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsCcMap.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsCcMap.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsUnsubscribe"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsUnsubscribe.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsUnsubscribe.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsQueue"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsQueue.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsQueue.sql"
		i += 1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "KPONotificationsSQL"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_KPONotificationsSQL.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_KPONotificationsSQL.sql"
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
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPONOTIFICATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPONOTIFICATIONS_XLATE.DBSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
