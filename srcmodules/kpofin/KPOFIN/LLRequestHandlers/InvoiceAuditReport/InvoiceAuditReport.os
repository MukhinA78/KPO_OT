package KPOFIN::LLRequestHandlers::InvoiceAuditReport

public object InvoiceAuditReport inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fHTMLFile = "InvoiceAuditReport/index.html"
	
	public 		Dynamic fRequest
	public		Dynamic fResponse

	override	Dynamic	fPrototype = {\
					{ "reportLocation", IntegerType, "Node for navigation pane", TRUE, Undefined}\
				}
	
	Integer	fReportLocation = 0
	List 	fDictionaryAttrs = {}
	List	fDateAttrs = {}	
	List	fTextAttrs = {}	
	List	fIntPopupAttrs = {}
	List	fUserOfGroupAttrs = {}
	List	fAllAttrs = {}	
	List	fTextAttrValues = {}
	List	fIntAttrValues = {}
	List 	fLocationAttrs = {}
	List	fDateDiffAttrs = {}
	List	fSortAttrs = {}
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		
		Object	prgCtx	= .PrgSession()
		Dynamic res
		assoc		settings = $KPOFIN.Utils.getSettings( prgCtx )
		
		DAPINODE invNode = DAPI.GetNodeByID(prgCtx.fDSession.fSession, settings.invParentID)
		if IsUndefined(invNode) || IsError(invNode)
			.fError = "Cant get root invoice node: " + Str.String(invNode)
			return Undefined
		end
		//.fInvLocationID = invNode.pID
		
		object llnode = $LLIApi.LLNodeSubsystem.GetItem( invNode.pSubType )
		res = llnode.NodeFullPath( invNode )
		if !res.ok
			.fError = "Cant get root invoice node location path"
			return Undefined
		end
		
		String InvLocationPath = res.Path
		
		res = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, settings.FinanceInvoicesCategoryID )
		if !res.ok
			.fError = "Cant get finance invoice category"
			return undefined
		end
		
		list attrsResords = res.value
		
		//list attrsResords = {}
		attrsResords = { @attrsResords,
			assoc{ "Type" : -90, "ID" : invNode.pID, "Path": InvLocationPath}, \
			assoc{ "Type" : -100, "ID" : "CreateDate", "DisplayName" : "CreateDate" }, \
			assoc{ "Type" : -200, "ID" : "ModifyDate", "DisplayName" : "ModifyDate" } 
		}
		Assoc attr
		dynamic filter
		List filterattrs = {invNode.pID, "CreateDate", "ModifyDate", settings.DueDateAttributeID, settings.StatusAttributeID, settings.FIAttributeID}
		if Length( filterattrs ) > 0 
			for filter in filterattrs
				for attr in attrsResords
					if( attr.ID == filter )
						.setFields( attr )
					end
				end
			end
		else
			for attr in attrsResords
				.setFields( attr )
			end
		end
		
		//render navigation panel (optional)
		if isFeature(r, "reportLocation")
			.fReportLocation = r.reportLocation
			if IsUndefined(.fReportLocation) || .fReportLocation == 0
				return Undefined
			end
			DAPINODE node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, .fReportLocation)
			if IsUndefined(node) || IsError(node)
				return Undefined
			end
			Object webNode = $WebNode.WebNodes.GetItem( $TypeFolder )
			
			Assoc tmpRequest = Assoc.FromRecord(r)
			tmpRequest.node = node
			r = Assoc.ToRecord(tmpRequest)
			
			Assoc response = Assoc{"data":Assoc{}}
			//response.data = Assoc{}
			Assoc location = webNode._Location(	prgCtx, r, response)
			if !location.ok
				return Undefined
			end 
			//change standart folder icon and text to our report title
			Assoc lastItem = response.data.locationDisplay.locationInfo[-1]
			lastItem.actionItem = Undefined
			lastItem.imgLarge = '<img class="objectIconLarge" src="' + .ModStylesPrefix() + 'InvoiceAuditReport/reports32.png" alt="Report" title="Report">'
			lastItem.name = [KPOFIN.InvoiceAuditReport]
			lastItem.fullname = [KPOFIN.InvoiceAuditReport]
			
			.fRequest = r
			.fResponse = response
		end
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
		
		title.SetPictogram( .ModStylesPrefix() + 'InvoiceAuditReport/reports32.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1([KPOFIN.InvoiceAuditReport])
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString([KPOFIN.InvoiceAuditReport])
		pageManager.SetContentComponents( { livelink } )
	end
	
	function setFields( assoc attr )
		switch attr.Type
			case -90
				.fLocationAttrs = {@.fLocationAttrs, attr}
			end
			case 600, 620	//Dictionary
				.fDictionaryAttrs = {@.fDictionaryAttrs, attr} 
			end
			case 10058, 630, 13, -7, -100, -200	//Date
				.fDateAttrs = {@.fDateAttrs, attr}
			end
			case 10, -1, 11, 650, 651, 616, 691, 10888, 631
				.fTextAttrs = {@.fTextAttrs, attr}
			end
			case 12	//Integer popup
				.fIntPopupAttrs = {@.fIntPopupAttrs, attr}
			end
			case 614	//User of Group
				.fUserOfGroupAttrs = {@.fUserOfGroupAttrs, attr}
			end
		end
		.fAllAttrs = {@.fAllAttrs, attr}
	end
	
	function parseAttrValue( List catAttrs, Integer attrID, string attrValue )
		Assoc attr, textAttr, intAttr, tmp
		Boolean exist
		
		for attr in catAttrs
			if( attr.ID == attrID )
				switch attr.Type
					case 10, -1, 11, 650, 651, 616, 691, 10888, 631
						exist = FALSE
						for textAttr in .fTextAttrs
							if textAttr.ID == attrID
								exist = TRUE
								break
							end
						end
						
						if !exist
							tmp = Assoc{"Attr":attr, "Value":attrValue}
							.fTextAttrValues = {@.fTextAttrValues, tmp}
						end
					end
					case 12
						exist = FALSE
						for intAttr in .fIntPopupAttrs
							if intAttr.ID == attrID
								exist = TRUE
								break
							end
						end
						
						if !exist
							tmp = Assoc{"Attr":attr, "Value":attrValue}
							.fIntAttrValues = {@.fIntAttrValues, tmp}
						end
					end
				end
			end
		end
	end	
	
	function parseSortAttr( Integer attrID, string sortType )
		Assoc tmp
		Integer id
		Boolean exist
		
		exist = FALSE
		for id in .fArgs.attrs
			if id == attrID
				exist = TRUE
				break
			end
		end
				
		if (exist)
			string dir = Str.Upper(sortType) == "DESC" ? "desc" : "asc"
			tmp = Assoc{"Attr":attrID, "Value": dir}
			.fSortAttrs = {@.fSortAttrs, tmp}
		end
	end	
end
