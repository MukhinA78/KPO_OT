package KPOINTEGRATIONS::LLRequestHandlers

public object JOCMultiReport inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	
	public 		Dynamic	fRequest
	public		Dynamic	fResponse
				List	fFilterAttrs = {}
	public		string	fTitle

	override	Dynamic	fHTMLFile = "jocreports/multiReport.html"
	override	Dynamic	fPrototype = {\
					{ "configID", StringType, "configID", FALSE}\
				}
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )

		Object		prgCtx		 = .PrgSession()
		Dynamic	res
		
		.fTitle = IsFeature(request, 'title') ? request.title : Undefined
		Dynamic inputParams = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'JOCMultiReport', Undefined)
		if IsUndefined(inputParams)
			.fError = "Cannot read input params from KIni"
			return Undefined
		end
		if !Assoc.IsKey(inputParams, .fArgs.configID)
			.fError = "Not found configuration for report"
			return Undefined
		end
		inputParams = inputParams.(.fArgs.configID)
		/*
		Str.StringToValue("A<1,?," + \
		"'categories'={3620428,3620425,3620427}," + \
		"'filters'={'Year','Month','Document Type','Project','Reference Number','Correspondence Type','Date','Subject','Prepared By','Submitted To'}," + \
		"'columns'={'Year','Project Name','Document Type','Referenced Number','Subject','Title','Prepared by','Linked Document','Submitted To','Delivery Date','Comments'}>")
		*/
		Assoc categories = Assoc{}, allAttrs = Assoc{}
		Integer categoryID
		Assoc attr
		
		for categoryID in inputParams.categories
			res = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, categoryID )
			if res.ok
				categories.(categoryID) = res.value
			end
			for attr in res.value
				allAttrs.(attr.DisplayName) = attr // we calculate all attr of all categories
			end
		end
		
		String filterName
		Object rh = OS.NewTemp( KPODICTIONARIES::NoAdminLLRequestHandler::Get::GetCurrentDictionaryData )
		rh.fPrgCtx = prgCtx
		rh.fArgs = Assoc{"SCRIPT_NAME":"/otcs/cs.exe"}
		for filterName in inputParams.filters
			if filterName in Assoc.Keys(allAttrs)
				if allAttrs.(filterName).Type == 600		//Dictionary	
					
					Record newRequest = Assoc.ToRecord(Assoc{	"currentDictionaryID":allAttrs.(filterName).DictionaryID,
																"limit":"1000",
																"page":"1"})
					Dynamic result = rh.Execute(Undefined, Undefined, newRequest)
					result = Web.FromJSON(result.JSONStr)
					
					allAttrs.(filterName).CurrentDictionaryData = result

				end
				if Assoc.IsKey(inputParams, "datenorange") && filterName in inputParams.datenorange
					allAttrs.(filterName).datenorange = true
				end
				allAttrs.(filterName).filterName = "F_" + Str.ReplaceAll(allAttrs.(filterName).DisplayName, " ", "_")
				.fFilterAttrs = {@.fFilterAttrs, allAttrs.(filterName)}
			end
		end
		OS.Delete(rh)
		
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
			string		titleStr = (.fTitle )?.fTitle : [KPOINTEGRATIONS.JocMultiReport]
			lastItem.name = titleStr
			lastItem.fullname = titleStr
			
			.fRequest = request
			.fResponse = response
		end
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		string		titleStr = (.fTitle )?.fTitle : [KPOINTEGRATIONS.JocMultiReport]
		title.SetPictogram( .ModStylesPrefix() + 'jocreports/reports32.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( titleStr )
		//title.SetTitle2( Str.Format([KPOCORRESPONDENCE.TypeForName], .fArgs.Type, .fOriginalName))
		
		//.fGUIComponents.Search.SetIsEnabled( false )
		//.fGUIComponents.Menu.SetIsEnabled( false )
				
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString( titleStr )
		pageManager.SetContentComponents( { livelink } )
		
		//.fGuiComponents.LocationDisplay.SetIsEnabled( true )

	end
end
