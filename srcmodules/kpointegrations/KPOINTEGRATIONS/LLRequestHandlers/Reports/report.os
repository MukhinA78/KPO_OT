package KPOINTEGRATIONS::LLRequestHandlers::Reports

public object report inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	
	public		Dynamic	fRequest
	public		Dynamic	fResponse
	public		list	fSubTypes
	public		boolean	fServerSide
	public		dynamic	fAdditionalParam
	override	Dynamic	fHTMLFile = "reports/index.html"

	override	Dynamic	fPrototype = {\
					{ "category", IntegerType, "Category", false, Undefined }, \
					{ "categories", ListType, "List of categories", false, Undefined }, \
					{ "attrs", ListType, "Attributes", TRUE, Undefined}, \
					{ "attrs_set", ListType, "List of list of attrs", TRUE, Undefined}, \
					{ "filterattrs", ListType, "Attributes", TRUE, Undefined}, \
					{ "filterattrs_set", ListType, "Attributes", TRUE, Undefined}, \
					{ "subtypes", ListType, "Sub Type", TRUE, Undefined}, \
					{ "nodeLocation", IntegerType, "Search in container node", TRUE, Undefined},\
					{ "serverSide", BooleanType, "Build on server side", TRUE, Undefined},\
					{ "additionalParam",StringType, "Additional Param ID", TRUE, Undefined}\
				}
	List 	fDictionaryAttrs = {}
	List	fDateAttrs = {}
	List	fTextAttrs = {}
	List	fIntPopupAttrs = {}
	List	fUserOfGroupAttrs = {}
	List	fAllAttrs = {}
	List	fCategoryNames={}
	String	fCategoryName
	Integer	fNodeLocation = 0
	
	List	fTextAttrValues = {}
	List	fIntAttrValues = {}
	List	fSortAttrs = {}
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		
		Object	prgCtx	= .PrgSession()
		
		.fAdditionalParam = ( isFeature( r, 'additionalParam' ) && r.additionalParam != "" ) ? $KPOINTEGRATIONS.ReportUtils.getAdditionalParams( prgCtx, r.additionalParam ) : undefined
		.fServerSide = ( isFeature( r, 'serverSide' ) && r.serverSide == true )
		
		.fSubTypes = {}
		if( isFeature( r, "subtypes") )
			.fSubTypes = r.subtypes
		end
		dynamic c, a, categoryNode, key, keys
		list categoryNodes, attrsResords
		assoc ret
		if( isFeature( .fArgs, "category" ) && isDefined( .fArgs.category ) )
			
			categoryNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, .fArgs.category )
			if ( IsNotError( categoryNode ) && IsDefined( categoryNode ) )
				.fCategoryName = categoryNode.pNAME
				
			else
				.fError = "Cannot find category with ID = " + Str.String( .fArgs.category )
				return Undefined
			end
			ret = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, .fArgs.category )
		
			if !ret.ok
				return undefined
			end
			
			attrsResords = ret.value
			attrsResords = { @attrsResords,
				assoc{ "Type" : -100, "ID" : "CreateDate", "DisplayName" : "CreateDate" }, \// Create date
				assoc{ "Type" : -200, "ID" : "ModifyDate", "DisplayName" : "ModifyDate" } // Modify date
			}
			if( .fAdditionalParam )
				
				keys = Web.FromJSON( .fAdditionalParam.keys )
				for key in keys
					
					attrsResords = { @attrsResords, \ 
						assoc{ "Type" : key.type, "ID" : key.ID, "DisplayName" : key.DisplayName, "DataType": key.DataType } \// additional text param
					}
				end
			end
		elseif( isFeature( .fArgs, "categories" ) && isDefined( .fArgs.categories ) )
			
			for c in .fArgs.categories
				categoryNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, c )
				if ( IsNotError( categoryNode ) && IsDefined( categoryNode ) )
					.fCategoryNames = {@.fCategoryNames, categoryNode.pNAME}
					categoryNodes = { @categoryNodes, categoryNode }
				else
					.fError = "Cannot find category with ID = " + Str.String( c )
					return Undefined
				end
				ret = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, c )
				
				if !ret.ok
					return undefined
				end
				for a in ret.value
					a.categoryID = c
				end
				attrsResords = { @attrsResords, ret.value }
			end 
			attrsResords[ length( .fArgs.categories ) ] = { @attrsResords[ length( .fArgs.categories ) ],
				assoc{ "Type" : -100, "ID" : "CreateDate", "DisplayName" : "CreateDate" }, \// Create date
				assoc{ "Type" : -200, "ID" : "ModifyDate", "DisplayName" : "ModifyDate" } // Modify date
			}
			if( .fAdditionalParam )
				
				keys = Web.FromJSON( .fAdditionalParam.keys )
				for key in keys
					
					attrsResords[ length( .fArgs.categories ) ] = { @attrsResords[ length( .fArgs.categories ) ], \ 
						assoc{ "Type" : key.type, "ID" : key.ID, "DisplayName" : key.DisplayName, "DataType": key.DataType, "filter":key.filter } \// additional text param
					}
				end
			end
		end
		
		dynamic attr, filter, attrs, _attr
		integer i = 1
		if( isFeature( r, 'filterattrs' ) && isDefined( r.filterattrs ) && Length( r.filterattrs ) > 0 )
			
			for filter in r.filterattrs
				
				if( ( Type( filter ) == IntegerType && filter > 0 ) || Type( filter ) == StringType )
					for attr in attrsResords
						if( attr.ID == filter )
							.setFields( attr, .fArgs.category )
						end
					end
				else
					.fAllAttrs = { @.fAllAttrs, -1 }
				end
			end
		elseif( isFeature( r, 'filterattrs_set' ) && isDefined( r.filterattrs_set ) && Length( r.filterattrs_set ) > 0 )
			for attrs in r.filterattrs_set
				for filter in attrs
					i = 1
					if( Type( filter ) == IntegerType && filter > 0 )
						for attr in attrsResords
							for _attr in attr
								if( _attr.ID == filter && _attr.categoryID == .fArgs.categories[ i ] )
									.setFields( _attr, .fArgs.categories[ i ] )
								end
							end
						end
					elseif( Type( filter ) == StringType )
						integer ii = 1
						for attr in attrsResords
							for _attr in attr
								if( _attr.ID == filter )
									.setFields( _attr, .fArgs.categories[ i ] )
								end
							end
							ii += 1
						end
					else
						.fAllAttrs = { @.fAllAttrs, -1 }
					end
					i += 1
				end
			end
			for attr in attrsResords
				for _attr in attr
					if( _attr.Type == "additional" && _attr.filter )
						.setFields( _attr, .fArgs.categories[ i ] )
					end
				end
			end
		else
			i = 1
			for attr in attrsResords
				if( Type( attr ) == Assoc.AssocType )
					.setFields( attr, .fArgs.category )
				elseif( Type( attr ) == ListType )
					
					for _attr in attr
						.setFields( _attr, .fArgs.categories[ i ] )
					end
				end
				i += 1
			end
		end
		
		String sParam
		if( isFeature( r, 'attrvalues' ) && isDefined( r.attrvalues ) && Length( r.attrvalues ) > 0 )
			List items = Str.Elements(r.attrvalues, ',')
			for sParam in items
				List item = Str.Elements(sParam, ':')
				if (Length( item ) == 2 && isDefined( Str.StringToInteger( item[1] ) ) )
					.parseAttrValue(attrsResords, Str.StringToInteger( item[1]), item[2], .fArgs.category )
				end
			end
		end
		
		if( isFeature( r, 'sort' ) && isDefined( r.sort ) && Length( r.sort ) > 0 )
			List items = Str.Elements(r.sort, ',')
			for sParam in items
				List item = Str.Elements(sParam, ':')
				if (Length(item) == 2 && isDefined( Str.StringToInteger( item[1] ) ) )
					.parseSortAttr(Str.StringToInteger(item[1]), item[2])
				end
			end
		end
		
		//render navigation panel (optional)
		if isFeature(r, "nodeLocation")
			.fNodeLocation = r.nodeLocation
			if IsUndefined(.fNodeLocation) || .fNodeLocation == 0
				return Undefined
			end
			DAPINODE node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, .fNodeLocation)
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
		livelink.SetContentHTMLFile( .ModHTMLPrefix(), .fHTMLFile )
		
		pageManager.SetTitleString([KPOINTEGRATIONS.Report] + ": " + .fCategoryName)
		pageManager.SetContentComponents( { livelink } )
	end
	
	function setFields( assoc attr, integer category )
		attr.categoryID = category
		switch attr.Type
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
			case "additional"
				switch attr.DataType
					case "text"
						.fTextAttrs = {@.fTextAttrs, attr}
					end
					case "date"
						.fDateAttrs = {@.fDateAttrs, attr}
					end
				end
			end
		end
		.fAllAttrs = {@.fAllAttrs, attr}
	end
	
	function parseAttrValue( List catAttrs, Integer attrID, string attrValue, integer category )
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
							attr.categoryID = category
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
							attr.categoryID = category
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
