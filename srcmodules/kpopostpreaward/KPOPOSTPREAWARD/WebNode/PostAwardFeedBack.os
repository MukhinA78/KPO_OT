package KPOPOSTPREAWARD::WebNode

public Object PostAwardFeedBack inherits KPOPOSTPREAWARD::WebNode::WebNode
	override	Dynamic	fSubType = 800100
	override	Boolean	fEnabled = true
	override	List fParentApplTypes = {0} 
	
	override	string fGIF = "img/PAFB16.png"
	override	Boolean	fUseFullPath = true
	override	String	fGIFSmallIconMapClass = ''
	override	Boolean fDragAndDropAllowed = true
	override	Boolean fAddable = true
	
	
	//	Set command names.
	override	List fCmdNames =\
			{\
				{ "Open", "Browse" },\
				\
				//{ "Attributes" },\
				//{ "Browse" },\
				//{ "Copy" },\
				//{ "CreateAlias" },\
				//{ "CreateChild" },\
				{ "Delete" },\
				//{ "EditConfig" },\
				//{ "Properties" },\
				//{ "Move" },\
				{ "Permissions" }\
			}
	override	List fCmdNamesInfo =\
			{\
				{ "Audit" },\
				{ "Properties" }
			}
	
	override function void _BrowseGUIComponentsSubclass( \
		Object	prgCtx, \
		Dynamic	request, \
		Dynamic	response )
		
		Assoc 	guiComponents = response.data.guiComponents
		Object	pageManager = response.data.pageManager
		Object	root = $WebNode.WebNodes.GetItem( response.data.path.rootSubtype )
		
		// WebNode overrides go here.
		if ( this != root )
			root._BrowseGUIComponents( prgCtx, request, response )
		end
		
		guiComponents.additem.SetIsEnabled( false )
		guiComponents.additemtoolbar.SetIsEnabled( true )
	
		response.data.pageManager = pageManager
		response.data.guiComponents = guiComponents
		
	end
end
