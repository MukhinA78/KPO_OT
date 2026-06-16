package KPOFIN::NodeCallbacks

public object AstCompoundInvoice inherits KPOFIN::NodeCallbacks::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = { 136 }
	/*
	Update attributes for all children nodes except invoice node from compound node 
	*/
	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		if dapiCtx.fSession.Login.UserID == 34901641//Test1
			return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		end
		
		Object prgCtx = dapiCtx.fPrgCtx
		
		Assoc		settings = $KPOFIN.Utils.getAstanaSettings( prgCtx )
		if( isUndefined( settings) || !settings.ok )
			return assoc{ "ok":true, "errMsg": "" }
		end
		boolean		go = .availabilityAstCompaundCheck( prgCtx, node, settings )
		
		if( !go )
			return assoc{ "ok":true, "errMsg": "" }
		end
		
		if	(	isFeature( updateInfo, 'upgradedCategories' ) && \
				length( updateInfo.upgradedCategories ) > 0 && \
				updateInfo.upgradedCategories[1].OldVersionNum > 0 && \
				updateInfo.upgradedCategories[1].NewVersionNum > 0 && \
				updateInfo.upgradedCategories[1].OldVersionNum != updateInfo.upgradedCategories[1].NewVersionNum \
			)
			return assoc{ "ok":true, "errMsg": "" }
		end
		list contentNodeIds = .getAllContentExceptInvoice( prgCtx, node, settings )
		integer i
		for( i = 1; i<=Length( contentNodeIds ); i += 1 )
			integer childNodeID = contentNodeIds[ i ]
			.updateChildAttrs( prgCtx, childNodeID, node.pID )
		end
		
		return assoc{ "ok":true, "errMsg": "" }
	end
	
	function assoc updateChildAttrs( object prgCtx, integer childNodeId, integer compoundNodeID )
		// Update parent (Compound) attributes
		dapinode compoundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, compoundNodeID )
		if( isUndefined( compoundNode ) || isError( compoundNode ) )
			return assoc{ "ok":true, "errMsg": "" }
		end
		object llcompoundNode = $LLIApi.LLNodeSubsystem.GetItem( compoundNode.pSubType )
		dynamic compoundNodeData = llcompoundNode.NodeCategoriesGet( compoundNode )
		if( !compoundNodeData.ok )
			return assoc{ "ok":true, "errMsg": "" }
		end
		dapinode childNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, childNodeId )
		if( isUndefined( childNode ) || isError( childNode ) )
			return assoc{ "ok":true, "errMsg": "" }
		end
		object llchildnode = $LLIApi.LLNodeSubsystem.GetItem( childNode.pSubType )
		assoc childNodeData = llchildnode.NodeCategoriesGet( childNode )
		if( !childNodeData.ok )
			return assoc{ "ok":true, "errMsg": "" }
		end
		childNodeData.AttrData.fData = compoundNodeData.AttrData.fData
		llchildnode.NodeCategoriesUpdate ( childNode, childNodeData.AttrData )
		return assoc{ "ok":true, "errMsg": "" }
	end
	
	function list getAllContentExceptInvoice( prgCtx, node, settings )
		string sqlStr = "with t(DataID, Name, CID) as " + \
						"( " + \
						"select t.[DataID], t.[Name], l.CID from [DTree] t " + \
						"left join LLClassify l on l.ID = t.DataID " + \
						"where t.ParentID = %1 and t.Deleted = 0 and l.Status=N'accepted' and l.CID = %2 " + \
						")" + \
						"select distinct t2.DataID from DTree t2 " + \ 
						"left join t on t.DataID = t2.DataID " + \ 
						"where t2.ParentID = %1 and t2.DataID not in ( select DataID from t )"
		
		sqlStr = str.format( sqlStr, node.pID, settings.FinanceAstanaInvoicesClassificationID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( res.ok && length( res.data ) > 0 )
			
			integer i =1
			list ret
			for( i = 1; i<=Length( res.data ); i += 1 )
				ret = { @ret, res.data[i].DataID }
			end
			return ret
		end
		return {}
	end
end
