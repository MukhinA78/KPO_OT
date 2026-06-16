package KPOINTEGRATIONS::LLRequestHandlers

public object JOCReports inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#

	override	Boolean	fEnabled = true
	
	public 		Dynamic fRequest
	public		Dynamic fResponse

	override	Dynamic	fHTMLFile = "jocreports/index.html"

	override	Dynamic	fPrototype = {\
					{ "category", IntegerType, "Category", TRUE, Undefined },\
					{ "attrs", ListType, "Attributes", TRUE, Undefined}\
				}
				List 	fDictionaryAttrs = {}
				List	fDateAttrs = {}		
				String 	fCategoryName
				
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )

		Object		prgCtx		 = .PrgSession()
		
		DAPINODE categoryNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, .fArgs.category )
		
		if ( IsNotError( categoryNode ) && IsDefined( categoryNode ) )
			.fCategoryName = categoryNode.pNAME
			
		else
			.fError = "Cannot find category with ID = " + Str.String(.fArgs.category)
			return Undefined
		end
		
		Assoc		ret = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, .fArgs.category )
		if ret.ok
			Object rh = OS.NewTemp( KPODICTIONARIES::NoAdminLLRequestHandler::Get::GetCurrentDictionaryData )
			rh.fPrgCtx = prgCtx
			rh.fArgs = Assoc{"SCRIPT_NAME":"/otcs/cs.exe"}
			Assoc attr
			for attr in ret.value
				if attr.Type == 600		//Dictionary
					
					Record newRequest = Assoc.ToRecord(Assoc{	"currentDictionaryID":attr.DictionaryID,
																"limit":"1000",
																"page":"1"})
					Dynamic result = rh.Execute(Undefined, Undefined, newRequest)
					result = Web.FromJSON(result.JSONStr)
					
					attr.CurrentDictionaryData = result
					
					.fDictionaryAttrs = {@.fDictionaryAttrs, attr}
				elseif attr.Type == 10058	//Date
					.fDateAttrs = {@.fDateAttrs, attr}
				end
			end
			OS.Delete(rh)
		end
		
		//render navigation panel (optional)
		if IsFeature(request, "nodeLocation")
			Integer nodeLocation = Str.StringToInteger(request.nodeLocation)
			if IsUndefined(nodeLocation) || nodeLocation == 0
				return Undefined
			end
			DAPINODE node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, nodeLocation)
			if IsUndefined(node) || IsError(node)
				return Undefined
			end
			Object webNode = $WebNode.WebNodes.GetItem( $TypeFolder )
			
			Assoc tmpRequest = Assoc.FromRecord(request)
			tmpRequest.node = node
			request = Assoc.ToRecord(tmpRequest)
			
			Assoc response = Assoc{"data":Assoc{}}
			//response.data = Assoc{}
			Assoc location = webNode._Location(	prgCtx, request, response)
			if !location.ok
				return Undefined
			end
			//change standart folder icon and text to our report title
			Assoc lastItem = response.data.locationDisplay.locationInfo[-1]
			lastItem.actionItem = Undefined
			lastItem.imgLarge = '<img class="objectIconLarge" src="' + .ModStylesPrefix() + 'jocreports/reports32.png" alt="JOC Report" title="JOC Report">'
			lastItem.name = [KPOINTEGRATIONS.Report] + ": " + .fCategoryName
			lastItem.fullname = [KPOINTEGRATIONS.Report] + ": " + .fCategoryName
			
			.fRequest = request
			.fResponse = response
		end
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .ModStylesPrefix() + 'jocreports/reports32.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( [KPOINTEGRATIONS.Report] + ": " + .fCategoryName)
		
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString([KPOINTEGRATIONS.Report] + ": " + .fCategoryName)
		pageManager.SetContentComponents( { livelink } )
	end
end

