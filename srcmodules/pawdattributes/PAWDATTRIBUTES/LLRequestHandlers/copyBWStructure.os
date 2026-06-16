package PAWDATTRIBUTES::LLRequestHandlers

public object copyBWStructure inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler

	override	String	fHTMLFile = 'copyBWStructure/copyBWStructure.html';
	override	List	fPrototype = { 
		{ 'objID', IntegerType, 'objID', FALSE }
	}
	public		String	fNextUrl
	public		Integer	fObjID
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		.fNextUrl	= r.NextUrl
		.fObjID = r.objID
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [PAWDATTRIBUTES_HTML_LABEL.CopyBWStructureXLATEMsg] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'PAWDATTRIBUTES' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWDATTRIBUTES_HTML_LABEL.CopyBWStructureXLATEMsg] )
	end
end