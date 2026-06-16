package KPOINTEGRATIONS::AdminLLRequestHandler::AssignAttrValueFromRoot

public object assignAttrValue inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'AssignAttrValueFromRoot\index.html'
	override	List	fPrototype = { \
							{ 'parentID', IntegerType, 'parentID', true }, \
							{ 'SubType', IntegerType, 'SubType', true }, \
							{ 'Query', StringType, 'Query', true }, \
							{ 'RangeCount', IntegerType, 'RangeCount', true } \
						}

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		//Object		prgCtx	 = .PrgSession()
		return undefined
	end
	override function SubclassExecuteComponents()		
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( "Assign attribute value from root folder" )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )		
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )				
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( "Assign attribute value from root folder" )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
end
