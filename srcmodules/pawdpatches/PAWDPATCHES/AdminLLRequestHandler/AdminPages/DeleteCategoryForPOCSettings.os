package PAWDPATCHES::AdminLLRequestHandler::AdminPages

public object DeleteCategoryForPOCSettings inherits PAWDPATCHES::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'AdminPages/DeleteCategoryForPOCSettings.html'
	public		Dynamic	fCategoriesList
	public		Dynamic	fSettings
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		//if( $recyclebin )
			.fCategoriesList = $PAWDNOTIFICATIONS.Utils.GetCategoriesList( prgCtx )
		//end
		
		Dynamic S = $PAWDPATCHES.Utils.getDeletedCategorySettings( prgCtx )
		if( S && S.ok )
			.fSettings = S.settings
		else
			.fSettings = Undefined
		end
		return undefined
	end
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWD_PATCHES.DeleteCategoryForPOCDescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDPATCHES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWD_PATCHES.DeleteCategoryForPOCDescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
