package KPOINTEGRATIONS::AdminLLRequestHandler::AKS_DOCS

public object kpoaksgetownersandmanagerssetting inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	String	fHTMLFile = 'aks_docs/kpoaksgetownersandmanagerssetting.html'
 	public		Dynamic		fSettings
	public		Dynamic		fExistsCategories
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()		
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )			
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'Aks_Docs_Settings' )	
		.fSettings = ( settings )?settings:Assoc.CreateAssoc()
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		return undefined
	end
	
	override function SubclassExecuteComponents()		
		Object		pageManager = .GetPageManager();
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png";
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix();
		guiComponents.title.SetPictogram( icon );
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] );
		guiComponents.title.SetTitle1( [KPOINTEGRATIONS_HTML_LABEL.GetOwnerAndManagersSettings] );
		guiComponents.title.SetUserNameDisplay( false );
		guiComponents.title.SetChickletClickable( false );		
		guiComponents.Search.SetIsEnabled( false );
		guiComponents.Menu.SetIsEnabled( true );				
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile );
		pageManager.SetContentComponents( { guiComponents.livelink } );
		pageManager.SetTitleString( [KPOINTEGRATIONS_HTML_LABEL.GetOwnerAndManagersSettings] );
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html";
	end
	
end