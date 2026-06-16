package PAWDPERMTEMPLATES::Utils

public object Utils inherits PAWDPERMTEMPLATES::PAWDPERMTEMPLATESRoot
	
	public function Assoc GetTemplateData(Object prgCtx, string NotificationTemplateId)
		
		string	sqlStr = str.Format( "select *, Message [messageBody] from [SSEmailTemplates] where TemplateID = '%1'", NotificationTemplateId)
		Assoc res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		if(!res.OK || !IsDefined(res.data) || Length(res.data) == 0 ) 
			return .err( str.Format( "Can't get notification template: %1", NotificationTemplateId))
		end
		
		Assoc template = Assoc.FromRecord(res.data[1])
		
		return .ok( template )
	end
	
	public function Assoc	getDuplicatePermissionsPageData( Object prgCtx, integer currentPage, integer countRecordOnPage )
		
		string		sqlStrCount = 	"with AllRecords as ( " +
									"select * " +
									"from " +
									"    [DTreeACL] " +
									"group by " +
									"      [OwnerID] " +
									"      ,[ParentID] " +
									"      ,[DataID] " +
									"      ,[RightID] " +
									"      ,[Permissions] " +
									"      ,[ACLType] " +
									"      ,[See] " +
									"HAVING " +
									"    COUNT(*) > 1 ) " +
									"select count(*) as totalCount from AllRecords",
					sqlStr = 	"with AllRecords as " +
								"( " +
								"select " +
								"	  row_number() over(order by DataID desc) as RowNumber, " +
								"	   [OwnerID] " +
								"      ,[ParentID] " +
								"      ,[DataID] " +
								"      ,[RightID] " +
								"      ,[Permissions] " +
								"      ,[ACLType] " +
								"      ,[See] " +
								"from " +
								"    [DTreeACL] " +
								"group by " +
								"      [OwnerID] " +
								"      ,[ParentID] " +
								"      ,[DataID] " +
								"      ,[RightID] " +
								"      ,[Permissions] " +
								"      ,[ACLType] " +
								"      ,[See] " +
								"having  " +
								"    count(*) > 1 " +
								") " +
								"SELECT 0 as selected, dt.Name, dtacl.* from AllRecords dtacl " +
								"left join [DTree] dt on dt.DataID = dtacl.DataID " +
								"	where RowNumber BETWEEN %1 AND %2 " +
								"order by dtacl.RowNumber"
		
		if( !IsDefined( currentPage ) )
			currentPage = 1
		end
		Integer		startRow = 1, endRow = countRecordOnPage
		endRow = currentPage * countRecordOnPage
		startRow = endRow - countRecordOnPage
		sqlStr = str.format( sqlStr, startRow, endRow )
		Assoc	res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		Assoc	resTotal = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStrCount, false )
		
		Assoc ret = Assoc{
			"ok":true,
			"recordsData": res.Data,
			"totalCountData": resTotal.data[1].totalCount
		}
		
		return ret
	end
	
	public function Dynamic getUExclusionDate( prgCtx, integer uID, integer gID )
		Assoc ret
		String sqlStr = "select * from KUAFChildren_KPOExt where ID=%1 and ChildID=%2"
		sqlStr = str.format( sqlStr, gID, uID )
		ret	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		return ret
	end
	
	public function assoc getLicenseTypes( Object prgCtx, list gIDs )
		Assoc	ret
		String	sqlStr = "declare @groupTree table (endGroupID int, groupId int) " + \
				
				";with groupTree (EndGroupID, ID) as " + \
				"( " + \
				"	select g.ID as EndGroupID, g.ID " + \
				"	from dbo.KUAF as g " + \
				"	where g.Type = 1 and g.Deleted = 0 and g.ID in (%1) " + \
				
				"	union all " + \
				
				"	select t.EndGroupID, c.ID " + \
				"	from dbo.KUAFChildren as c " + \
				"		 join groupTree as t on t.ID = c.ChildID  and t.EndGroupID != t.ID " + \
				") " + \
				
				"select k.ID, k.Name, AccessType = case when isnull(g.MaxSee, 0) > 2 then 'Full' else 'Read-Only' end " + \
				"from (select EndGroupID, MAX(ISNULL(MaxSee, 0)) as MaxSee " + \
				"	from groupTree as gt " + \
				"		left join dbo.KPO_DTreeACL_MaxSee as ms on ms.GroupId = gt.ID " + \
				"	group by EndGroupID) as g " + \
				"	inner join dbo.KUAF as k on k.ID = g.EndGroupID"
		sqlStr = str.format( sqlStr, Str.Join( gIDs, ', ') )
		ret	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		return ret
	end
	
	public function Dynamic putRecordToLogData( Object prgCtx, String message, Boolean on )
		Assoc ret
		if( on )
			message = Str.ReplaceAll( message, "'", "''" )
			String sqlStr = "insert into PAWDDFRightsLog( Message, LogDate ) values ( N'"
			sqlStr += ( message )? message : "" 
			sqlStr += "', :A1 )"
			ret	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true, {Date.Now() } )
		end
		return ret
	end
	
	public function Dynamic getDFLogData( Object prgCtx, Integer startRow, Integer endRow, String msgFilter, String dateFrom, String dateTo )
		String		msgFilterSql = " and upper( l.[Message] ) like upper(N'%" + msgFilter + "%') "
		String		dateFilterSql = " and l.[LogDate] >= '" + dateFrom + "' and l.[LogDate] <='" + dateTo + "' "
		String		sqlStr =	"with AllRecords as " 
					sqlStr +=	"( "
					sqlStr +=	"select row_number() over(order by LogDate desc) as RowNumber, [ID] "
	  				sqlStr +=	",l.[Message] "
      				sqlStr +=	",[LogDate] "
  					sqlStr +=	"from [PAWDDFRightsLog] as l "
					sqlStr +=	"where (1 = 1) "
					if( msgFilter )
						sqlStr += msgFilterSql
					end
					if( dateFrom && dateTo )
						sqlStr += dateFilterSql
					end
					sqlStr +=	") "
					sqlStr +=	"select * from AllRecords "
					sqlStr +=	"where RowNumber BETWEEN " + Str.String( startRow ) + " AND " + Str.String( endRow ) + " "
					
					sqlStr +=	"order by ID desc "
		String		sqlCount = "select count(*) as totalCount from [PAWDDFRightsLog] as l "
					sqlCount += "where ( 1 = 1 ) "
					if( msgFilter )
						sqlCount += msgFilterSql
					end
					if( dateFrom && dateTo )
						sqlCount += dateFilterSql
					end
		Assoc		recordsData	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false ), \
					totalCountData	=	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlCount, false )
		return Assoc{ 
			"recordsData": recordsData,
			"totalCountData": totalCountData
		}
	end
	function String getTemplateNameByID( Object prgCtx, Integer value )
		String ret = "", sqlStr = "select [TemplateName] from [PAWDPermTemplatesData] where [TemplateID]="+Str.String( value )
		Dynamic	res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok && Length(res.data)>0 )
			ret = res.data[1].TemplateName
		end
		return ret
	end
	
	function Assoc setNodeRights( Object prgCtx, DAPINODE node,  List users, integer mask  )
	
		Assoc ret = Assoc{"ok":false,"errMsg":"Undefined error"}
		Dynamic	llnode, webnode, uID
		
		if( node && IsNotError( node ) )
			webnode = $WebNode.WebNodes.GetItem( node.pSubType )
			if( IsNotError( webnode ) )
				llnode = WebNode.LLNode()
			end
		end
		
		if( llnode && isNotError( llnode ) )
			List	rights = {}
			for uID in users
				if( uID )
					Assoc right = Assoc.CreateAssoc()
					right.Type = $LLIApi.UpdateRightAddReplace
					right.PermType = DAPI.PERMTYPE_ACL
					right.RightID = uID
					right.Permissions = mask
					rights = { @rights, right }
				end
			end
			ret = llnode.NodeRightsUpdate( node, rights )
		end
		
		return ret
	end
	
	function Assoc setNodeRightsByID( Object prgCtx, DAPINODE node,  Integer permTemplateID )
		Assoc resUpdate, ret = Assoc{"ok":false,"errMsg":"Undefined error"}
		String sqlStr = "select * from [PAWDPermTemplatesData] where [TemplateID]=" + Str.String( permTemplateID )
		Dynamic	llnode, webnode, tRow, res
		node = DAPI.GetNodeByID( prgCtx.DSession().fSession, node.pID )
		if( node && IsNotError( node ) )
			webnode = $WebNode.WebNodes.GetItem( node.pSubType )
			if( IsNotError( webnode ) )
				llnode = WebNode.LLNode()
			end
		end
		if( llnode && isNotError( llnode ) ) 
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if ( res.ok )
				if( Length( res.data ) > 0 )
					if( IsFeature( res.data[1], 'ClearOwnerRights' ) && res.data[1].ClearOwnerRights )
						resUpdate = llnode.NodeRightRemove( node, DAPI.PERMTYPE_USER ) 
					end
					resUpdate = llnode.NodeRightRemove( node, DAPI.PERMTYPE_GROUP )
					resUpdate = llnode.NodeRightRemove( node, DAPI.PERMTYPE_WORLD )
					Assoc rsettings = Assoc.CreateAssoc()
					rsettings.ClearACLs = TRUE
					List	rights = {}
					for tRow in res.data
						if( tRow.UserID && tRow.PermissionMask )
							Assoc right = Assoc.CreateAssoc()
							right.Type = 3 // add & replace
							right.PermType = DAPI.PERMTYPE_ACL
							right.RightID = tRow.UserID
							right.Permissions = tRow.PermissionMask
							rights = { @rights, right }
							
							if( resUpdate.ok )
							else
							end
						end
					end
					resUpdate = llnode.NodeRightsUpdate( node, rights, rsettings )
					ret = resUpdate
				end
			end
		end
		return ret
	end
	
	public function Assoc SearchTempUsersInGroups(Object prgCtx)
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":"Undefined error"}
		String selectStmt = "select k.ID, k.ChildID, k.ToDate, kg.Name as GName, ku.Name as UName from KUAFChildren_KPOExt k" + \
							" inner join KUAFChildren kc on kc.ID = k.ID and kc.ChildID = k.ChildID" + \
							" left join KUAF kg on kg.ID = k.ID" + \
							" left join KUAF ku on ku.ID = k.ChildID" + \
							" order by k.ToDate"
		Dynamic res
		
		//Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, selectStmt)
		
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg
			return RetVal
		end	
		
		retVal.ok = true
		retVal.data = res.data
		
		return retVal
	end
	
	public function Assoc ExcludeTempUsersFromGroups(Object prgCtx)
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":"Undefined error"}
		Dynamic res, res2
		
		res = .SearchTempUsersInGroups(prgCtx)
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg
			return RetVal
		end
		Dynamic rec
		retVal.data = RecArray.Create({"ID", "GName", "ChildID", "UName", "Status", "Msg"})
		String deleteStmt = "delete from KUAFChildren_KPOExt where ID = :A1 and ChildID = :A2"
		for rec in res.data
			if rec.ToDate < Date.Now()
				Dynamic status = $LLIAPI.UsersPkg.GroupUpdate(
							 prgCtx.USession(),
							 rec.ID,
							 Undefined,
							 Undefined,
							 Undefined,
							 {rec.ChildID},
							 Undefined )
				
				if ( status.ok )
					
					res2 = $SSCOMMON.Utils.execSQL(prgCtx, this, deleteStmt, false, { rec.ID, rec.ChildID } )
					if !res2.ok
						RecArray.AddRecord(retVal.data, {rec.ID, rec.GName, rec.ChildID, rec.UName, false, res2.errMsg})
					else
						RecArray.AddRecord(retVal.data, {rec.ID, rec.GName, rec.ChildID, rec.UName, true, ''})
					end
				else
					RecArray.AddRecord(retVal.data, {rec.ID, rec.GName, rec.ChildID, rec.UName, false, status.errMsg})
				end
			end
		end
		
		return retVal
	end
	
	public function void TestRun()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic res = .ExcludeTempUsersFromGroups(prgCtx)
		echo(res)
	end
end
