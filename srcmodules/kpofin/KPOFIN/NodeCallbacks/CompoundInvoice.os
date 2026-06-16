package KPOFIN::NodeCallbacks

public object compoundInvoice inherits KPOFIN::NodeCallbacks::NodeCallbacks
	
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
		
		dynamic		settings = $KPOFIN.Utils.getSettings( prgCtx )
		dynamic		trsettings = $KPOFIN.Utils.getTRSettings(prgCtx)
		boolean		go = .availabilityCompaundCheck( prgCtx, node, settings )
		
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
		
				
		object	llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		
		Assoc right
		for right in llnode.NodeRightsGet(node).Rights
			if(right.PermType == DAPI.PERMTYPE_USER )
				if(right.RightID > 0)
					llnode.NodeRightRemove( node, DAPI.PERMTYPE_USER )			
				end
				break
			end
		end
				
		
		list contentNodeIds = .getAllContentExceptInvoice( prgCtx, node, settings )
		integer i
		for( i = 1; i<=Length( contentNodeIds ); i += 1 )
			integer childNodeID = contentNodeIds[ i ]
			assoc res = .updateChildAttrs( prgCtx, childNodeID, node.pID, trsettings )
			if( !res.ok )
				return res
			end
		end
		
		return assoc{ "ok":true, "errMsg": "" }
	end
	
	function assoc updateChildAttrs( object prgCtx, integer childNodeId, integer compoundNodeID, dynamic trsettings = Undefined )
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
		//childNodeData.AttrData.fData = compoundNodeData.AttrData.fData
		list	keys1 = Assoc.Keys( compoundNodeData.AttrData.fDefinitions )
		list	keys2 = Assoc.Keys( childNodeData.AttrData.fDefinitions )
		dynamic f1, f2
		integer i = 1, j = 1
		for ( i = 1; i<=Length( keys1 ); i+=1) 
			f1 = keys1[ i ]
			for ( j = 1; j<=Length( keys2 ); j+=1)
				f2 = keys2[ j ]
				// ************************
				// Except Travel Request category
				if IsDefined(trsettings)
					if trsettings.categoryID == f2[1]
						continue
					end
				end
				// ************************
				if(f2[1] == f1[1] )
					if f2[2] < f1[2]
						childNodeData.AttrData.Upgrade( f1[ 1 ] )
					end
					childNodeData.AttrData.fData.( f1 ) = compoundNodeData.AttrData.fData.( f1 )
				end
			end
		end
		
		llchildnode.NodeCategoriesUpdate ( childNode, childNodeData.AttrData )
		
		Assoc right
		for right in llchildnode.NodeRightsGet(childNode).Rights
			if(right.PermType == DAPI.PERMTYPE_USER )
				if(right.RightID > 0)
					llchildnode.NodeRightRemove( childNode, DAPI.PERMTYPE_USER )			
				end
				break
			end
		end
		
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
		
		sqlStr = str.format( sqlStr, node.pID, settings.FinanceInvoicesClassificationID )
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
	
	override function Assoc CBDeletePre(
		DAPINODE		node,
		Dynamic			deleteInfo		= UNDEFINED,
		Dynamic			context			= UNDEFINED )
		
		object prgCtx = $sscommon.Utils.getAdminPrgCtx()//dapiCtx.fPrgCtx
		
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		boolean	go = .availabilityCompaundCheck(prgCtx, node, settings)
		
		if (!go)
			return Assoc{"ok":true, "ReallyDelete":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
		end
		
		String sds = str.format("select * from DTreeCore t left join LLClassify l on l.ID = t.DataID where t.ParentID = %1 and t.Deleted = 0 and l.Status=N'accepted' and l.CID = %2", node.pID, settings.FinanceInvoicesClassificationID)
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sds, false )
		if (res.ok && length(res.data) > 0)
			
			integer i = 1
			for(i = 1; i<=Length( res.data ); i += 1)
				
				String sd1 = str.format("delete from KPO_FIN_DTreeCore where DataID=%1", res.data[i].DataID)
				String sd2 = str.format("delete from KPO_FIN_LLAttrData where DataID=%1", res.data[i].DataID)
				$SSCOMMON.Utils.execSQL(prgCtx, this, sd1, false)
				$SSCOMMON.Utils.execSQL(prgCtx, this, sd2, false)
			end
		end
		
		return Assoc{"ok":true, "ReallyDelete":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
	end
	
end