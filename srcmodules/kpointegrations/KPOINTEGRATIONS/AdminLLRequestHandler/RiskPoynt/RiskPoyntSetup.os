package KPOINTEGRATIONS::AdminLLRequestHandler::RiskPoynt

public object RiskPoyntSetup inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'RiskPoynt/settings.html'
	public		Dynamic	fResponse

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Dynamic		res
		.fResponse = Assoc.CreateAssoc()
		.fResponse.data = Assoc.CreateAssoc()
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		retVal
		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'RiskPoyntSettings' )
		
		if IsUndefined( res ) or IsError( res )
				retVal.ok = false
				retVal.errMsg = "Cannot read settings"
		end
		if IsDefined(res)
			/*
			.fResponse.data.categoryID 	= res.categoryID
			.fResponse.data.profileTypeAttrID 	= res.profileTypeAttrID
			.fResponse.data.ATSProcessAttrID 	= res.ATSProcessAttrID
			.fResponse.data.attNumID 	= res.attNumID
			.fResponse.data.ATSHost 	= res.ATSHost
			.fResponse.data.AttrsForCopy = res.AttrsForCopy
			*/
			.fResponse.data = res
		end
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPOINTEGRATIONS.RiskPoyntSetup] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPOINTEGRATIONS.RiskPoyntSetup] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
