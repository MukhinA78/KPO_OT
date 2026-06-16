package warehousedocs::LLRequestHandlers::ReportMRR

public Object getWFList inherits warehousedocs::LLRequestHandlers::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx		 = .PrgSession()
		Assoc 		ret//, extData = Assoc.CreateAssoc()
		String 		sqlStr
		Dynamic 	status
		//RecArray	docs
		Integer		i
		Assoc 		settings = $Warehousedocs.SettingsUtils.getMRRSettings( prgCtx )
			
		ret.ok = true 
		
		//if !IsFeature(request, 'userID')
		//	ret.ok = false
		//	ret.errMsg = 'No user selected'
		//end	
		
		if ret.ok
			
			sqlStr = Str.Format("Select " + \
					 "map.Map_MapObjID as MapObjID " + \
					", map.Map_MapID as MapID  " + \
					", wsw.SubWork_WorkID as WorkID " + \
					", wsw.SubWork_SubWorkID as SubWorkID " + \
					", wsw.SubWork_DateInitiated as DateInitiated " + \
					", wsw.SubWork_DateCompleted as DateCompleted " + \
					", wsw.SubWork_Title as Title " + \
					", ww.Work_Status " + \
					", ww.Work_OwnerID as OwnerID " + \
					", wsw.SubWork_CustomData as CustomData " + \
					", CONCAT (k.FirstName, ' ', k.LastName) as Initiator " + \
					", wfd.WF_ValStr as warehouse " + \
					", wfd2.WF_ValStr as mrrType " + \
					", tasks.SubWorkTask_Title as curentTask " + \
					
					//TEM add columns
					", tasks.SubWorkTask_TaskID as CurTaskID " + \
					", case when p.Type = 1 then p.Name else CONCAT (p.FirstName, ' ', p.LastName) end as CurPerformer " + \
					", (select top 1 WA1.WorkAudit_Date from WWorkAudit WA1 where WA1.WorkAudit_WorkID = wsw.SubWork_WorkID " + \
					" and WA1.WorkAudit_SubWorkID = wsw.SubWork_SubWorkID and WA1.WorkAudit_TaskID = tasks.SubWorkTask_TaskID " + \
					" and WA1.WorkAudit_Status = 22 and WA1.WorkAudit_Date > tasks.SubWorkTask_DateReady and WA1.WorkAudit_PerformerID = tasks.SubWorkTask_PerformerID order by WA1.WorkAudit_Date desc ) as DateAccept " + \
					", (select top 1 WA2.WorkAudit_Date from WWorkAudit WA2 where WA2.WorkAudit_WorkID = wsw.SubWork_WorkID " + \ 
					" and WA2.WorkAudit_SubWorkID = wsw.SubWork_SubWorkID and WA2.WorkAudit_TaskID = tasks.SubWorkTask_TaskID " + \
					" and WA2.WorkAudit_Status = 23 and WA2.WorkAudit_Date > tasks.SubWorkTask_DateReady order by WA2.WorkAudit_Date desc ) as DateReassign " + \
					
					//TEM end
					
					"from WMap map " + \
					"inner JOIN WSubWork wsw ON wsw.SubWork_MapID = map.Map_MapID " + \
					"inner join WWork ww ON wsw.SubWork_WorkID = ww.Work_WorkID " + \
					"inner JOIN KUAF k ON k.ID = ww.Work_OwnerID " + \
					"Left JOIN WFAttrData wfd ON wfd.WF_ID = wsw.SubWork_WorkID and wfd.WF_AttrID = 3  " + \
					"Left JOIN WFAttrData wfd2 ON wfd2.WF_ID = wsw.SubWork_WorkID and wfd2.WF_AttrID = 4 " + \
					"LEFT JOIN WSubWorkTask tasks ON tasks.SubWorkTask_WorkID = wsw.SubWork_WorkID AND tasks.SubWorkTask_Status in (5, 2, 3) " + \
					"left join KUAF p on p.ID = tasks.SubWorkTask_PerformerID " + \ //TEM
					"where map.Map_MapObjID = %1 ",  settings.MRRMapID)
		
			if IsFeature(request, 'wfName') && IsDefined(request.wfName) && !(request.wfName == '')
				sqlStr += " and upper(wsw.SubWork_Title) like upper('%" + request.wfName + "%') "
			end	
				
			if IsFeature(request, 'wfStatus') && IsDefined(request.wfStatus) && !(request.wfStatus == '')
				sqlStr += " and ww.Work_Status = " + request.wfStatus
			end	
			if IsFeature(request, 'employee') && IsDefined(request.employee) && !(request.employee == '')
				sqlStr += " and k.ID = " + request.employee
			end	
			if IsFeature(request, 'warehouse') && IsDefined(request.warehouse) && !(request.warehouse == '')
				sqlStr += " and wfd.WF_ValStr = '" + request.warehouse + "'"
			end	
			if IsFeature(request, 'mrrType') && IsDefined(request.mrrType) && !(request.mrrType == '')
				sqlStr += " and wfd2.WF_ValStr = '" + request.mrrType + "'"
			end	
			
			if IsFeature(request, 'dateFrom') && IsDefined(request.dateFrom) && !(request.dateFrom == '')
				sqlStr += Str.Format( " and wsw.SubWork_DateInitiated >= '%1'", request.dateFrom )
			end
			
			if IsFeature(request, 'dateTo') && IsDefined(request.dateTo) && !(request.dateTo == '')
				sqlStr += Str.Format( " and wsw.SubWork_DateInitiated <= dateadd(day,1,'%1')", request.dateTo )
			end
			
			if IsFeature(request, 'curTask') && IsDefined(request.curTask) && Length( request.curTask ) > 0
				Dynamic tasks = Web.FromJSON( request.curTask )
				if length( tasks ) > 0
					string subquery = "" 
					for( i = 1; i <= length( tasks ); i += 1 )
						if Length ( subquery ) > 0
							subquery += " or "
						end
						subquery += Str.Format("tasks.SubWorkTask_Title like '%1%%'", tasks[i] ) 
					end
					sqlStr += Str.Format( " and (%1)", subquery )
				end
			end
	
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
		if IsError(status)
				ret.ok = false
				ret.errMsg = [WAREHOUSEDOCS_ERRMSG.DBError] 
			end
		end
	
		ret.data = status
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
