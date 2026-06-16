package KPONOTIFICATIONS::LLRequestHandler

public object Unsubscribe inherits KPONOTIFICATIONS::LLRequestHandler::LLRequestHandler
	override	String	fHTMLFile = 'Unsubscribe/index.html'
	override	Boolean fEnabled	= true
	String		fMessage
	override	List	fPrototype = { { 'RuleID', IntegerType, 'RuleID', FALSE } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		assoc res = $KPONOTIFICATIONS.Utils.updateUnsubscribeList( prgCtx, r.RuleID, prgCtx.fUSession.fUserID )
		if( res.ok )
			.fMessage	=	[KPONOTIFICATIONS_XLATE.SubscribeSuccess]
		else
			.fMessage	=	res.errMsg
		end
		
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents
		Dynamic		icon = .Img() + "kponotifications/img/no-email.png"
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [KPONOTIFICATIONS_XLATE.Unsubscribe] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPONOTIFICATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [KPONOTIFICATIONS_XLATE.Unsubscribe] )
	end
end
