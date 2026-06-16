package KPOFIN::LLRequestHandlers::BulkUpload

public object BulkUploadExternal inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = "BulkUpload\BulkUploadExternal.html"
	public		Dynamic	fAccountants
	public		Dynamic	fSectionHeads
	public		Dynamic	fSeniorAccountants
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		Dynamic	settings	=	$KPOFIN.Utils.getSettings( r.prgCtx )
		.fAccountants	= $KPOFIN.Utils.getUsersOfGroup( r.prgCtx, settings.accountantGroupID )
		.fSectionHeads	= $KPOFIN.Utils.getUsersOfGroup( r.prgCtx, settings.SHGroupID )
		.fSeniorAccountants	= $KPOFIN.Utils.getUsersOfGroup( r.prgCtx, settings.seniorAccountantsGroupID )
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		string		titleStr = [KPOFIN.BulkUploadExternal]
		title.SetPictogram( .ModStylesPrefix() + 'img\bulkupload.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( titleStr )
		
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( titleStr )
		pageManager.SetContentComponents( { livelink } )
	end
end
