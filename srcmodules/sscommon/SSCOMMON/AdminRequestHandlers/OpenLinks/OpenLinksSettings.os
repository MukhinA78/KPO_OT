package SSCOMMON::AdminRequestHandlers::OpenLinks

public object OpenLinksSettings inherits SSCOMMON::SSCommonAdminLLRequestHandler
	override	Dynamic	fHTMLFile = "openlinks\settings.html"
	override	Boolean	fEnabled = 	true
	public		Dynamic	fData
	public		dynamic	fAvailableObjectTypes
	public		Dynamic	fExistsClassifications
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		request )
		
		Object		prgCtx = .PrgSession()
		.fData = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'OpenLinksSettings' )
		Assoc		checkVal = $DocTemplates.UIAdapter.GetUIDataForConfigureSubTypesPage()
		Dynamic		item
		
		RecArray returnData = RecArray.Create( { "Img", "ID", "Name" } )
		if ( checkVal.ok == true ) 
			Dynamic	STData = checkVal.uiData.nodeDisplayInfo
			for item in STData
				string gif = item.WebNode.GIF()
				
				RecArray.AddRecord( returnData, { gif, item.WebNode.fSubtype, item.Name } )
			end
			.fAvailableObjectTypes = returnData
		end
		Dynamic		allClass = $SSCommon.Utils.getClassificationsList( prgCtx )
		.fExistsClassifications = ( allClass.ok ) ? allClass.value : {}
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [SSCOMMON.OpenLinksSettings] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'sscommon' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [SSCOMMON.OpenLinksSettings] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
