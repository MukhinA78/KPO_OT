package REPORTS::ReportsLLRequstHandlers

public Object ReportsSmart inherits WEBLL::LLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'reports'
	override	Dynamic	fHTMLFile = 'reports.html'
				Dynamic fLogoFile = Undefined
				Dynamic fCurrentUserID = Undefined
				Dynamic fCurrentUserName = Undefined
				Dynamic fCurrentUserConfig = Undefined
	override function void SubclassExecuteComponents()
		
		Assoc		guiComponents = .fGUIComponents
		Object	pageManager = .GetPageManager()
		//String	img = .Img()
		
		.fCurrentUserName = .fPrgCtx.fUSession.fUserName
		.fCurrentUserID = .fPrgCtx.fUSession.fUserID
		assoc res = $REPORTS.ReportsUtils.getUserGonfigs(.fPrgCtx, .fCurrentUserID)
		.fCurrentUserConfig = RecArray.Create({"Id", "ReportId", "ConfigName", "Config"})
		if (res.ok)
			.fCurrentUserConfig = res.data
		end
		
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Footer.SetIsEnabled( false )
		guiComponents.Header.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( false )
		guiComponents.LLMasthead.SetIsEnabled( false )
		guiComponents.Title.SetIsEnabled( false )
		
		/*guiComponents.Title.SetPictogram( img + 'reports/img/reports32.png' )
		guiComponents.Title.SetPictogramAlt( [REPORTS.ReportsDashboard] )
		guiComponents.Title.SetTitle1( [REPORTS.ReportsDashboard] )
		guiComponents.Title.SetBGIMage( img + "defaultheader.gif" )
		
		guiComponents.Title.SetUserNameDisplay( TRUE )
		
		guiComponents.Title.fChicklet = 1*/
		
		Object  livelink  = guiComponents.livelink
		
		/*pageManager.SetTitleString( [REPORTS.ReportsDashboard] )*/
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { livelink } )
		
		.fLogoFile = CAPI.IniGet( .fprgCtx.fDbConnect.fLogin, 'reports', 'LogoFile' )
		
		if IsError( .fLogoFile ) || IsUnDefined( .fLogoFile )
			
			.fLogoFile = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII='
		end
	end

end
