package KPOFIN::LLRequestHandlers::Invoices

public object unionMemoWithInvoice inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "srcNodeID", IntegerType, "srcNodeID", false }, \
				{ "destinationID", IntegerType, "destinationID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
			
		string		sqlStr
		assoc		res
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()//.PrgSession()
		Assoc retVal
		
		if r.srcNodeID == r.destinationID
			retVal = assoc{ "ok" : false, "errMsg" : "Error. Source node and destination node are the same!" }
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		dapinode dstNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, r.destinationID )
		if( isError( dstNode) )
			retVal = assoc{ "ok" : false, "errMsg" : "Error. Incorrect distanation node." }
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		dapinode srcNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, r.srcNodeID )
		if( isError( srcNode) )
			retVal = assoc{ "ok" : false, "errMsg" : "Error. Incorrect source node." }
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		// check isInvoice
		assoc cSettings = $KPOFIN.Utils.getSettings( prgCtx )
		sqlStr = "select DataID, cl.* from DTree dt " +
						"inner join LLClassify cl on cl.ID = dt.DataID and cl.CID = %2 and cl.Status = N'accepted' " +
						"where dt.DataID = %1"
		sqlStr = str.format( sqlStr, dstNode.pID, cSettings.FinanceCompoundInvoicesClassificationID )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if!( res.ok && length( res.data ) > 0 )
			retVal = assoc{ "ok" : false, "errMsg" : "Distanation node is not compaund invoice." }
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		assoc FCApproveSettings = $KPOFIN.Utils.getFCApprovalSettings( prgCtx )
		sqlStr = "select DataID from DTree dt " +
						"where dt.ParentID = %1 and dt.Deleted = 0 and dt.SubType=144"
		sqlStr = str.format( sqlStr, r.srcNodeID )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if!( res.ok && length( res.data ) > 0 )
			retVal = assoc{ "ok" : false, "errMsg" : "Source compaund isn't containing documents." }
			retVal.message = .generateMessage(retVal)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		dynamic d
		object llNode = $LLIApi.LLNodeSubsystem.GetItem( 144 )
		for d in res.data
			integer copiedNodeID = d.DataID
			dapinode copiedNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, copiedNodeID )
			if( isError( copiedNode ) )
				continue
			end
			
			assoc nodeData = llnode.NodeCategoriesGet( copiedNode )
			boolean go = false,changed = false, stop = false
			dynamic _key
			for _key in assoc.keys( nodeData.attrData.fData )
				if( _key[1] == FCApproveSettings.FinanceMemoCategoryID )
					Assoc.Delete( nodeData.attrData.fData, _key )
					Assoc.Delete( nodeData.attrData.fDefinitions, _key )
					changed = true
				end
			end
			//remove memo classification
			$CLASSIFICATION.ClassificationUtils.RemoveClassifications( prgCtx,	
				copiedNode.pID, FALSE, 
				{	FCApproveSettings.FinanceFCMemorandumClassificationID,
					cSettings.FinanceInvoicesClassificationID }, {199, 196})
			if( changed )
				res = llNode.NodeCategoriesUpdate( copiedNode, nodeData.attrData )
			end
			//check copied name
			string copiedName = copiedNode.pName
			while stop == false
				sqlStr = "select DataID from DTree dt " +
							"where dt.ParentID = :A1 and dt.Deleted = 0 and dt.SubType=144 and Name = :A2"
				//sqlStr = str.format( sqlStr, dstNode.pID, copiedName )
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false, {dstNode.pID, copiedName} )
				if( !res.ok )
					go = false
					break
				end
				if( length( res.data ) > 0 )
					copiedName += "_" + str.string( copiedNode.pID )
				else
					stop = true
				end
				go = true
			end
			if( go )
				res = llNode.NodeMove( copiedNode, dstNode, copiedName )
			end
		end
		DAPI.DeleteNode( srcNode )
		retVal = assoc{ "ok" : true, "errMsg" : "" }
		retVal.message = .generateMessage(retVal)
		retVal.newDest = str.format("/otcs/cs.exe?func=ll&objId=%1&objAction=browse", r.destinationID)
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
	end
	
	override function String generateMessage(Assoc retVal)
		String value
		if IsDefined(retVal.errMsg) && length(retVal.errMsg) > 0
			value = retVal.errMsg
		else
			if retVal.ok
				value = "Success!"
			else
				value = "Error!"
			end
		end
		Assoc	options = Assoc{"type" : "Messages",
								"style" : retVal.ok ? "success" : "error",
								"values" : { value } }
		return .HTMLControl( options )
	end
	
end
