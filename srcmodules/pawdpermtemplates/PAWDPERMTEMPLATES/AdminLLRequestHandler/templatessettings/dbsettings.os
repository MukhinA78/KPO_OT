package PAWDPERMTEMPLATES::AdminLLRequestHandler::templatessettings

public object dbsettings inherits PAWDPERMTEMPLATES::AdminLLRequestHandler::AdminLLRequestHandler
	override	Dynamic	fHTMLFile = 'templatessettings/dbssettings.html'
	public		Assoc	fDBData;
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		confAssoc
		integer		i = 1;
		confAssoc.scriptsFolderPath = $Kernel.ModuleSubsystem.GetItem('PAWDPERMTEMPLATES').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator();
		confAssoc.data = Assoc.CreateAssoc();
		confAssoc.data.( i ) = Assoc.CreateAssoc();
		confAssoc.data.( i ).DBObjectName = "PAWDPermTemplatesIDS";
		confAssoc.data.( i ).DBObjectType = "table";
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) );
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists;
		confAssoc.data.( i ).InstallScriptName = "Install_PAWDPermTemplatesIDS.sql";
		confAssoc.data.( i ).DeleteScriptName = "Delete_PAWDPermTemplatesIDS.sql";
		i += 1;
		confAssoc.data.( i ) = Assoc.CreateAssoc();
		confAssoc.data.( i ).DBObjectName = "PAWDPermTemplatesData";
		confAssoc.data.( i ).DBObjectType = "table";
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) );
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists;
		confAssoc.data.( i ).InstallScriptName = "Install_PAWDPermTemplatesData.sql";
		confAssoc.data.( i ).DeleteScriptName = "Delete_PAWDPermTemplatesData.sql";
		i += 1;
		confAssoc.data.( i ) = Assoc.CreateAssoc();
		confAssoc.data.( i ).DBObjectName = "PAWDDFRightsPrevAudit";
		confAssoc.data.( i ).DBObjectType = "table";
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) );
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists;
		confAssoc.data.( i ).InstallScriptName = "Install_PAWDDFRightsPrevAudit.sql";
		confAssoc.data.( i ).DeleteScriptName = "Delete_PAWDDFRightsPrevAudit.sql";
		i += 1;
		confAssoc.data.( i ) = Assoc.CreateAssoc();
		confAssoc.data.( i ).DBObjectName = "PAWDDFRightsLog";
		confAssoc.data.( i ).DBObjectType = "table";
		confAssoc.data.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, confAssoc.data.( i ) );
		confAssoc.data.( i ).isAbsent = !confAssoc.data.( i ).isExists;
		confAssoc.data.( i ).InstallScriptName = "Install_PAWDDFRightsLog.sql";
		confAssoc.data.( i ).DeleteScriptName = "Delete_PAWDDFRightsLog.sql";
		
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
		guiComponents.title.SetTitle1( [PAWDPERMTEMPLATES_HTML_LABEL.dbsettingsdescr] );
		guiComponents.title.SetUserNameDisplay( false );
		guiComponents.title.SetChickletClickable( false );		
		guiComponents.Search.SetIsEnabled( false );
		guiComponents.Menu.SetIsEnabled( true );				
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDPERMTEMPLATES' ).HTMLPrefix(), .fHTMLFile );
		pageManager.SetContentComponents( { guiComponents.livelink } );
		pageManager.SetTitleString( [PAWDPERMTEMPLATES_HTML_LABEL.dbsettingsdescr] );
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html";
	end
end
