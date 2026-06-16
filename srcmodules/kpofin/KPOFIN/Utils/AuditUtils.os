package KPOFIN::Utils

public object AuditUtils inherits KPOFIN::KpofinRoot
	
	function assoc getCompaundContentAudit(object prgCtx, integer nodeID, integer eventCode = undefined)
		
		string	sqlStr	= "select * from [KPO_FIN_ContentAudit] where [ParentID]=%1 order by [ID] DESC",
				sqlStr1 = "select * from [KPO_FIN_ContentAudit] where [ParentID]=%1 and [EventTypeCode]=%2 order by [ID] DESC"
		sqlStr	= str.format(sqlStr, nodeID)
		sqlStr1	= str.format(sqlStr1, nodeID, eventCode)
		assoc res
		if (isDefined(eventCode))
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr1, true)
		else
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true)
		end
		
		return res
	end
	
	function assoc getAuditForNode(object prgCtx, integer nodeID, integer eventCode = undefined)
		
		string	sqlStr	= "select * from [KPO_FIN_Audit] where [DataID]=%1 and [IsSapEvent] = 0 order by [ID] DESC",
				sqlStr1 = "select * from [KPO_FIN_Audit] where [DataID]=%1 and [EventTypeCode]=%2 and [IsSapEvent] = 0 order by [ID] DESC"
		sqlStr	= str.format(sqlStr, nodeID)
		sqlStr1	= str.format(sqlStr1, nodeID, eventCode)
		assoc res
		if (isDefined(eventCode))
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr1, true)
		else
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true)
		end
		
		return res
	end
	
	function void putRecordToInvoiceAudit(object prgCtx, assoc r)
		
		string sqlStr = " insert into [KPO_FIN_Audit] " + 
						"([DataID], [NodeName], [SubType], [EventTypeStr], [EventTypeCode], " +
						"[OldValue], [NewValue], [UserID], [UserFullName], [IsSapEvent]) " + 
						"values (%1, N'%2', %3, N'%4', %5, N'%6', N'%7', %8, N'%9', %(10)) "
		sqlStr = str.format(sqlStr, 	r.DataID,
										Str.ReplaceAll(r.NodeName, "'", "''"),
										r.SubType,
										r.EventTypeStr, 
										r.EventTypeCode,
										(r.OldValue)?r.OldValue:"",
										(r.NewValue)?r.NewValue:"",
										r.UserID,
										Str.ReplaceAll(r.UserFullName, "'", "''"),
										(r.IsSapEvent)?r.IsSapEvent:0
		)
		$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true)
	end
	
	function assoc updateInvoiceAuditRecordByUser(object prgCtx, assoc r)
		
		string sqlStr = "update KPO_FIN_Audit set UserID = %1, UserFullName = '%2' where ID = %3"
		
		sqlStr = str.format(sqlStr, r.UserID,	Str.ReplaceAll(r.UserFullName, "'", "''"), r.ID	)
		
		return $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true)
	end
	
	function string getUserFullName(Object prgCtx, Integer userID)
		
		string	userFullName = ""
		RecArray u = UAPI.getByID(prgCtx.uSession().fSession, userID)
		string	lName = (u[1].LastName)?u[1].LastName:"",
				fName= (u[1].FirstName)?u[1].FirstName:""
				
		userFullName = lName + ", " + fName + " (" + u[1].Name + ")"
		return userFullName
	end
	
	function void putToAudit(object prgCtx, dapinode node, string newValue, assoc settings, string eventType, integer eventCode)
		
		integer	nodeID = node.pID,
				subType = node.pSubType
		string	nodeName = node.pName

		Integer		userID = prgCtx.GetSessionProperty( 'AuditUserID' )
		if isUndefined(userID)
			userID = prgCtx.fUSession.fUserId
		end
		
		string oldValue = undefined
		string sqlGetOldValue = "select  top 1 [ID], [UserID], [NewValue] from [KPO_FIN_Audit] where " +
								"[DataID]=%1 and [EventTypeCode] = %2  and [IsSapEvent] = 0 order by [EventDate] desc"
		sqlGetOldValue = str.format(sqlGetOldValue, nodeID, eventCode)
		Integer rowID, oldUserID
		
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetOldValue, false)
		if (res.ok && length(res.data) > 0)
			oldValue = res.data[1].NewValue
			rowID = res.data[1].ID
			oldUserID = res.data[1].UserID
		end
		assoc r = assoc{	"ID" : rowID, \
							"DataID" : nodeID, \
							"NodeName" : nodeName, \
							"SubType" : subType, \
							"EventTypeStr" : eventType, \ 
							"EventTypeCode": eventCode, \
							"OldValue": oldValue, \
							"NewValue": newValue, \
							"UserID": userID, \
							"UserFullName" : .getUserFullName(prgCtx, userID) \
						}
		string sqlCheck =	"select count(*) countRow from [KPO_FIN_Audit] " +
							"where [DataID] = %1 and [EventTypeCode] = %2" +
							""
		sqlCheck = str.format(sqlCheck, nodeID, eventCode)
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlCheck, false)
		if (!res.ok)
			return
		end
		if (res.data[1].countRow == 0 || (res.data[1].countRow > 0 && oldValue != newValue))
			.putRecordToInvoiceAudit(prgCtx, r)
		elseif (oldUserID == 1000 && userID > 1000)		
			//.updateInvoiceAuditRecordByUser(prgCtx, r)
			// we run asynchronously to avoid database deadlocks
			$DistributedAgent.MapReducePkg.Map( prgCtx, "KPOFIN_UpdateFinAuditUser", r )
		end
	end
end
