package warehousedocs::LLRequestHandlers::ReportMRR

public Object getTaskDetail inherits warehousedocs::LLRequestHandlers::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		Assoc 		ret		= Assoc.CreateAssoc()
		String 		sqlStr
		Dynamic 	res
			
		sqlStr = 	" ;with cte_a as " + \
					" (select a.WorkAudit_SubWorkID, a.WorkAudit_TaskID, a.WorkAudit_TaskIterNum from WAuditTrail a where a.WorkAudit_Status in (21, 41)  group by a.WorkAudit_SubWorkID, a.WorkAudit_TaskID, a.WorkAudit_TaskIterNum) " + \
					" select	a1.WorkAudit_Task_Title as TaskName, " + \
					"		a1.WorkAudit_TaskIterNum as IterNum, " + \
					"		case " + \
					"			when isnull(a3.WorkAudit_UserData,'') like '%WasCompletedWithDisposition%Reject%' then 'Rejected' " + \
					"			when isnull(a3.WorkAudit_UserData,'') like '%WasCompletedWithDisposition%Corrected%' then 'Corrected' " + \
					"			when isnull(a3.WorkAudit_UserData,'') like '%WasCompletedWithDisposition%Approve%' then 'Approved' " + \
					"			when isnull(a3.WorkAudit_UserData,'') like '%WasCompletedWithDisposition%Complete task%' then 'Completed' " + \
					"			when isnull(a3.WorkAudit_UserData,'') like '%Step reassigned to%' " + \
					"				then 'Reassigned to ' + case k_reassigned_to.Type when 1 then k_reassigned_to.Name when 0 then isnull(k_reassigned_to.LastName,'NA') + ', ' + isnull(k_reassigned_to.FirstName,'NA') end " + \ 
					"			when isnull(a3.WorkAudit_UserData,'') like '%StepDelegatedTo%' " + \
					"				then 'Delegated to ' + case k_delegated_to.Type when 1 then k_delegated_to.Name when 0 then isnull(k_delegated_to.LastName,'NA') + ', ' + isnull(k_delegated_to.FirstName,'NA') end " + \
					"			when isnull(a3.WorkAudit_AuditID,0) = 0 and isnull(a2.WorkAudit_AuditID,0) > 0 " + \
					"				then 'Accepted' " + \
					"			else 'Ready' " + \
					"		end as status, " + \
					"		case " + \
					"			when isnull(a3.WorkAudit_PerformerID,0) > 0 " + \ 
					"				then case k3.Type when 1 then k3.Name when 0 then isnull(k3.LastName,'NA') + ', ' + isnull(k3.FirstName,'NA') end " + \ 
					"			when isnull(a3.WorkAudit_PerformerID,0) = 0 and isnull(a2.WorkAudit_PerformerID,0) > 0 " + \
					"				then case k2.Type when 1 then k2.Name when 0 then isnull(k2.LastName,'NA') + ', ' + isnull(k2.FirstName,'NA') end " + \ 
					"			else '' " + \
					"		end as performer, " + \
					"		a1.WorkAudit_Date as dateReady, " + \
					"		a3.WorkAudit_Date as dateDone, " + \
					"		DATEDIFF(d,  a1.WorkAudit_Date, a3.WorkAudit_Date) as days " + \ 
					" from cte_a " + \
					" left join WAuditTrail a1 on a1.WorkAudit_SubWorkID = cte_a.WorkAudit_SubWorkID and a1.WorkAudit_TaskID = cte_a.WorkAudit_TaskID and a1.WorkAudit_TaskIterNum = cte_a.WorkAudit_TaskIterNum and a1.WorkAudit_Status = 21 /* Ready */ " + \ 
					" left join WSubWorkTask swt1 on swt1.SubWorkTask_SubWorkID = a1.WorkAudit_SubWorkID and swt1.SubWorkTask_TaskID = a1.WorkAudit_TaskID " + \
					" left join WSubWork sw1 on sw1.SubWork_SubWorkID = swt1.SubWorkTask_SubWorkID " + \
					" left join WMapTask mt1 on mt1.MapTask_MapID = sw1.SubWork_MapID and mt1.MapTask_TaskID = swt1.SubWorkTask_TaskID " + \ 
					" left join WAuditTrail a2 on a2.WorkAudit_SubWorkID = cte_a.WorkAudit_SubWorkID and a2.WorkAudit_TaskID = cte_a.WorkAudit_TaskID and a2.WorkAudit_TaskIterNum = cte_a.WorkAudit_TaskIterNum and a2.WorkAudit_Status = 22 /* Accept */ " + \
					" left join WAuditTrail a3 on a3.WorkAudit_SubWorkID = cte_a.WorkAudit_SubWorkID and a3.WorkAudit_TaskID = cte_a.WorkAudit_TaskID and a3.WorkAudit_TaskIterNum = cte_a.WorkAudit_TaskIterNum and a3.WorkAudit_Status = 41 /* Action */ " + \
					" left join KUAF as k2 on k2.ID = isnull(a2.WorkAudit_PerformerID, 0) " + \
					" left join KUAF as k3 on k3.ID = isnull(a3.WorkAudit_PerformerID, 0) " + \
					" left join KUAF as k_reassigned_to on k_reassigned_to.ID = isnull(TRY_CAST( " + \
					"			replace( " + \
					"				substring( " + \
					"					isnull(a3.WorkAudit_UserData,''), " + \
					"					1 + charindex(',',isnull(a3.WorkAudit_UserData,''), " + \ 
					"					charindex('Step reassigned to', isnull(a3.WorkAudit_UserData,''))), case when len(isnull(a3.WorkAudit_UserData,'')) >= 2 then len(isnull(a3.WorkAudit_UserData,''))-2 else 0 end), " + \
					"				'}}', '') " + \
					"			as int),0) " + \
					" left join KUAF as k_delegated_to on k_delegated_to.ID = isnull(TRY_CAST( " + \
					"			replace( " + \
					"				substring( " + \
					"					isnull(a3.WorkAudit_UserData,''), " + \
					"					1 + charindex(',',isnull(a3.WorkAudit_UserData,''), " + \ 
					"					charindex('StepDelegatedTo', isnull(a3.WorkAudit_UserData,''))), case when len(isnull(a3.WorkAudit_UserData,'')) >= 2 then len(isnull(a3.WorkAudit_UserData,''))-2 else 0 end), " + \
					"				'}}', '') " + \
					"			as int),0) " + \
					" where cte_a.WorkAudit_SubWorkID = :A1 and mt1.MapTask_SubType = 101 " + \ 
					" order by a1.WorkAudit_Date, a2.WorkAudit_Date, a3.WorkAudit_Date "  

		res = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, request.SubWorkID)

		if IsError(res)
			ret.ok = false
			ret.errMsg = [WAREHOUSEDOCS_ERRMSG.DBError]
		else 
			ret.ok = true
			ret.data = res				 
		end
	
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
