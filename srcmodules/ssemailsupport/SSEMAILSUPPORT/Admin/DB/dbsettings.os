package SSEMAILSUPPORT::Admin::DB

public object dbsettings inherits SSEMAILSUPPORT::Admin::AdminLLRequestHandler

	override	String	fHTMLFile = 'DB\index.html'
	public		Assoc	fDBData
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		confAssoc
		integer		i = 1
		confAssoc.scriptsFolderPath = $Kernel.ModuleSubsystem.GetItem('SSEMAILSUPPORT').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator()
		confAssoc.data = Assoc.CreateAssoc()
		confAssoc.data.( i ) = Assoc.CreateAssoc()
		confAssoc.data.( i ).DBObjectName = "SSEmailTemplates"
		confAssoc.data.( i ).DBObjectType = "table"
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) )
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists
		confAssoc.data.( i ).InstallScriptName = "Install_SSEmailTemplates.sql"
		confAssoc.data.( i ).DeleteScriptName = "Delete_SSEmailTemplates.sql"
		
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
		guiComponents.title.SetTitle1( [SSEMAILSUPPORT_LABELS.AdminSchema] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'SSEMAILSUPPORT' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [SSEMAILSUPPORT_LABELS.AdminSchema] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
