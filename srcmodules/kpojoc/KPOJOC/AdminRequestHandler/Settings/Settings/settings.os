package KPOJOC::AdminRequestHandler::Settings::Settings

public object settings inherits KPOJOC::AdminRequestHandler::AdminRequestHandler
	override	String	fHTMLFile = 'settings\settings\index.html'
	//public		Dynamic	fSettings
	public		Dynamic	fExistsClassifications
	public		Dynamic fExistsWFMaps
	public		Dynamic fExistsEmailTemplates
	public		Dynamic fExistsCategories
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	=	.PrgSession();
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		.fExistsWFMaps = $kpowfextention.WFUtils.getAllWFMaps( prgCtx )
		.fExistsEmailTemplates = .getExistEmailsTemplate( prgCtx )
		Dynamic		allCategories = $PAWDAttributes.Utils.GetCategoriesList( prgCtx )
		.fExistsCategories = ( allCategories.ok ) ? allCategories.value : {}
		return undefined
	end
	
	function recarray getExistEmailsTemplate( object prgCtx )
		string sqlStr = "select [Attr_TemplateName] as Name, [Attr_TemplatePath] as Path from  [KPO_JOC_Resolution_EMail_Templates]"
		assoc dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( dbRes.ok && length( dbRes.data ) > 0 )
			return dbRes.data
		end
		return RecArray.Create({"ID", "Name", "Path"})
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPOJOC.TitleSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOJOC' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOJOC.TitleSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end

