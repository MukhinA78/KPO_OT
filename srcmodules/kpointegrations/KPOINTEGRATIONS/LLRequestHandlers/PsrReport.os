package KPOINTEGRATIONS::LLRequestHandlers

public object PsrReport inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = "PSR/report.html"
		
	override	Dynamic	fPrototype = {\
					{ "category", IntegerType, "Category", TRUE, Undefined }, \
					{ "pr", StringType, "PR Number", TRUE, Undefined}
				}
			
	public 		Dynamic fRequest
	public		Dynamic fResponse
	
	String 		fCategoryName
		
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )		
		
		Object prgCtx = .PrgSession()
		DAPINODE categoryNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, .fArgs.category )
		
		if ( IsNotError( categoryNode ) && IsDefined( categoryNode ) )
			.fCategoryName = categoryNode.pNAME			
		else
			.fError = "Cannot find category with ID = " + Str.String(.fArgs.category)
			return Undefined
		end
				
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .ModStylesPrefix() + 'reports/reports32.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( "List of documents (" + .fCategoryName + ")")
		////title.SetTitle2( Str.Format([KPOCORRESPONDENCE.TypeForName], .fArgs.Type, .fOriginalName))
		
		////.fGUIComponents.Search.SetIsEnabled( false )
		////.fGUIComponents.Menu.SetIsEnabled( false )
				
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString(.fCategoryName)
		pageManager.SetContentComponents( { livelink } )
		
		//.fGuiComponents.LocationDisplay.SetIsEnabled( true )
	end	
	
end
