package KPOPOSTPREAWARD::LLRequestHandler::start

public Object start inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = "start/index.html"
	integer		feedBackRootFolderID
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		Object		prgCtx	= .PrgSession()
		assoc	cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		.feedBackRootFolderID = cs.feedBackRootFolderID
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .ModStylesPrefix() + 'img/tracker.png' )
		title.SetTitle1( "Feedback Creation" )
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( "Feedback Creation" )
		pageManager.SetContentComponents( { livelink } )
	end
end