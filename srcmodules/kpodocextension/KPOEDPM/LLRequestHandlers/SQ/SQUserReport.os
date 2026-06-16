package KPOEDPM::LLRequestHandlers::SQ

public Object SQUserReport inherits KPOEDPM::LLRequestHandlers::LLRequestHandler
	
	override	Dynamic	fHTMLFile = 'KPOEDPM/SQ/indexus.html'
	override	String	fFuncPrefix = 'kpoedpm'
	override	Boolean	fEnabled = TRUE

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )

		//constants -> change to calculated based on group
		Boolean		isAdmin = true
		String		dataType = 'FullRegister'
		
		//get properties
		
		return Undefined

	end


	override function SubclassExecuteComponents()
		
		Object		pageManager 
		Object 		guiComponents
		Object		title
		
		Object		sbrokerModule = .Module()
		String		sbrokerHTMLPrefix = sbrokerModule.HTMLPrefix()
		
		guiComponents = .fGUIComponents
		pageManager = .GetPageManager()
		
		title = guiComponents.title
		title.SetTitle1( "SQ Report" )
		title.SetBGImage( .ModImg( "webdoc","customview-pictogram.gif" ) )
		title.SetPictogram( .ModImg( "webdoc","customview-pictogram.gif" ) )
		title.SetPictogramAlt( ' ' )
		
		guiComponents.livelink.SetContentHTMLFile( sbrokerHTMLPrefix, .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "SQ Report" )
		pageManager.SetOnLoadScript( "" )
		guiComponents.footer.setisenabled(false)
		guiComponents.Search.SetIsEnabled(false)
		guiComponents.SearchNewLocation.SetIsEnabled(false)

	end

end
