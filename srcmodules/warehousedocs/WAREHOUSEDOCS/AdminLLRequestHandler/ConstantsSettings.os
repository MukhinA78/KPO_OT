package WAREHOUSEDOCS::AdminLLRequestHandler

public object ConstantsSettings inherits WAREHOUSEDOCS::AdminLLRequestHandler::AdminLLRequestHandler
	
	override	String	fHTMLFile = 'admin/constantssettings.html'
	Assoc		fSettings
	Dynamic		fExistsCategories
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = .fPrgCtx
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		.fSettings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'ConstantsSettings' )
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [WAREHOUSEDOCS_HTML_LABEL.ConstantsSetting] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'WAREHOUSEDOCS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [WAREHOUSEDOCS_HTML_LABEL.ConstantsSetting] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
