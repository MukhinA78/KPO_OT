package KPOINTEGRATIONS::LLRequestHandlers

public object RiskPoyntReport inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	
	public 		Dynamic fRequest
	public		Dynamic fResponse

	override	Dynamic	fHTMLFile = "reports/index.html"

	override	Dynamic	fPrototype = {\
					{ "category", IntegerType, "Category", TRUE, Undefined }, \
					{ "attrs", ListType, "Attributes", TRUE, Undefined}, \
					{ "filterattrs", ListType, "Attributes", TRUE, Undefined}, \
					{ "nodeLocation", IntegerType, "Search in container node", TRUE, Undefined}\
				}
				List 	fDictionaryAttrs = {}
				List	fDateAttrs = {}	
				List	fTextAttrs = {}	
				List	fIntPopupAttrs = {}
				List	fAllAttrs = {}	
				String 	fCategoryName
				Integer	fNodeLocation = 0
				
				List	fTextAttrValues = {}
				List	fIntAttrValues = {}
				List	fSortAttrs = {}
				
				
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )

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
			Assoc attr
			dynamic filter 
			if( isFeature( r, 'filterattrs' ) && isDefined( r.filterattrs ) && Length( r.filterattrs ) > 0 )
				for filter in r.filterattrs
					if( filter > 0 )
						for attr in ret.value
							if( attr.ID == filter )
								.setFields( attr )
							end
						end
					else
						.fAllAttrs = {@.fAllAttrs, -1}
					end
				end
			else
				for attr in ret.value
					.setFields( attr )
				end
			end

			String sParam
			if( isFeature( r, 'attrvalues' ) && isDefined( r.attrvalues ) && Length( r.attrvalues ) > 0 )
				List items = Str.Elements(r.attrvalues, ',')
				for sParam in items
					List item = Str.Elements(sParam, ':')
					if (Length(item) == 2 && isDefined(Str.StringToInteger(item[1])))
						.parseAttrValue(ret.value, Str.StringToInteger(item[1]), item[2])
					end
				end				
			end
			
			if( isFeature( r, 'sort' ) && isDefined( r.sort ) && Length( r.sort ) > 0 )
				List items = Str.Elements(r.sort, ',')
				for sParam in items
					List item = Str.Elements(sParam, ':')
					if (Length(item) == 2 && isDefined(Str.StringToInteger(item[1])))
						.parseSortAttr(Str.StringToInteger(item[1]), item[2])
					end
				end				
			end
		end
				
					
		//render navigation panel (optional)
		if isFeature(r, "nodeLocation")
			.fNodeLocation = r.nodeLocation
			if IsUndefined(.fNodeLocation) || .fNodeLocation == 0
				return Undefined
			end
			
			string	sqlStr = str.format("select top 1 DataID from DTree where ParentID=%1 and Deleted = 0 and SubType = 0", .fNodeLocation )	
			Assoc	resfind = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
			if( !resfind.ok || length( resfind.data ) != 1 )
				return Undefined
			end
			
			Integer subFolderID = resfind.data[1].DataID			
			
			
			DAPINODE node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, subFolderID)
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
			lastItem.imgLarge = '<img class="objectIconLarge" src="' + .ModStylesPrefix() + 'jocreports/reports32.png" alt="Report" title="Report">'
			lastItem.name = [KPOINTEGRATIONS.Report] + ": " + .fCategoryName
			lastItem.fullname = [KPOINTEGRATIONS.Report] + ": " + .fCategoryName
			
			.fRequest = r
			.fResponse = response
		end
		
		return Undefined

	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		title = .fGUIComponents.title
		Object		livelink = .fGuiComponents.livelink
	
	
		title.SetPictogram( .ModStylesPrefix() + 'reports/reports32.png' )
		title.SetPictogramAlt( [WebDsp_HTMLLabel.AddCreateAltImage] )
		title.SetTitle1( [KPOINTEGRATIONS.Report] + ": " + .fCategoryName)
		//title.SetTitle2( Str.Format([KPOCORRESPONDENCE.TypeForName], .fArgs.Type, .fOriginalName))
		
		//.fGUIComponents.Search.SetIsEnabled( false )
		//.fGUIComponents.Menu.SetIsEnabled( false )
				
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString([KPOINTEGRATIONS.Report] + ": " + .fCategoryName)
		pageManager.SetContentComponents( { livelink } )
		
		//.fGuiComponents.LocationDisplay.SetIsEnabled( true )

	end
	function setFields( assoc attr )
		switch attr.Type
			case 600, 620	//Dictionary
				.fDictionaryAttrs = {@.fDictionaryAttrs, attr} 
			end
			case 10058, 630, 13, -7	//Date
				.fDateAttrs = {@.fDateAttrs, attr}
			end
			case 10, -1, 11, 650, 651, 616, 691, 10888
				.fTextAttrs = {@.fTextAttrs, attr}
			end
			case 12	//Integer popup
				.fIntPopupAttrs = {@.fIntPopupAttrs, attr}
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
					case 10, -1, 11, 650, 651, 616, 691, 10888						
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
