package KPOINTEGRATIONS::NodeCallbacks::DeleteLogs

public object DeleteLog inherits KPOINTEGRATIONS::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = { 144, 136, 0, 1, 848, 749 }
	
	override function Assoc CBDelete( Object dapiCtx, RecArray nodeVals, Integer options, Dynamic context )
		
		// from recycle
		
		Assoc		rtnVal
		Dynamic		apiError
		String		errMsg

		Integer		status		 = DAPI.OK
		Boolean		ok			 = TRUE

		
		object		prgCtx = dapiCtx.fPrgCtx
		dynamic		node = nodeVals[1] 
		integer		nodeId = ( node && isNotError( node ) ) ? node.DataID : 0,
					nodeParentID = ( node && isNotError( node ) ) ? node.ParentID: 0,
					nodeVolumeID = ( node && isNotError( node ) ) ? Math.Abs( node.OwnerID ): 0,
					userID = prgCtx.fUSession.fUserId					
					
		string		nodeName = ( node && isNotError( node ) ) ? node.Name : "", // != original node name
					userName = prgCtx.fUSession.fUserName,
					remoteAddress = ( isFeature( prgCtx, 'fProperties' ) && prgCtx.fProperties && isFeature( prgCtx.fProperties, 'reqparms' ) && prgCtx.fProperties.reqparms ) ? prgCtx.fProperties.reqparms.REMOTE_ADDR : "", 
					remoteHost = ( isFeature( prgCtx, 'fProperties' ) && prgCtx.fProperties && isFeature( prgCtx.fProperties, 'reqparms' ) && prgCtx.fProperties.reqparms ) ? prgCtx.fProperties.reqparms.REMOTE_ADDR : "",
					sqlStr = " select Name from [DDeletedItemsNodes] where DataID = %1"
					 
		sqlStr = str.format( sqlStr, nodeId ) 
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( res.ok && Length( res.data ) > 0 )
			nodeName = res.data[1].Name // it is original node name
		end
		.updateLogData( prgCtx, nodeId, nodeName, nodeParentID, nodeVolumeID, userID, userName, remoteAddress, remoteHost, undefined, date.now() )
		if ( IsUndefined( rtnVal.OK ) ) 

			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			rtnVal.Status = status

		end

		return rtnVal

	end

	
	override function Assoc CBDeleteInfo( DAPINODE node, Dynamic deleteInfo, Dynamic context = UNDEFINED )
		
		// To Recycle
		
		Assoc		rtnVal		
		Dynamic		apiError	
		String		errMsg		

		Integer		status		 = DAPI.OK
		Boolean		ok			 = TRUE

		// 2000 Enterprise
		
		object		prgCtx = deleteInfo.DapiCtx.fPrgCtx
		integer		nodeId = ( node && isNotError( node ) ) ? node.pID : 0,
					nodeParentID = ( node && isNotError( node ) ) ? node.pPARENTID : 0,
					nodeVolumeID = ( node && isNotError( node ) ) ? Math.Abs( node.pVOLUMEID ) : 0,
					userID = prgCtx.fUSession.fUserId
					
		string		nodeName = ( node && isNotError( node ) ) ? node.pNAME : "",
					userName = prgCtx.fUSession.fUserName,
					remoteAddress = ( isFeature( prgCtx, 'fProperties' ) && prgCtx.fProperties && isFeature( prgCtx.fProperties, 'reqparms' ) && prgCtx.fProperties.reqparms ) ? prgCtx.fProperties.reqparms.REMOTE_ADDR : "", 
					remoteHost = ( isFeature( prgCtx, 'fProperties' ) && prgCtx.fProperties && isFeature( prgCtx.fProperties, 'reqparms' ) && prgCtx.fProperties.reqparms ) ? prgCtx.fProperties.reqparms.REMOTE_ADDR : "" 
					
		
		.updateLogData( prgCtx, nodeId, nodeName, nodeParentID, nodeVolumeID, userID, userName, remoteAddress, remoteHost, date.now() )
		 
		if ( IsUndefined( rtnVal.OK ) )

			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			rtnVal.Status = status

		end

		return rtnVal

	end

	function void updateLogData(	object prgCtx, 
									integer nodeId, 
									string nodeName, 
									integer nodeParentID, 
									integer nodeVolumeID, 
									integer userID, 
									string userName, 
									string remoteAddress, 
									string remoteHost, 
									date toResycleTime = undefined,
									date fromResycleTime = undefined)
		string	sqlStr = "merge [KPO_DeleteNodesLog] as target " + \
								"USING (select %1 as NodeID ) as source " + \
								"ON (target.NodeID = source.NodeID) " + \
								"WHEN MATCHED THEN UPDATE SET [fromResycleTime] = :A1 " + \
								"WHEN NOT MATCHED THEN INSERT ( [NodeID], " + \
															"	[NodeName], " + \
															"	[ParentID], " + \
															"	[VolumeID], " + \
															"	[UserID], " + \
															"	[UserName], " + \
															"	[RemoteAddress], " + \
															"	[RemoteHost], " + \
															"	[toResycleTime], " + \
															"	[fromResycleTime] )" + \
								"VALUES ( %1, N'%2', %3, %4, %5, N'%6', N'%7', N'%8', :A2, :A3 );"
		sqlStr = str.format( sqlStr,
			nodeId, 
			Str.ReplaceAll( nodeName, "'", "''" ), 
			nodeParentID, 
			nodeVolumeID, 
			userID, 
			Str.ReplaceAll( userName, "'", "''" ), 
			remoteAddress, 
			remoteHost )
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true, { fromResycleTime, toResycleTime, fromResycleTime } )
	end
end

