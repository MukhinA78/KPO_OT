package SSCOMMON::AdminRequestHandlers::db

public Object dbSettings inherits SSCOMMON::SSCommonAdminLLRequestHandler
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
		confAssoc.scriptsFolderPath = $Kernel.ModuleSubsystem.GetItem('SSCOMMON').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()
		confAssoc.data = Assoc.CreateAssoc()
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "kpo_logtable"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "install_kpo_logtable.sql"
		confAssoc.data.( i ).DeleteScriptName = "drop_kpo_logtable.sql"
		i+=1
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "kpo_log_settings"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).order = i
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "install_kpo_log_settings.sql"
		confAssoc.data.( i ).DeleteScriptName = "drop_kpo_log_settings.sql"
		//i+=1
		
		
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
		guiComponents.title.SetTitle1( "SSCOMMON module DB settings" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'SSCOMMON' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "SSCOMMON module DB settings" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
