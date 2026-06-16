package PAWDPERMTEMPLATES::AdminLLRequestHandler::templatessettings

public object templatessettings inherits PAWDPERMTEMPLATES::AdminLLRequestHandler::AdminLLRequestHandler
	Assoc		fPermConst;
	override	Dynamic	fHTMLFile = 'templatessettings/templatessettings.html'
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		.fPermConst = Assoc{ 	"pRemove": $PRemoveNode,
								"pSee":$PSee,
								"pSeeContents":$PSeeContents,
								"pModify":$PModify,
								"pEditAtts":$PEditAtts,
								"pEditPerms":$PEditPerms,
								"pDeleteVersions":$PDeleteVersions,
								"pDelete":$PDelete,
								"pReserve":$PCheckout,
								"pCreate":$PCreateNode
							}
		return undefined
	end
	override function SubclassExecuteComponents()		
		Object		pageManager = .GetPageManager();
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png";
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix();
		guiComponents.title.SetPictogram( icon );
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] );
		guiComponents.title.SetTitle1( [PAWDPERMTEMPLATES_HTML_LABEL.templatessettingsdescr] );
		guiComponents.title.SetUserNameDisplay( false );
		guiComponents.title.SetChickletClickable( false );		
		guiComponents.Search.SetIsEnabled( false );
		guiComponents.Menu.SetIsEnabled( true );				
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDPERMTEMPLATES' ).HTMLPrefix(), .fHTMLFile );
		pageManager.SetContentComponents( { guiComponents.livelink } );
		pageManager.SetTitleString( [PAWDPERMTEMPLATES_HTML_LABEL.templatessettingsdescr] );
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html";
	end
end
