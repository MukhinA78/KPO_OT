package PAWDPERMTEMPLATES::NodeCallbacks::DFPermission

public object DFPermissionCreate inherits PAWDPERMTEMPLATES::NodeCallbacks::NodeCallbacks
	
	override Boolean fEnabled = true;
	override List fSubTypes = {144};
	
	override function Assoc CBCreate(Object dapiCtx, DAPINODE node, Assoc createInfo, Dynamic context )
		
		.SetDfPermissions(node.pID)
		
		Assoc rtnVal
		rtnVal.ok = true
		
		return rtnVal
	end
	
	override function Assoc CBCategoriesUpdatePost(Object dapiCtx, DAPINODE node, Assoc updateInfo, Dynamic context )
		
		.SetDfPermissions(node.pID, updateInfo)
		
		Assoc rtnVal
		rtnVal.OK = true
		
		return rtnVal
	end
	
	function void SetDfPermissions(Integer nodeId, Assoc updateInfo=undefined)
		
		Dynamic prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, nodeId )
		if( isError( node ) || isUndefined( node ) )
			return
		end
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDPERMTEMPLATES', 'DFSettingsData');

		Boolean go = false, isNeedDfGroups = false
		Dynamic loggingOn
		Dynamic item, webNode, llNode, attrData
		List defineDocCategories, distributionGroups
		String sqlStr
		Assoc res
		
		if( settings && isNotError( settings ) )
			loggingOn = settings.logging
			webNode = $WebNode.WebNodes.GetItem( node.pSubType );
			if( IsNotError( webNode ) )
				llNode = webNode.LLNode();
				if( IsNotError( llnode ) )
					go = true;
				end
			end
		end
		
		if( go )
			go = false
			if(IsDefined(updateInfo) && IsNotError(updateInfo))
				attrData = updateInfo.AttrData
		 		defineDocCategories  = updateInfo.AttrData.AttrGroupList()
				go = true
			else
				Dynamic nodeData = llnode.NodeCategoriesGet( node )
				if(nodeData && IsNotError(nodeData))
					attrData = nodeData.AttrData
		 			defineDocCategories  = nodeData.AttrData.AttrGroupList()
					go = true
				end
			end
		end
		
		Dynamic contractValue
		if( go )
			go = false
			for item in defineDocCategories
			
				if( item[1] == settings.contractNumberCategoryId )
					if( isFeature( attrData.fData.( item ).Values[1], settings.contractNumberAttributeId ) )
						List contractValues = attrData.fData.( item ).Values[1].( settings.contractNumberAttributeId ).Values
						if( contractValues && contractValues[ 1 ] )
							go = true
							contractValue = contractValues[ 1 ]
							isNeedDfGroups = true
						end
					end
					break
				end
				
				if( item[1] == settings.pONumberCategoryId )
					if( isFeature( attrData.fData.( item ).Values[1], settings.pONumberAttributeId ) )
						List contractValues = attrData.fData.( item ).Values[1].( settings.pONumberAttributeId ).Values
						if( contractValues && contractValues[ 1 ] )
							go = true
							contractValue = contractValues[ 1 ]
						end
					end
					break
				end
				
			end
		end
		
		if( go )
			$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". Set permissions start. Document: " + node.pName + ", NumberId: " + Str.String(contractValue), loggingOn )
			.ClearPrevRigts( prgCtx, node, loggingOn )
		end
		
		if( go )
			
			sqlStr = 	"select dt.DataID from DTree as dt" +
							" inner join LLAttrData as ll on dt.DataID = ll.ID and dt.VersionNum = ll.VerNum" +
							" where dt.SubType = 144" +
							" and ll.DefID = " + Str.String(settings.contractCategoryId) +
							" and ll.AttrID = " + Str.String(settings.contractAttributeId) +
							" and ll.ValInt = " + Str.String(contractValue)
			
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if(res.ok && Length( res.data ) > 0)
				for item in res.data
					$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". Contract found, ID: " + Str.String(item.DataID), loggingOn )
					
					sqlStr = 	"select ll.ValInt from DTree as dt" +
							" inner join LLAttrData as ll on dt.DataID = ll.ID and dt.VersionNum = ll.VerNum" +
							" where dt.DataID = " + Str.String(item.DataID) +
							" and ll.DefID = " + Str.String(settings.distributionGroupsCategoryId) +
							" and ll.AttrID = " + Str.String(settings.distributionGroupsAttributeId)
							
					Assoc dfRes = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
					if(dfRes.ok && Length(dfRes) > 0)
						
						Dynamic dgV
						List dgContract = {}
						for dgV in dfRes.data
							if( dgV.ValInt )
								distributionGroups = List.setAdd( distributionGroups, dgV.ValInt )
								dgContract = List.setAdd( dgContract, dgV.ValInt)
							end
						end
			
						$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". Document:  " + Str.String(item.DataID) + ". Distribution Groups: " + Str.String(dgContract), loggingOn )
					else
						$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". Document:  " + Str.String(item.DataID) + ". No Distribution Groups found", loggingOn )
					end
				end
			else
				$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". No Contract Distribution found", loggingOn )
			end
		
		end
		
		if( distributionGroups && Length(distributionGroups) > 0 )
			
			res = $PAWDPERMTEMPLATES.Utils.setNodeRights( prgCtx, node, distributionGroups, $PSee + $PSeeContents  )
			
			if( !res.ok )
				$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". UpdateRights error: " + res.errMsg, loggingOn )
			else
				RecArray auditData = RecArray.Create({'DataID', 'UGID', 'mask'})
			
				Dynamic dg
				for dg in distributionGroups
					RecArray.AddRecord( auditData, { node.pID, dg, $PSee + $PSeeContents } )
				end
			
				sqlStr = "insert into [PAWDDFRightsPrevAudit] ( [DataID], [UGID], [mask] ) values( :A1, :A2, :A3 )"
				$SSCOMMON.Utils.execSQLN( prgCtx, this, sqlStr, auditData, true );
			end
			
			go = res.ok
		end
		
		if( go && isNeedDfGroups )
			
			Assoc allGroups = $PAWDATTRIBUTES.Utils.getUserGroups( prgCtx, node.pCreatedBy )
			List dfGroups = {}
			
			for item in Assoc.Keys( allGroups )
				String	gName = allGroups.( item ).name
				String  rName = Str.ReplaceAll( gName, settings.groupPrefix, "" )
				if( Length( gName ) > Length( rName ) )
					dfGroups = List.setAdd( dfGroups, item )
				end
			end
			
			if( Length( dfGroups ) > 0 )
				$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". DF groups: " + Str.String(dfGroups), loggingOn )
				
				res = $PAWDPERMTEMPLATES.Utils.setNodeRights( prgCtx, node, dfGroups, $PSee + $PSeeContents )
				if( !res.ok )
					$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". UpdateRights error: " + res.errMsg, loggingOn )
				end
			else
				$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". DF groups not found", loggingOn )
			end
		end
		
		if(IsDefined(contractValue))
			$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". Set permissions end", loggingOn )
		end
	end
	
	function void ClearPrevRigts( Object prgCtx, DAPINODE node, Boolean loggingOn )
		String sqlStr = "select * from [PAWDDFRightsPrevAudit] where DataID=" + Str.String( node.pID )
		Assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		Dynamic	item, resUpdate
		List removedUsers
		
		if ( res.ok && Length( res.data ) > 0 )
			List rights = {}
			for item in res.data
				Assoc right = Assoc.CreateAssoc()
				right.Type = $LLIApi.UpdateRightRemove
				right.PermType = DAPI.PERMTYPE_ACL
				right.RightID = item.UGID
				rights = { @rights, right }
				
				removedUsers = List.setAdd( removedUsers, item.UGID )
			end
			
			if( loggingOn && Length( removedUsers ) > 0 )
				$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". The rights assigned earlier will be removed from the rights list: " + Str.String( removedUsers ), loggingOn )
			end
			
			Dynamic	llnode, webnode
			if( node && IsNotError( node ) )
				webnode = $WebNode.WebNodes.GetItem( node.pSubType );
				if( IsNotError( webnode ) )
					llnode = WebNode.LLNode()
					resUpdate = llnode.NodeRightsUpdate( node, rights )
					if( !resUpdate.ok )
						$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". ClearPrevRigts error: " + resUpdate.errMsg, loggingOn )
					else
						sqlStr = "delete from [PAWDDFRightsPrevAudit] where [DataID] = " + Str.String( node.pID )
						$SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
					end
				end
			end
		else
			$PAWDPERMTEMPLATES.Utils.putRecordToLogData( prgCtx, Str.String(node.pID) + ". Deleting previously assigned rights is not required.", loggingOn )
		end
	end
end
