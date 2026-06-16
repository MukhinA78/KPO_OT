package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object getRepDataDocumentsData inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request ) 
		
		Object		prgCtx		 = .PrgSession()
		Assoc 		ret, extData
		String 		sqlStr
		Dynamic 	status
		RecArray	docs
		Record		r
		Integer		i
		List		names
			
		ret.ok = true 
		
		if !IsFeature(request, 'projectDictVal')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
		end		
		
		if ret.ok
			/*sqlStr = "select " + \ 
						"A1.COMPLETE_NUMBER, " + \ 
						"A1.REVISION, " + \  
						"A1.SUPPLIER_DOCUMENT_NUMBER, " + \ 
						"A1.TITLE_ENGLISH, " + \ 
						"A1.TITLE_RUSSIAN, " + \ 
						"D1.CreateDate, " + \ 
						"A1.ISSUE_DATE_PLAN, " + \ 
						"A1.ISSUE_DATE_FACT, " + \ 
						"THI.trans_name as VDR_NUMBER, " + \ 
						"THI.sendtime as VDR_DATE, " + \ 
						"THI.trans_id, " + \ 
						"case T.Status " + \  
							"when 0 then 'Pending' " + \  
							"when 1 then 'In Process' " + \  
							"when 2 then 'Issue' " + \  
							"when 3 then 'On Hold' " + \  
							"when -1 then 'Completed' " + \  
							"when -2 then 'Cancelled' " + \  
						"end as STATUS_OF_REVIEW, " + \ 
						"case T.Status " + \ 
							"when -1 then 0 " + \ 
							"else DATEDIFF(d, GETDATE(), T.DateDue) " + \  
						"end as DAYS_OF_REVIEW_OWERDUE, " + \ 
						"A1.RETURN_CODE, " + \ 
						"THO.trans_name as RTV_NUMBER, " + \ 
						"THO.sendtime as RTV_DATE, " + \ 
						"T.ExtendedData as TASK_EXTENDED_DATA " + \ 
					"from EDPM_ATTRS_CON1 A1 " + \ 
					"inner join (select MAX(DATAID) as DATAID, MAX(REVISION) as REVISION, COMPLETE_NUMBER from EDPM_ATTRS_CON1 where PROJECT_NAME = " + request.projectDictVal + " group by COMPLETE_NUMBER) as S1 on S1.DATAID = A1.DATAID " + \ 
					"inner join DTreeCore D1 on D1.DataID = A1.DATAID " + \ 
					"left join trans_transmittal_history THI on THI.release_id = A1.PARENTID and THI.trans_name like 'VDRECM-%' " + \ 
					"left join trans_transmittal_history THO on THO.release_id = A1.PARENTID and THO.trans_name like 'RTVECM-%' " + \ 
					"left join DTreeCore TL on TL.ParentID = THI.trans_id and TL.SubType = 204 " + \ 
					"left join DTreeCore T on T.ParentID = -TL.DataID  and (T.ExtendedData like '%''RoleKey''=''A''%' or T.ExtendedData is null)"*/
			
			sqlStr = "select " + \ 
						"A1.CompleteNumber, " + \ 
						"A1.PONumber, " + \
						"A1.CON, " + \
						"A1.Revision, " + \  
						"A1.SupplierNumber, " + \  
						"A1.TitleEng, " + \  
						"A1.TitleRus, " + \ 
						"D1.CreateDate, " + \  
						"A1.IssueDatePlan, " + \  
						"A1.IssueDateFact, " + \  
						"THI.trans_name as VDR_NUMBER, " + \  
						"THI.sendtime as VDR_DATE, " + \  
						"THI.trans_id, " + \  
						"case T.Status " + \  
							"when 0 then 'Pending' " + \  
							"when 1 then 'In Process' " + \  
							"when 2 then 'Issue' " + \  
							"when 3 then 'On Hold' " + \  
							"when -1 then 'Completed' " + \  
							"when -2 then 'Cancelled' " + \  
						"end as STATUS_OF_REVIEW, " + \  
						"case T.Status " + \   
							"when -1 then 0 " + \  
							"else -DATEDIFF(d, GETDATE(), T.DateDue) " + \
						"end as DAYS_OF_REVIEW_OWERDUE, " + \  
						"RC.Attr_Code as ReturnCode, " + \  
						"THO.trans_name as RTV_NUMBER, " + \
						"THO.sendtime as RTV_DATE, " + \ 
						"T.ExtendedData as TASK_EXTENDED_DATA " + \  
					"from EDPMSupplierVendorDocuments A1 " + \  
					"left join DTreeCore D1 on D1.DataID = A1.DataID " + \ 
					"left join DTreeCore D2 on D2.Name = A1.Revision and D2.ParentID = -D1.DataID " + \ 
					"left join trans_transmittal_history THI on THI.release_id = D2.DataID and THI.trans_name like 'VDRECM-%' " + \  
					"left join trans_transmittal_history THO on THO.release_id = D2.DataID and THO.trans_name like 'RTVECM-%' " + \  
					"left join DTreeCore TL on TL.ParentID = THI.trans_id and TL.SubType = 204 " + \ 
					"left join DTreeCore T on T.ParentID = -TL.DataID  and (T.ExtendedData like '%''RoleKey''=''A''%' or T.ExtendedData is null) " + \ 
					"left join KPO_EDPM_ReturnCodes RC on RC.Attr_RecordID = A1.ReturnCode " + \
					"where A1.ProjectName = " + request.projectDictVal
					
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		end
		
		if ret.ok
			docs = status
			RecArray.AddField(docs, "RESPONSIBLE_PERSON")
			RecArray.AddField(docs, "DISCIPLINE")
			for r in docs
				if IsDefined(r.TASK_EXTENDED_DATA) 
					extData = Str.StringToValue(r.TASK_EXTENDED_DATA)
					names = {}
					for i = 1 to Length(extData.Discipline.llusers)
						names = List.SetAdd(names, extData.Discipline.llusers[i].FirstName + ' ' + extData.Discipline.llusers[i].LastName)
					end
					r.RESPONSIBLE_PERSON = Str.Join(names, ', ')
					r.DISCIPLINE = extData.Discipline.Discipline
				end
			end
		end
		
		ret.data = docs
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
