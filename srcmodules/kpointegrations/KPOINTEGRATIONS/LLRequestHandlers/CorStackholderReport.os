package KPOINTEGRATIONS::LLRequestHandlers

public object CorStackholderReport inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	
	public 		Dynamic fRequest
	public		Dynamic fResponse

	override	Dynamic	fHTMLFile = "correports/index.html"

	override	Dynamic	fPrototype = {\
					{ "category", IntegerType, "Category", TRUE, Undefined }\
				}
				
				Assoc	fDocTypeAttr
				Assoc	fYearAttr
	
				
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )

		Object prgCtx = .PrgSession()
		
		Assoc ret = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, .fArgs.category )		
		if ret.ok
			Assoc attr
			for attr in ret.value
				if( attr.DisplayName == "Document Type" )
					.fDocTypeAttr = attr
				elseif ( attr.DisplayName == "Year" )
					.fYearAttr = attr
				end
			end
		end
		
		return Undefined
	end	
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
	
	
		title.SetPictogram( .ModStylesPrefix() + 'reports/reports32.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( "Statistical data of correspondence" )
		//title.SetTitle2( Str.Format([KPOCORRESPONDENCE.TypeForName], .fArgs.Type, .fOriginalName))
		
		//.fGUIComponents.Search.SetIsEnabled( false )
		//.fGUIComponents.Menu.SetIsEnabled( false )
				
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString("Statistical data of correspondence")
		pageManager.SetContentComponents( { livelink } )
		
		//.fGuiComponents.LocationDisplay.SetIsEnabled( true )

	end
				
end
