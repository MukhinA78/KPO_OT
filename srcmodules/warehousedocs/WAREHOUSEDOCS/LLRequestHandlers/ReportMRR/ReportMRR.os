package warehousedocs::LLRequestHandlers::ReportMRR

public object ReportMRR inherits warehousedocs::LLRequestHandlers::LLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'reports'
	override	Dynamic	fHTMLFile = 'reportMRR.html'
	
	override function void SubclassExecuteComponents()
		
		Assoc		guiComponents = .fGUIComponents
		Object	pageManager = .GetPageManager()
		String	img = .Img()
		
		guiComponents.Search.SetIsEnabled( false )
		
		guiComponents.Title.SetPictogram( img + 'kpotransmittalextension/reports32.png' )
		guiComponents.Title.SetPictogramAlt( [WAREHOUSEDOCS_HTML_LABEL.MRRReport] )
		guiComponents.Title.SetTitle1( [WAREHOUSEDOCS_HTML_LABEL.MRRReport] )
		guiComponents.Title.SetBGIMage( img + "defaultheader.gif" )
		
		guiComponents.Title.SetUserNameDisplay( TRUE )
		
		guiComponents.Title.fChicklet = 1
		
		Object  livelink  = guiComponents.livelink
		
		pageManager.SetTitleString( [WAREHOUSEDOCS_HTML_LABEL.MRRReport] )
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { livelink } )
	end
end