package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public Object getDocsForEmp inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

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
		
		if !IsFeature(request, 'userID')
			ret.ok = false
			ret.errMsg = 'No user selected'
		end	
		
		if ret.ok
			
			sqlStr = Str.Format("WITH " + \  
					"CatMap(CatID, AttrName, AttrID) AS " + \
						"(select M.CatID, M.AttrName, CAST(SUBSTRING(M.RegionName, LEN('Attr_' + CAST(M.CatID as varchar) + '_') + 1, LEN(M.RegionName) - LEN('Attr_' + CAST(M.CatID as varchar) + '_')) as numeric) as AttrID " + \  
						"from CatRegionMap M), " + \
					"docs (LastName, FirstName,MailAddress, Title,  NodeName, startDate, CompletedDate, TaskID, RoleCode, Discipline, Name, DocDataID, DocName, releaseID, taskStatus) AS " + \
						"(select  k.LastName, k.FirstName, k.MailAddress, k.Title,  ta.NodeName, ta.Date, dc.DateCompleted, ta.TaskID, ta.RoleCode, ta.Discipline, d.Name, dDocs.DataID, dDocs.Name, tth.release_id, d.Status " + \
						"from KUAF k " + \
						"INNER JOIN KPO_EDPM_Transmittal_Audit_Recipients tr ON tr.UserID = k.ID " + \
						"INNER JOIN KPO_EDPM_Transmittal_Audit ta ON ta.ID = tr.AuditID and ta.TaskID != 0 " + \
						"INNER JOIN DTree d ON d.DataID = ta.TaskID " + \
						"INNER JOIN trans_transmittal_history tth ON tth.trans_id = ta.NodeID " + \
						"INNER JOIN DTree dDocs ON dDocs.DataID = tth.data_id " + \
						"INNER JOIN DTreeCore dc ON dc.DataID = ta.TaskID " + \
						"where k.ID = %1) ", request.userID )
			
			sqlStr +=		
					"select docs.* " + \
					",Dict3.Attr_Description as 'ProjectName' " + \
					",A3.ValLong as 'TitleEn' " + \
					",A2.ValLong as 'TitleRu' " + \
					",ISNULL(CAST((case  " + \
						"when A5.AttrType = 600 then (select Dict1.Attr_Code from KPO_Docs_Revisions Dict1 where Dict1.Attr_RecordID = A5.ValInt)  " + \
						"else A5.ValStr end) as varchar),'') + ISNULL(CAST(A6.ValInt as varchar),'') as 'RevisionNumber' " + \
					",case  " + \
						"when D.Name = 'EDPM Contractor Documents (KPO numbering)' " + \
							"then 14  " + \
							"else 7  " + \
					"end as 'ReviewPlan'  " + \
					",case  " + \
						"when docs.startDate is not NULL and docs.CompletedDate is not NULL then DATEDIFF(day, docs.startDate, docs.CompletedDate)  " + \
						"when docs.startDate is not NULL and docs.CompletedDate is NULL then DATEDIFF(day, docs.startDate, GETDATE())  " + \
					"end as 'TimeEnginReview' " + \
					"from docs docs " + \
					"inner join (select ll.ID, max(ll.VerNum) as v from LLAttrData ll group by ll.ID) mrev on docs.DocDataID = mrev.ID  " + \
					"inner join LLAttrData A on docs.DocDataID = A.ID and A.AttrID = 1 and A.VerNum = mrev.v  " + \
					"inner join DTreeCore D on D.DataID = A.DefID and D.SubType = 131 and D.Name in ('EDPM Contractor Documents (KPO numbering)','EDPM Contractor Documents (Supplier numbering)') " + \
					"left join CatMap M on D.DataID = M.CatID and M.AttrName = 'Title (English)'  " + \
					"left join LLAttrData A3 on A.ID = A3.ID and A3.DefID = D.DataID and A3.AttrID = M.AttrID and A3.VerNum = mrev.v  " + \
					"left join CatMap M2 on D.DataID = M2.CatID and M2.AttrName = 'Title (Russian)'  " + \
					"left join LLAttrData A2 on A.ID = A2.ID and A2.DefID = D.DataID and A2.AttrID = M2.AttrID and A2.VerNum = mrev.v " + \
					"left join CatMap M4 on D.DataID = M4.CatID and M4.AttrName = 'Project Name'  " + \
					"left join LLAttrData A4 on A.ID = A4.ID and A4.DefID = D.DataID and A4.AttrID = M4.AttrID and A4.VerNum = mrev.v  " + \
					"left join KPO_EDPM_ProjectNames Dict3 on Dict3.Attr_RecordID = A4.ValInt " + \
					"left join CatMap M5 on D.DataID = M5.CatID and M5.AttrName = 'Revision'  " + \
					"left join LLAttrData A5 on A.ID = A5.ID and A5.DefID = D.DataID and A5.AttrID = M5.AttrID and A5.VerNum = mrev.v  " + \
					"left join CatMap M6 on D.DataID = M6.CatID and M6.AttrName = 'Revision Number'  " + \
					"left join LLAttrData A6 on A.ID = A6.ID and A6.DefID = D.DataID and A6.AttrID = M6.AttrID and A6.VerNum = mrev.v  " + \
					" where docs.taskStatus not in (-1,-2)"

			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
		if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		end
	
		ret.data = status
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
