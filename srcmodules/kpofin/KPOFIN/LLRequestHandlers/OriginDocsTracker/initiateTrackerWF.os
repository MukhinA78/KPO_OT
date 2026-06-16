package KPOFIN::LLRequestHandlers::OriginDocsTracker

public object initiateTrackerWF inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{ "nodeID", IntegerType, "nodeID", false } \
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		Object	orignPrgCtx = .PrgSession()
		Object	adminPrgCtx = $SSCommon.Utils.getAdminPrgCtx()
		assoc	res
		dynamic	cs = $KPOFIN.Utils.getSettings( adminPrgCtx )
		dynamic	ts = $KPOFIN.Utils.getFCOrigDocTrackSettings( adminPrgCtx )
		Assoc retVal = assoc{"ok": true}
		if( !isNotError( cs ) || !isNotError( ts ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": "Incorrect settings" } ) )
		end
		integer mapID = ts.FCOrigDocTrackMapID
		
		dynamic node = DAPI.GetNodeById(	adminPrgCtx.DapiSess(),\
											DAPI.BY_DATAID,\
											r.nodeID )
		if( isError( node ) )
			
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": Error.ErrorToString( node ) } ) )
		end
		
		String direction = r.direction
		
		List documents = Web.FromJSON(r.documents)
		
		Assoc options = Assoc{}
		options.wfName = "ODT - " + node.pName
		
		
		Dynamic document
		List docTypes = {}
		for document in documents
			docTypes = {@docTypes, document.Type}
		end
		
		options.wfAttributes = assoc{"Documents":{Str.Join(docTypes, Str.EOL())}}
		
		if direction == "ToArchive"
			options.wfAttributes.Skip_registrator = {true}
		end	
		
		Object llnode
		Assoc nodeData
		llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		nodeData = llnode.NodeCategoriesGet( node )
		dynamic attrData, defineDocCategories//, fAttrData
		
		if( nodeData.OK )
			attrData = nodeData.AttrData
			//fAttrData = attrData.fData
			defineDocCategories  = nodeData.AttrData.AttrGroupList()
		else
			retVal.ok = false
			retVal.errMsg = Str.Format("(%1) %2 : Can't get attr data for node", node.pID, node.pName)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		dynamic _cat
		boolean add = true
		for _cat in defineDocCategories
			if( _cat[ 1 ] == ts.CategoryODT )
				add = false
				break
			end
		end
		if( add )
			res = attrData.AttrGroupAdd( ts.CategoryODT )
			if( !res.ok )
				retVal.ok = false
				retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
			end
		end
		.setDocuments( attrData, documents, ts )
		// set initiator and initiated date
		Integer initiatorAttrID = ts.AttrODTInitiator, initiadedAttrID = ts.AttrODTInitiated
		
		$SSCOMMON.Utils.SetAttrValue(
								attrData,
								ts.CategoryODT,
								initiatorAttrID,
								orignPrgCtx.fUserID)
								
		$SSCOMMON.Utils.SetAttrValue(
								attrData,
								ts.CategoryODT,
								initiadedAttrID,
								Date.Now())
		
		res = llnode.NodeCategoriesUpdate( node, attrData )
		if( !res.ok )
			retVal.ok = false
			retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		res = $kpowfextention.WFUtils.InitiateWFfromItem( orignPrgCtx,	mapID,	node, options )
		
		if( !res.ok )
			
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": res.errMsg } ) )
		end
		/*
		//accept classification "in progress"
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, node.pID, { ts.FClassificationTrackingProcessingID }, { 199, 196 } )
		*/
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true, "errMsg": "Test error" } ) )
	end
	
	function void setDocuments(Dynamic attrData, List documents, Assoc settings)
		List category
		Integer categoryID = settings.CategoryODT
		Integer docSetID = settings.AttrODTDocuments, docTypeID = settings.AttrODTDocType, docCheckedID = settings.AttrODTDocArchiveAccepted
		List preparedDocuments = {}
		Assoc document
		for document in documents
			preparedDocuments = {@preparedDocuments, assoc{
				docTypeID : assoc{"ID":docTypeID, "Values":{document.Type}},
				docCheckedID : assoc{"ID":docCheckedID, "Values":{false}}
			}}
		end
		
		for category in Assoc.Keys(attrData.fData)
			if category[1] == categoryID
				attrData.fData.(category).Values[1].(docSetID).Values = List.SetUnion(attrData.fData.(category).Values[1].(docSetID).Values, preparedDocuments)
			end
		end
	end
	
end
