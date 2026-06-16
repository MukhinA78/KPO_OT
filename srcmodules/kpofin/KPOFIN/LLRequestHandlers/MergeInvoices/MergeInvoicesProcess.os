package KPOFIN::LLRequestHandlers::MergeInvoices

public object MergeInvoicesProcess inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	
	override	Boolean	fEnabled = true
	override 	List fPrototype =\
				{\
					{ "Source_compaund_id", IntegerType, "Source", TRUE, Undefined },\
					{ "Target_compaund_id", IntegerType, "Target", TRUE, Undefined }\
				}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx	= .PrgSession()
		dapinode sourceNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.Source_compaund_id )
		if( !isDefined( sourceNode ) || isError( sourceNode ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg" : str.format( "Can't get source node by ID = %1", r.Source_compaund_id ) } ) )
		end
		dapinode targetNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.Target_compaund_id )
		if( !isDefined( targetNode ) || isError( targetNode ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg" : str.format( "Can't get target node by ID = %1", r.Target_compaund_id ) } ) )
		end
		Assoc	settings = $KPOFIN.Utils.getSettings( prgCtx )
		// get source and target invoices
		string sqlStr = "select dt.DataID from DTree dt " + \
						"inner join LLClassify lc on lc.ID = dt.DataID " + \
						"where dt.ParentID=%1 and lc.CID = %2 and lc.Status = 'accepted'"
		string sqlStm = str.format( sqlStr, r.Source_compaund_id, settings.FinanceInvoicesClassificationID )
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm)
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		if( length( res.data ) <= 0 )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg" : "Source compaund haven't invoice node." } ) )
		end
		dapinode sourceInvNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data[1].DataID )
		if( !isDefined( sourceInvNode ) || isError( sourceInvNode ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg" : str.format( "Can't get source invoice node by ID = %1", res.data[1].DataID ) } ) )
		end
		
		sqlStm = str.format( sqlStr, r.Target_compaund_id, settings.FinanceInvoicesClassificationID )
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm)
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		if( length( res.data ) <= 0 )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg" : "Target compaund haven't invoice node." } ) )
		end
		dapinode targetInvNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, res.data[1].DataID )
		if( !isDefined( targetInvNode ) || isError( targetInvNode ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg" : str.format( "Can't get target invoice node by ID = %1", res.data[1].DataID ) } ) )
		end
		
		//res = .addVersion( prgCtx, sourceInvNode, targetInvNode )
		res = .copyNode( prgCtx, sourceInvNode, targetNode )
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		Dapinode newCopiedSourceInvNode = res.node
		res = $Classification.ClassificationUtils.RemoveClassifications( prgCtx, targetInvNode.pID, TRUE )
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		//set attr value isInvoise = false
		object llnode = $LLIApi.LLNodeSubsystem.GetItem( targetInvNode.pSubType )
		assoc targetNodeData = llnode.NodeCategoriesGet( targetInvNode )
		
		if( !targetNodeData.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": "Can't get categories for node." } ) )
		end
		//dynamic attrData = targetNodeData.AttrData
		$SSCOMMON.Utils.SetAttrValue(
			targetNodeData.AttrData,
			settings.FinanceInvoicesCategoryID,
			settings.IsInvoiceAttributeID,
			0 )
		
		res = llNode.NodeCategoriesUpdate( targetInvNode, targetNodeData.AttrData )
		
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		
		//remove source node
		DAPI.DeleteNode( sourceNode )
		DAPI.TouchNode( targetInvNode )
		
		//rename target node
		.renameNode(prgCtx, targetInvNode, "Initial_" + targetInvNode.pName)
		
		// change docs ordering in compound, new ESF first
		res = $KPOFIN.Utils.reorganizeNode(prgCtx, targetNode, newCopiedSourceInvNode)
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		
		//copy some old attribute values from the initial ESF to the new copied one
		assoc newCopiedNodeData = llnode.NodeCategoriesGet( newCopiedSourceInvNode )
		
		if( !newCopiedNodeData.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg": "Can't get categories for node." } ) )
		end
		
		Assoc targetAttrValues = $SSCOMMON.Utils.GetAttrValues(targetNodeData.AttrData, settings.FinanceInvoicesCategoryID)
		//PostingYearAttributeID
		$SSCOMMON.Utils.SetAttrValue(
			newCopiedNodeData.AttrData,
			settings.FinanceInvoicesCategoryID,
			settings.PostingYearAttributeID,
			targetAttrValues.(settings.PostingYearAttributeID)[1])
		//FIAttributeID
		$SSCOMMON.Utils.SetAttrValue(
			newCopiedNodeData.AttrData,
			settings.FinanceInvoicesCategoryID,
			settings.FIAttributeID,
			targetAttrValues.(settings.FIAttributeID)[1])
		//DepartmentCodeAttributeID
		$SSCOMMON.Utils.SetAttrValue(
			newCopiedNodeData.AttrData,
			settings.FinanceInvoicesCategoryID,
			settings.DepartmentCodeAttributeID,
			targetAttrValues.(settings.DepartmentCodeAttributeID)[1])
		//StatusAttributeID
		$SSCOMMON.Utils.SetAttrValue(
			newCopiedNodeData.AttrData,
			settings.FinanceInvoicesCategoryID,
			settings.StatusAttributeID,
			targetAttrValues.(settings.StatusAttributeID)[1])
		//CommentAttributeID
		$SSCOMMON.Utils.SetAttrValue(
			newCopiedNodeData.AttrData,
			settings.FinanceInvoicesCategoryID,
			settings.CommentAttributeID,
			targetAttrValues.(settings.CommentAttributeID)[1])
			
		res = llNode.NodeCategoriesUpdate( newCopiedSourceInvNode, newCopiedNodeData.AttrData )
		
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res))
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : true } ) )
	end
	
	function Assoc addVersion( Object prgCtx, DAPINODE srcNode, DAPINODE dstNode )
		
		Dynamic res
		Assoc ret = Assoc{ "ok":true, "errMsg":undefined }
		
		DAPIVERSION lastversion = DAPI.GetVersion( srcNode, srcNode.pVersionNum )
		DAPIVERSION newVersion
		
		if IsError( lastversion ) || IsUndefined( lastversion )
			return Assoc{ "ok":false, "errMsg" : "Can't get version node." }
		end
		
		newVersion = DAPI.AllocVersion( prgCtx.DapiSess() )
		if IsError( newVersion ) or IsUndefined( newVersion )
			return Assoc{ "ok":false, "errMsg":"Can't allocate version node." }
		end
		
		res = DAPI.CopyVersion( lastversion, dstNode, newVersion, DAPI.VCOPY_ADDVER, lastversion.pProviderName )
		
		if ( res != DAPI.OK )
			return Assoc{ "ok":false, "errMsg":"Can't add new version." }
		end
		return ret
	end
	
	function Assoc copyNode( Object prgCtx, DAPINODE srcNode, DAPINODE dstNode )
		
		Assoc ret = Assoc{ "ok":true, "errMsg":undefined }
		/*
		DAPIVERSION lastversion = DAPI.GetVersion( srcNode, srcNode.pVersionNum )
		DAPIVERSION newVersion
		
		if IsError( lastversion ) || IsUndefined( lastversion )
			return Assoc{ "ok":false, "errMsg" : "Can't get version node." }
		end
		
		newVersion = DAPI.AllocVersion( prgCtx.DapiSess() )
		if IsError( newVersion ) or IsUndefined( newVersion )
			return Assoc{ "ok":false, "errMsg":"Can't allocate version node." }
		end
		*/
		/*
		res = DAPI.CopyNode( srcNode, dstNode, DAPI.COPY_A_NODE | DAPI.COPY_DST_PERMS | DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV )
		if ( IsError(res) )
			return Assoc{ "ok":false, "errMsg":Str.String(res) }
		end
		ret.node = res
		*/
		object _llnode = $LLIAPI.LLNodeSubsystem.GetItem( srcNode.pSubType )
		assoc cRes = _llnode.NodeCopy( srcNode, dstNode, DAPI.COPY_A_NODE | DAPI.COPY_DST_PERMS | DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV )
		if( !cRes.ok )
			
			return assoc{"ok" : false, "errMsg" : cRes.errMsg }
		end
		ret.node = cRes.newNode
		
		return ret
	end
	
	function void renameNode(Object PrgCtx, DAPINODE node, String newName)
			
		object llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
		assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
		assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
		if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
			
			Assoc newNames
			dynamic l
			for l in Assoc.Keys( multilingualName.names )
				newNames.( l ) = newName
			end
			llnode.NodeRename( node, newNames )
		else
		
			llnode.NodeRename( node, newName )
		end
	end
	
end
