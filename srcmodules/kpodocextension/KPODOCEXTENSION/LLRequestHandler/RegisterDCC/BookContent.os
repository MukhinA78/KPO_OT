package KPODOCEXTENSION::LLRequestHandler::RegisterDCC

public object BookContent inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'BookContent'
	override	Dynamic	fHTMLFile = 'DCCWorkSpace/BookContent.html'
	
	override function void SubclassExecuteComponents()
		
		Assoc		guiComponents = .fGUIComponents
		Object	pageManager = .GetPageManager()
		String	img = .Img()
		
		guiComponents.Search.SetIsEnabled( false )
		
		guiComponents.Title.SetPictogram( img + 'kpotransmittalextension/reports32.png' )
		guiComponents.Title.SetPictogramAlt( 'Book Content' )
		guiComponents.Title.SetTitle1( 'Book Content' )
		guiComponents.Title.SetBGIMage( img + "defaultheader.gif" )
		
		guiComponents.Title.SetUserNameDisplay( TRUE )
		
		guiComponents.Title.fChicklet = 1
		
		Object  livelink  = guiComponents.livelink
		
		pageManager.SetTitleString( 'Book Content' )
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { livelink } )
	end
end