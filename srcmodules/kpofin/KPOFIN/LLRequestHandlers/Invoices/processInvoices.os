package KPOFIN::LLRequestHandlers::Invoices

public object processInvoices inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fHTMLFile = "processInvoices.html"
	public		String  fSessionID
	public		Dynamic	fSettings
	public		Dynamic	fExistsInvoiceTypes
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		request )
		
		Object		prgCtx = .PrgSession()
		Dynamic		settings	=	$KPOFIN.Utils.getSettings( prgCtx )
		.fSettings = ( settings )?settings:Assoc.CreateAssoc()
		
		if IsFeature(request, "sessionID")
			.fSessionID = request.sessionID
		end
		.fExistsInvoiceTypes = $KPOFIN.Utils.getInvoiceTypes( prgCtx )
		.fExistsInvoiceTypes = ( .fExistsInvoiceTypes.ok ) ? .fExistsInvoiceTypes.data : RecArray.Create({})
		return Undefined
	
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		string		titleStr =[KPOFIN.ProcessInvoices]
		title.SetPictogram( .ModStylesPrefix() + 'img\bulkupload.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( titleStr )
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( titleStr )
		pageManager.SetContentComponents( { livelink } )
		
		//.fGuiComponents.LocationDisplay.SetIsEnabled( true )
	end

end
