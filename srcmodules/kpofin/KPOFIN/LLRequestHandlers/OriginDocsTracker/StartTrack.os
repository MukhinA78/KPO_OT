package KPOFIN::LLRequestHandlers::OriginDocsTracker

public Object StartTrack inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = "OriginDocsTracker/index.html"
	Boolean		fPerformerIsUser
	public Integer		fCurrentUserID
	
	dynamic		fFilerYears
	dynamic		fDepartments
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		Object		prgCtx	= .PrgSession()
		
		.fCurrentUserID = prgCtx.fUserID
		assoc	cs = $KPOFIN.Utils.getSettings( prgCtx )
		string		sqlStr =	" select Attr_RecordID id, Attr_Year [name] from KPO_FIN_InvoiceYears "
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		.fFilerYears = res.data
		.fPerformerIsUser = true
		
		sqlStr =	"select 0 id, 'all' [name] " + \
								" union all " + \
								" select Attr_RecordID id, Attr_Code [name] from KPO_FIN_InvoiceDepartments "
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		.fDepartments = res.data
		
		
		Object	dapiCtx		= prgCtx.DSession()
		Integer	userID = dapiCtx.fUserID
		assoc userInG = $KPOFIN.Utils.IsUserInGroup( prgCtx, \
			userID, \
			cs.accountantGroupID )
		if( userInG.ok && userInG.found )
			.fPerformerIsUser = false
		end
		
		return undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .ModStylesPrefix() + 'img/tracker.png' )
		//title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( [KPOFIN.OrignDocTracker] )
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( [KPOFIN.OrignDocTracker] )
		pageManager.SetContentComponents( { livelink } )
	end
end
