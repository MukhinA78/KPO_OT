package KPOFIN::LLRequestHandlers::Invoices

public object setAttrsAfterStamp inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{ "nodeID", IntegerType, "nodeID", false }, \
			{ "position", IntegerType, "position", false }, \
			{ "statusID", IntegerType, "statusID", true } \
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Assoc retVal = assoc{ "ok" : true }
		if( isdefined( r.statusID ) && r.statusID > 0 )
			Object		prgCtx = .PrgSession()
			Assoc		settings = $KPOFIN.Utils.getSettings( prgCtx )
			integer		nodeID = r.nodeID
			dapinode	node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
			dapinode 	originalNode
			if( isUndefined( node ) || isError( node ) )
				retVal.ok = false
				retVal.errMsg = str.format( "Error geting node by ID = ", nodeID )
				retVal.message = .generateMessage(retVal)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
			end
			
			boolean	go = .availabilityDocCheck( prgCtx, node, settings )
			
			if !go
				//we need to find "main" node (ESF) with FinanceInvoicesClassificationID 
				List nodesWithFinanceInvoicesClassification = .getMainDoc( prgCtx, node.pParentID, settings.FinanceInvoicesClassificationID )
				if length(nodesWithFinanceInvoicesClassification) == 0
					.removeLastVersion(node)
					retVal.ok = false
					retVal.errMsg = "Status not changed: can`t find main invoice node"
					retVal.message = .generateMessage(retVal)
					return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
				end
				originalNode = node
				node = nodesWithFinanceInvoicesClassification[1]
			end
		
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			assoc nodeData = llnode.NodeCategoriesGet( node )
			$SSCOMMON.Utils.SetAttrValue(
				nodeData.attrData,
				settings.FinanceInvoicesCategoryID,
				settings.StatusAttributeID,
				r.statusID )
			/*
			if( r.statusID == settings.StatusToTreasury )
				$SSCOMMON.Utils.SetAttrValue(
					nodeData.attrData,
					settings.FinanceInvoicesCategoryID,
					settings.TransferDateToTreasuryAttributeID,
					Date.Now() )
			end
			* 
			 */
			assoc updateRes =  llnode.NodeCategoriesUpdate( node, nodeData.attrData )
			if( !updateRes.ok )
				if IsDefined(originalNode)
					.removeLastVersion(originalNode)
				else
					.removeLastVersion(node)
				end
				retVal.ok = false
				retVal.errMsg = updateRes.errMsg
				retVal.message = .generateMessage(retVal)
				$SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
			end
		end
		retVal = assoc{ "ok" : true }
		retVal.message = .generateMessage(retVal)
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
	end
	
	
	function boolean availabilityDocCheck( object prgCtx, dapinode node, assoc settings )
		
		Boolean		go = false
		
		if IsError( settings ) || IsUnDefined( settings )
			
			return false
		end
			
		if !IsFeature( settings, 'FinanceInvoicesClassificationID' ) || IsUnDefined( settings.FinanceInvoicesClassificationID )
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			if ( cl.pID == settings.FinanceInvoicesClassificationID )
				go = true
				break
			end
		end
		
		if( !go )
			return false
		end
		
		return true
	end
	function list getMainDoc( object prgCtx, integer nodeID, integer classificationID )
		
		string sqlStr = "select a.[DataID] from [DTreeAncestors] a " + \
						"left join [DTree] t on t.[DataID] = a.[DataID] " + \
						" inner join [LLClassify] l on l.ID = t.[DataID] and l.Status = 'accepted' " + \
						"where a.[AncestorID] = %1 and a.[DataID] != %1 and t.[Deleted] = 0 and l.CID = %2"
		sqlStr = str.format( sqlStr, nodeID, classificationID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok || length( res.data ) == 0 )
			return {}
		end
		integer i, subnodeID
		list ret
		dapinode resNode
		for( i = 1; i <= length( res.data ); i += 1)
			
			subnodeID = res.data[ i ].DataID
			resNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, subnodeID )
			if( isError( resNode ) )
				continue
			end
			ret = {@ret, resNode }
		end
		return ret
	end
	
	function assoc removeLastVersion(DAPINODE node)
		DAPIVERSION ver = DAPI.GetVersion(node, node.pVersionNum)
		if IsError(ver)
			assoc{"ok" : false, "errMsg" : Str.String(ver) }
		end
		DAPI.DeleteVersion(ver)
		return assoc{"ok":true, "errMsg":undefined}
	end
end
