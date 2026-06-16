package KPOFIN::LLRequestHandlers::Invoices

public Object processBTPInvoices inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fHTMLFile = "processBTPInvoices.html"
	public		Dynamic	fSettings
	public		Dynamic	fExistsInvoiceTypes
	
	override	List fPrototype =\
			{\
				{ "location", IntegerType, "location", true, 0} \
			}
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		request )
		
		Object		prgCtx = .PrgSession()
		Dynamic		settings	=	$KPOFIN.Utils.getSettings( prgCtx )
		.fSettings = ( settings )?settings:Assoc.CreateAssoc()
		
		if .fArgs.location == 0 //default
			Assoc res = $KPOFIN.Utils.getStatusFolder( prgCtx, settings.invRegistratorsParentID, settings, "New Invoice" )
			if( !res.ok )
				.fError = res.status
				return Undefined
			end
			.fArgs.location = res.node.pID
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
