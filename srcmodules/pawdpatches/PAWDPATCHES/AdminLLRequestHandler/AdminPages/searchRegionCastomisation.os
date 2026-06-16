package PAWDPATCHES::AdminLLRequestHandler::AdminPages

public object searchRegionCastomisation inherits PAWDPATCHES::AdminLLRequestHandler::AdminLLRequestHandler
	override	String	fHTMLFile = 'AdminPages/searchRegionCastomisation.html'
	public		Dynamic	fCategoriesList
	public		Dynamic	fSettings
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		.fCategoriesList = $PAWDNOTIFICATIONS.Utils.GetCategoriesList( prgCtx )
		Dynamic		res = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'castomisationSearchSettings' )
		if( IsNotError( res ) )
			.fSettings = Str.StringToValue( res )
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
		guiComponents.title.SetTitle1( [PAWD_PATCHES.searchRegionCastomisationDescr] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDPATCHES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWD_PATCHES.searchRegionCastomisationDescr] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
