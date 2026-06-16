package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object employeeReport inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'reports'
	override	Dynamic	fHTMLFile = 'employeeReport.html'
	
	override function void SubclassExecuteComponents()
		
		Assoc		guiComponents = .fGUIComponents
		Object	pageManager = .GetPageManager()
		String	img = .Img()
		
		guiComponents.Search.SetIsEnabled( false )
		
		guiComponents.Title.SetPictogram( img + 'kpotransmittalextension/reports32.png' )
		guiComponents.Title.SetPictogramAlt( 'Employee Report' )
		guiComponents.Title.SetTitle1( 'Employee Report' )
		guiComponents.Title.SetBGIMage( img + "defaultheader.gif" )
		
		guiComponents.Title.SetUserNameDisplay( TRUE )
		
		guiComponents.Title.fChicklet = 1
		
		Object  livelink  = guiComponents.livelink
		
		pageManager.SetTitleString( 'Employee Report' )
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { livelink } )
	end
end