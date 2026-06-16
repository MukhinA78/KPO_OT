package WAREHOUSEDOCS::LLRequestHandlers::AddMrrFromWarehouse

public object AddMrrFromWarehouseProcess inherits WAREHOUSEDOCS::LLRequestHandlers::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "parentID", IntegerType, "parentID", true }, \
				{ "nodeID", IntegerType, "nodeID", true } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession() //$SSCOMMON.Utils.getAdminPrgCtx()//
		assoc		settings = $KPOFIN.Utils.getSettings( prgCtx )
		// Check what the parent is "Finance Invoice compaund"
		dapiNode	parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, .fArgs.parentID )
		if( isError( parentNode ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{"ok":false, "errMsg": [WAREHOUSEDOCS_ERRMSG.CouldNotGetTargetNode] }))
		end
		
		boolean		go = .availabilityCompaundCheck( prgCtx, parentNode, settings )
		if( !go )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg":[WAREHOUSEDOCS_ERRMSG.IsNotInvoice] } ) )
		end
		
		dapiNode	theNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, .fArgs.nodeID )
		if( isError( theNode ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{"ok":false, "errMsg":[WAREHOUSEDOCS_ERRMSG.CouldNotGetCurrentNode] }))
		end
		
		Dynamic res
		object compoundLLnode = $LLIApi.LLNodeSubsystem.GetItem( parentNode.pSubType )
		
		res = compoundLLnode.CheckNewItem( parentNode, theNode.pName)
		
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		res = DAPI.CopyNode( theNode, parentNode, DAPI.COPY_A_NODE | DAPI.COPY_CURRENTV | DAPI.COPY_DST_PERMS | DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV)
		
		if ( IsError(res) )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( Assoc{ "ok":false, "errMsg":Str.String(res) }))
		end
		
		dapinode newCopiedNode = res
		
		//	Delete old attribute sets.
		object llnode = $LLIApi.LLNodeSubsystem.GetItem( newCopiedNode.pSubType )
		assoc newCopiedNodeData = llnode.NodeCategoriesGet( newCopiedNode )
		
		if( !newCopiedNodeData.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": [WAREHOUSEDOCS_ERRMSG.CouldNotGetCategories] } ) )
		end
		
		Dynamic attrData = newCopiedNodeData.attrData
		List attrSet
		for attrSet in Assoc.Keys(attrData.fDefinitions)
			res = attrData.AttrGroupDelete( attrSet[ 1 ], attrSet[ 2 ] )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
			end
		end
		
		// add category Finance Invoice
		res = attrData.AttrGroupAdd( settings.FinanceInvoicesCategoryID )
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		
		// copy attrs values from compound
		assoc compoundNodeData = compoundLLnode.NodeCategoriesGet( parentNode )
		
		if( !compoundNodeData.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": [WAREHOUSEDOCS_ERRMSG.CouldNotGetCategories] } ) )
		end
		
		Dynamic compoundAttrData = compoundNodeData.attrData
		/*
		for attrID in Assoc.Keys(currentAttrValues)
			if attrID == settings.docTypeAttr
				// we copying all attr except document type
				continue
			end
			$SSCOMMON.Utils.SetAttrValue(itemAttrData, settings.titleCategory, attrID, currentAttrValues.(attrID)[1])
		end
		*/
		attrData.fData = compoundAttrData.fData
		
		// Set MRR to doc type
		// -- Not need now --
		/* 
		$SSCOMMON.Utils.SetAttrValue(
				attrData,
				settings.FinanceInvoicesCategoryID,
				settings.TypeAttributeID,
				4 ) //TODO: set this value from settings
		*/
		res = llnode.NodeCategoriesUpdate( newCopiedNode, attrData )
		
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		
		// clear old classifications
		res = $Classification.ClassificationUtils.RemoveClassifications( prgCtx, newCopiedNode.pID, TRUE )
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		
		// add classification
		list classIDs = { settings.FinanceCompoundInvoicesClassificationID }
		res = $CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx, newCopiedNode.pID, classIDs, { 199, 196 } )
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		
		// change docs ordering in compound, new MRR last
		res = $KPOFIN.Utils.reorganizeNode(prgCtx, parentNode, newCopiedNode, false)
		if( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		
		CAPI.EndTransaction( con, CAPI.COMMIT )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true } ) )
	end
	
	function boolean availabilityCompaundCheck( object prgCtx, dapinode node, assoc settings )
		Dynamic		cl
		Boolean		go = false
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
		
		if !IsFeature( settings, 'FinancecompoundInvoicesClassificationID' ) || IsUnDefined( settings.FinancecompoundInvoicesClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		for cl in nodeClssifications.data
			if ( cl.pID == settings.FinanceCompoundInvoicesClassificationID )
				go = true
				break
			end
		end
		
		if( !go )
			return false
		end
		
		return true
	end
end
