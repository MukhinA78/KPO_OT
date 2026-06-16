package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public Object getRepDataTransmittalData inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx		 = .PrgSession()
		Assoc 		ret, extData = Assoc.CreateAssoc()
		String 		sqlStr
		Dynamic 	status
		RecArray	docs
		Integer		i
			
		ret.ok = true 
		
		/*if !IsFeature(request, 'projectDictVal')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
		end	*/	
		
		if ret.ok
			
			sqlStr = "WITH " + \ 
					"CatMap(CatID, AttrName, AttrID) AS " + \
					"(select M.CatID, M.AttrName, CAST(SUBSTRING(M.RegionName, LEN('Attr_' + CAST(M.CatID as varchar) + '_') + 1, LEN(M.RegionName) - LEN('Attr_' + CAST(M.CatID as varchar) + '_')) as numeric) as AttrID " + \ 
					"from CatRegionMap M), " + \
					"TransInt(trans_id, trans_name, data_id, release_id, sendtime) AS " + \
					"(select distinct TVDR.trans_id, TVDR.trans_name, TVDR.data_id, TVDR.release_id, max(TVDR.sendtime) " + \ 
					"from trans_transmittal_history TVDR inner join DTreeCore DVDR on DVDR.DataID = TVDR.trans_id and DVDR.Deleted = 0 and DVDR.Name like 'VDRECM%'" + \
					"group by TVDR.trans_id, TVDR.trans_name, TVDR.data_id, TVDR.release_id), " + \
					"TransExt(trans_id, trans_name, data_id, release_id, sendtime) AS " + \
					"(select distinct TRTV.trans_id, TRTV.trans_name, TRTV.data_id, TRTV.release_id, max(TRTV.sendtime) " + \
					"from trans_transmittal_history TRTV inner join DTreeCore DRTV on DRTV.DataID = TRTV.trans_id and DRTV.Deleted = 0 and DRTV.Name like 'RTVECM%'" + \
					"group by TRTV.trans_id, TRTV.trans_name, TRTV.data_id, TRTV.release_id), " + \
					"TransAudit(TransID, TaskID, CreateDateTask, CompletDateTask, DocID, RevID, DiscID, DiscName, TaskStatusN, TaskStatusS) AS " + \
					"(select TA.NodeID as 'TransID', TA.TaskID as 'TaskID', Task.CreateDate as 'CreateDateTask', Task.DateCompleted as 'CompletDateTask', TAD.DocID as 'DocID', TAD.RevisionID as 'RevID', TAR.DisciplineID as 'DiscID', Disc.Name as 'DiscName', Task.Status as 'TaskStatusN' " + \
					", case " + \ 
						"when Task.Status = 0 then 'Pending' " + \
						"when Task.Status = 1 then 'In Process' " + \
						"when Task.Status = 2 then 'Issue' " + \
						"when Task.Status = 3 then 'On Hold' " + \
						"when Task.Status = -1 then 'Completed' " + \
						"when Task.Status = -2 then 'Cancelled' " + \
						"else NULL " + \
					"end as 'TaskStatusS' " + \
					"from KPO_EDPM_Transmittal_Audit TA " + \
					"inner join KPO_EDPM_Transmittal_Audit_Docs TAD on TAD.AuditID = TA.ID " + \
					"left join (select distinct TARS.AuditID, TARS.DisciplineID from KPO_EDPM_Transmittal_Audit_Recipients TARS) TAR on TAR.AuditID = TA.ID " + \
					"left join DTreeCore Disc on Disc.DataID = TAR.DisciplineID " + \
					"left join DTreeCore Task on Task.DataID = TA.TaskID " + \
					"where TA.RoleCode = 'A' and TA.isActual = 1), " + \
					"TaskListOld(TransID, DocID, RevID, TaskID, CreateDateTask, CompletDateTask, TaskStatusN, TaskStatusS, DiscName) AS " + \
					"(select TVDR.trans_id as 'TransID', TVDR.data_id as 'DocID', TVDR.release_id as 'RevID', T.DataID as 'TaskID',T.CreateDate as 'CreateDateTask', T.DateCompleted as 'CompletDateTask', T.Status as 'TaskStatusN' " + \
					", case " + \
						"when T.Status = 0 then 'Pending' " + \
						"when T.Status = 1 then 'In Process' " + \
						"when T.Status = 2 then 'Issue' " + \
						"when T.Status = 3 then 'On Hold' " + \
						"when T.Status = -1 then 'Completed' " + \
						"when T.Status = -2 then 'Cancelled' " + \
						"else NULL " + \
					"end as 'TaskStatusS' " + \
					",REPLACE(REPLACE(T.Name,DVDR.Name + ' (',''),'-A-DDM)','') as 'DiscName' " + \
					"from trans_transmittal_history TVDR " + \ 
					"inner join DTreeCore DVDR on DVDR.DataID = TVDR.trans_id and DVDR.Deleted = 0 and DVDR.Name like 'VDRECM%' " + \ 
					"inner join DTreeCore Comp on Comp.ParentID = TVDR.release_id " + \
					"left join DTreeCore TList on TList.ParentID = TVDR.trans_id and TList.Deleted = 0 and TList.SubType = 204 " + \
					"left join DTreeCore T on T.ParentID = -TList.DataID and T.Name like '%-A-DDM)' and T.ExtendedData like ('%''Name''='''+ Comp.Name +'''%') and T.Status <> -2) " + \
					"select tab.* from " + \
					"( " + \
					"select " + \ 
					"C.DataID " + \
					",C.Name " + \
					", case " + \
						"when NewData.DiscName is not NULL then NewData.DiscName " + \
						"when OldData.DiscName is not NULL then OldData.DiscName " + \
						"else NULL " + \
					"end as 'Discipline' " + \
					",A1.ValStr as 'KPODocNumber' " + \
					",COALESCE(A15.ValStr, A16.ValStr, null) as BookNumber " + \
					",ISNULL(CAST((case " + \
					"when A2.AttrType = 600 then (select Dict1.Attr_Code from KPO_Docs_Revisions Dict1 where Dict1.Attr_RecordID = A2.ValInt) " + \
					"else A2.ValStr end) as varchar),'') + ISNULL(CAST(A3.ValInt as varchar),'') as 'RevisionNumber' " + \
					",ISNULL(CAST(case " + \
						"when A2.AttrType = 600 then 'Yes' " + \ 
						"else  case when A2.ValStr = " + \
						"(select max(ll.ValStr) as lastRevision  from DTree d INNER JOIN LLAttrData ll ON ll.ID = d.DataID and ll.AttrID = 53 where d.Name = C.Name and d.SubType = 136 and d.ExAtt1 is not null) " + \
						"then 'Yes' else 'No' end end as varchar),'') as 'LastRevision' " + \
						",Dict2.Attr_Code as 'PONumber' " + \
					",Dict2.Attr_RecordID as 'POID' " + \
					",A5.ValStr as 'CON' " + \
					",A6.ValStr as 'VendorDocumentNumber' " + \
					",A12.ValStr as 'SupplierTransmittalNumber' " + \
					",Dict3.Attr_RecordID as 'ProjectID'" + \
					",Dict3.Attr_Description as 'ProjectName' " + \
					",A8.ValLong as 'Title' " + \
					",Dict3.Attr_DescriptionRU as 'ProjectNameRU' " + \
					",A9.ValLong as 'TitleRU' " + \
					//--,C.CreateDate as 'CreateDate' --"Document/Placeholder Create Date" --???? same?
					",FORMAT( P.CreateDate, 'd', 'en-US' ) as 'CreateDate' " + \
					",Dict5.Attr_Code as 'IssueReason' " + \ //,'?' as 'IssueReason'
					",FORMAT( A10.ValDate, 'd', 'en-US' ) as 'IssueDatePlan' " + \
					",FORMAT( A11.ValDate, 'd', 'en-US' ) as 'IssueDateFact' " + \
					",TI.trans_id as 'VDRID' " + \
					",TI.trans_name as 'VDRNumber' " + \ 
					",TI.sendtime  as 'VDRDate' " + \
					",case " + \
						"when TL.DataID is NULL then 'Packaged' " + \
						"when (select count(T2.DataID) from DTreeCore T2 where T2.ParentID = -TL.DataID and T2.Status < 0 and T2.SubType = 31402) = (select count(T3.DataID) from DTreeCore T3 where T3.ParentID = -TL.DataID and T3.SubType = 31402) " + \
						"then 'Completed' " + \
						"when (select count(T1.DataID) from DTreeCore T1 where T1.ParentID = -TL.DataID and T1.Status >= 0 and T1.SubType = 31402) > 0 then 'In Process' " + \
						"else NULL " + \
					"end as 'ReviewStatus' " + \ // --transmittal tasks status
					",case " + \
						"when TE.trans_id is NULL then DATEDIFF(day, TI.sendtime, GETDATE()) " + \
						"else DATEDIFF(day, TI.sendtime, TE.sendtime) " + \
					"end as 'KPOTime' " + \ // --"Days of Review Overdue" - datenow - transmittal date
					",case " + \
						"when NewData.CreateDateTask is not NULL and NewData.CompletDateTask is not NULL then DATEDIFF(day, NewData.CreateDateTask, NewData.CompletDateTask) " + \
						"when NewData.CreateDateTask is not NULL and NewData.CompletDateTask is NULL then DATEDIFF(day, NewData.CreateDateTask, GETDATE()) " + \
						"when OldData.CreateDateTask is not NULL and OldData.CompletDateTask is not NULL then DATEDIFF(day, OldData.CreateDateTask, OldData.CompletDateTask) " + \
						"when OldData.CreateDateTask is not NULL and OldData.CompletDateTask is NULL then DATEDIFF(day, OldData.CreateDateTask, GETDATE()) " + \
					"end as 'TimeEnginReview' " + \ 
					",case when (PATINDEX('Book ',A15.ValStr) is not NULL or " +\
					"PATINDEX('Book ',A16.ValStr) is not NULL or " + \
					"(select count(DSub.DataID) from TransInt TISub " + \
					"inner join DTreeCore DSub on TISub.release_id = DSub.ParentID and DSub.Deleted = 0 " + \
					"and (PATINDEX('%) Book %',DSub.Name) is not NULL and PATINDEX('%) Book %',DSub.Name) <> 0) " + \ 
					"where TISub.trans_id = TI.trans_id) > 0) " + \
					"then 14 " + \
					"else 7 " + \
					"end as 'ReviewPlan' " + \
					
					//",Dict4.Attr_Code as 'ReturnCode' " + \
					",case when (select count(T2.DataID) from DTreeCore T2 where T2.ParentID = -TL.DataID and T2.Status < 0 and T2.SubType = 31402) = (select count(T3.DataID) from DTreeCore T3 where T3.ParentID = -TL.DataID and T3.SubType = 31402) then Dict4.Attr_Code else NULL end as 'ReturnCode' " + \
					",TE.trans_id as 'RTVID' " + \  //-- transmittal ID for link
					",TE.trans_name as 'RTVNumber' " + \ //--external transmittal
					",FORMAT( TE.sendtime, 'd', 'en-US' ) as 'RTVDate' " + \
					",TL.DataID as 'TaskListID' " + \
					",case " + \
						"when NewData.TaskID is not NULL then NewData.TaskID " + \
						"when OldData.TaskID is not NULL then OldData.TaskID " + \
						"else NULL " + \
					"end as 'TaskID' " + \
					",case " + \
						"when NewData.CreateDateTask is not NULL then NewData.CreateDateTask " + \
						"when OldData.CreateDateTask is not NULL then OldData.CreateDateTask " + \
						"else NULL " + \
					"end as 'CreateDateTask' " + \
					",case " + \
						"when NewData.CompletDateTask is not NULL then NewData.CompletDateTask " + \
						"when OldData.CompletDateTask is not NULL then OldData.CompletDateTask " + \
						"else NULL " + \
					"end as 'CompletDateTask' " + \
					",case " + \
						"when NewData.TaskStatusS is not NULL then NewData.TaskStatusS " + \
						"when OldData.TaskStatusS is not NULL then OldData.TaskStatusS " + \
						"else NULL " + \ 
					"end as 'TaskStatus' " + \
					"from DTreeCore C " + \
					"inner join (select ll.ID, max(ll.VerNum) as v from LLAttrData ll group by ll.ID) mrev on C.DataID = mrev.ID " + \
					"inner join LLAttrData A on C.DataID = A.ID and A.AttrID = 1 and A.VerNum = mrev.v " + \
					"inner join DTreeCore D on D.DataID = A.DefID and D.SubType = 131 and D.Name in ('EDPM Contractor Documents (KPO numbering)','EDPM Contractor Documents (Supplier numbering)') " + \
					"inner join TransInt TI on C.ParentID = TI.release_id " + \
					"left join TransExt TE on C.ParentID = TE.release_id " + \
					"left join DTreeCore TL on TI.trans_id = TL.ParentID and TL.SubType = 204 and TL.Deleted = 0 " + \
					"left join DTreeCore P on P.DataID = C.ParentID " + \
					"left join TransAudit NewData on NewData.RevID = C.DataID and NewData.TransID = TI.trans_id " + \
					"left join TaskListOld OldData on OldData.RevID = C.ParentID and OldData.TransID = TI.trans_id and OldData.TaskID is not NULL " + \
					"left join CatMap M1 on D.DataID = M1.CatID and M1.AttrName = 'Complete Number' " + \
					"left join LLAttrData A1 on A.ID = A1.ID and A1.DefID = D.DataID and A1.AttrID = M1.AttrID and A1.VerNum = mrev.v " + \
					"left join CatMap M2 on D.DataID = M2.CatID and M2.AttrName = 'Revision' " + \
					"left join LLAttrData A2 on A.ID = A2.ID and A2.DefID = D.DataID and A2.AttrID = M2.AttrID and A2.VerNum = mrev.v " + \
					"left join CatMap M3 on D.DataID = M3.CatID and M3.AttrName = 'Revision Number' " + \
					"left join LLAttrData A3 on A.ID = A3.ID and A3.DefID = D.DataID and A3.AttrID = M3.AttrID and A3.VerNum = mrev.v " + \
					"left join CatMap M4 on D.DataID = M4.CatID and M4.AttrName = 'PO Number' " + \
					"left join LLAttrData A4 on A.ID = A4.ID and A4.DefID = D.DataID and A4.AttrID = M4.AttrID and A4.VerNum = mrev.v " + \
					"left join KPO_EDPM_PurchaseOrders Dict2 on Dict2.Attr_RecordID = A4.ValInt " + \
					"left join CatMap M5 on D.DataID = M5.CatID and M5.AttrName = 'CON' " + \
					"left join LLAttrData A5 on A.ID = A5.ID and A5.DefID = D.DataID and A5.AttrID = M5.AttrID and A5.VerNum = mrev.v " + \
					"left join CatMap M6 on D.DataID = M6.CatID and M6.AttrName = 'Supplier Document Number' " + \
					"left join LLAttrData A6 on A.ID = A6.ID and A6.DefID = D.DataID and A6.AttrID = M6.AttrID and A6.VerNum = mrev.v " + \
					"left join CatMap M7 on D.DataID = M7.CatID and M7.AttrName = 'Project Name' " + \
					"left join LLAttrData A7 on A.ID = A7.ID and A7.DefID = D.DataID and A7.AttrID = M7.AttrID and A7.VerNum = mrev.v " + \
					"left join KPO_EDPM_ProjectNames Dict3 on Dict3.Attr_RecordID = A7.ValInt " + \
					"left join CatMap M8 on D.DataID = M8.CatID and M8.AttrName = 'Title (English)' " + \
					"left join LLAttrData A8 on A.ID = A8.ID and A8.DefID = D.DataID and A8.AttrID = M8.AttrID and A8.VerNum = mrev.v " + \
					"left join CatMap M9 on D.DataID = M9.CatID and M9.AttrName = 'Title (Russian)' " + \
					"left join LLAttrData A9 on A.ID = A9.ID and A9.DefID = D.DataID and A9.AttrID = M9.AttrID and A9.VerNum = mrev.v " + \
					"left join CatMap M10 on D.DataID = M10.CatID and M10.AttrName = 'Issue Date (Plan)' " + \
					"left join LLAttrData A10 on A.ID = A10.ID and A10.DefID = D.DataID and A10.AttrID = M10.AttrID and A10.VerNum = mrev.v " + \
					"left join CatMap M11 on D.DataID = M11.CatID and M11.AttrName = 'Issue Date (Fact)' " + \
					"left join LLAttrData A11 on A.ID = A11.ID and A11.DefID = D.DataID and A11.AttrID = M11.AttrID and A11.VerNum = mrev.v " + \
					"left join CatMap M12 on D.DataID = M12.CatID and M12.AttrName = 'Supplier Transmittal Number' " + \
					"left join LLAttrData A12 on A.ID = A12.ID and A12.DefID = D.DataID and A12.AttrID = M12.AttrID and A12.VerNum = mrev.v " + \
					"left join CatMap M13 on D.DataID = M13.CatID and M13.AttrName = 'Return Code' " + \
					"left join LLAttrData A13 on A.ID = A13.ID and A13.DefID = D.DataID and A13.AttrID = M13.AttrID and A13.VerNum = mrev.v " + \
					"left join KPO_EDPM_ReturnCodes Dict4 on Dict4.Attr_RecordID = A13.ValInt " + \
					"left join CatMap M14 on D.DataID = M14.CatID and M14.AttrName = 'Issue Reason' " + \
					"left join LLAttrData A14 on A.ID = A14.ID and A14.DefID = D.DataID and A14.AttrID = M14.AttrID and A14.VerNum = mrev.v " + \
					"left join KPO_EDPM_IssueReasons Dict5 on Dict5.Attr_RecordID = A14.ValInt " + \
					
					"left join CatMap M15 on D.DataID = M15.CatID and M15.AttrName = 'BOOK Number (Book 1 of 7)' " + \
					"left join LLAttrData A15 on A.ID = A15.ID and A15.DefID = D.DataID and A15.AttrID = M15.AttrID and A15.VerNum = mrev.v " + \
					"left join CatMap M16 on D.DataID = M16.CatID and M16.AttrName = 'BOOK Number with Revision' " + \
					"left join LLAttrData A16 on A.ID = A16.ID and A16.DefID = D.DataID and A16.AttrID = M16.AttrID and A16.VerNum = mrev.v " + \
					
					"where C.SubType = 136 and C.Deleted = 0 " + \
					") tab "
					
			String addWhere = "where 1=1 "
			if IsFeature(request, 'projectDictVal') && IsDefined(request.projectDictVal) && !(request.projectDictVal == '')
				addWhere += " and tab.ProjectID = " + request.projectDictVal
			end
			
			if IsFeature(request, 'PODictVal') && IsDefined(request.PODictVal) && !(request.PODictVal == '')
				addWhere += " and tab.POID = " + request.PODictVal
			end
			
			if IsFeature(request, 'DateFrom') && IsDefined(request.DateFrom) && !(request.DateFrom == '')
				addWhere += Str.Format( " and tab.VDRDate >= '%1'", request.DateFrom )
				//addWhere += " and tab.VDRDate >= '" + request.DateFrom +"'"
			end
			
			if IsFeature(request, 'DateTo') && IsDefined(request.DateTo) && !(request.DateTo == '')
				addWhere += Str.Format( " and tab.VDRDate <= '%1'", request.DateTo )
				//addWhere += " and tab.VDRDate <= '" + request.DateTo +"'"
			end
			
			
			sqlStr += addWhere
			
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		end
		
		if ret.ok
			docs = status
			
			for i = 1 to Length(docs)
				if !( isDefined(docs[i].IssueReason ) )
					
					if isFeature(extData, docs[i].VDRID)
						docs[i].IssueReason = extData.(docs[i].VDRID).IssueReason
					else
						extData.(docs[i].VDRID) = Assoc.CreateAssoc()
						Integer transID = docs[i].VDRID
						Dynamic res = $KPOTRANSMITTALEXTENSION.TransUpdateUtils.GetTransmittalHeaderData(prgCtx,transID)
						
						if res.ok
							extData.(docs[i].VDRID).IssueReason = res.transHeaderData.IssueReason
							docs[i].IssueReason = res.transHeaderData.IssueReason
						else
							extData.(docs[i].VDRID).IssueReason = undefined
						end
					end
				end
			end	
			
		end
		
		ret.data = docs
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
