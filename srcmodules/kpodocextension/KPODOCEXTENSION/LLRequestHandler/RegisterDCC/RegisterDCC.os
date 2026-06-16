package KPODOCEXTENSION::LLRequestHandler::RegisterDCC

public object RegisterDCC inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'register'
	override	Dynamic	fHTMLFile = 'DCCWorkSpace/Register.html'
	
	override function void SubclassExecuteComponents()
		
		Assoc		guiComponents = .fGUIComponents
		Object	pageManager = .GetPageManager()
		String	img = .Img()
		
		guiComponents.Search.SetIsEnabled( false )
		
		guiComponents.Title.SetPictogram( img + 'kpotransmittalextension/reports32.png' )
		guiComponents.Title.SetPictogramAlt( 'Register DCC' )
		guiComponents.Title.SetTitle1( 'Register DCC' )
		guiComponents.Title.SetBGIMage( img + "defaultheader.gif" )
		
		guiComponents.Title.SetUserNameDisplay( TRUE )
		
		guiComponents.Title.fChicklet = 1
		
		Object  livelink  = guiComponents.livelink
		pageManager.SetTitleString( 'Register DCC' )
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { livelink } )
		
	end
end