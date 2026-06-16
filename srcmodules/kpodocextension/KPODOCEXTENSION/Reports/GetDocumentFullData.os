package KPODOCEXTENSION::Reports

public object GetDocumentFullData inherits KPODOCEXTENSION::Reports::ReportRequestHandler
	
	override boolean fEnabled = true
	
	override function dynamic Execute(dynamic ctxIn, dynamic ctxOut, record request)
		
		object prgCtx = .PrgSession()
		assoc ret
		boolean dateFromB = true
		boolean dateToB = true
		boolean projectB = true
		string condition
		
		if !IsFeature(request, 'dateFrom') or IsUndefined(request.dateFrom) or (request.dateFrom == '')
			dateFromB = false
		end
		
		if !IsFeature(request, 'dateTo') or IsUndefined(request.dateTo) or (request.dateTo == '')
			dateToB = false
		end
		
		if !IsFeature(request, 'projectDictVal') or IsUndefined(request.projectDictVal) or (request.projectDictVal == '') 
			projectB = false
		end	
		
		if (dateFromB && !dateToB) || (!dateFromB && dateToB)
			ret.ok = false
			ret.errMsg = 'Plese specify both Dates'
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret)) 
		elseif !(dateFromB && dateToB) && !projectB
			ret.ok = false
			ret.errMsg = 'Plese specify both Dates or Project'
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
		end
		
		date dateFrom
		if dateFromB
			dateFrom = Date.StringToDate(request.dateFrom, "%d-%m-%Y")
			If IsUndefined(dateFrom)
				ret.ok = false
				ret.errMsg = 'Invalid parameter format'
				return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
			end
			dateFrom = Date.Date(dateFrom)
		end
		
		date dateTo 
		if dateToB
			dateTo = Date.StringToDate(request.dateTo, "%d-%m-%Y")
			If IsUndefined(dateTo)
				ret.ok = false
				ret.errMsg = 'Invalid parameter format'
				return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
			end
			dateTo = Date.Date(dateTo)
		end 
		
		if dateTo && dateFrom && projectB 
			condition = "DT.CreateDate between :A1 and :A2 and D.PROJECT_NAME = :A3 " 
		elseif projectB 
		    condition = "D.PROJECT_NAME = :A1 "
		else
			condition = "DT.CreateDate between :A1 and :A2 "
		end
		
		string query = Str.Format( \ 
			"select distinct" + \
			"	D.OWNERID, " + \
			"	D.PARENTID, " + \
			"	D.DATAID, " + \
			"	D.MAJOR, " + \
			"	D.MINOR, " + \
			"	D.EQUIPMENT_S, " + \
			"	D.CON, " + \
			"	D.COMMENTS, " + \
			"	DICT1.Attr_Status as DOCUMENT_STATUS, " + \
			"	DICT2.Attr_Purpose as PURPOSE, " + \
			"	D.REVISION, " + \
			"	D.AUTHOR, " + \
			"	D.EXISTS_IN_ARCHIVE, " + \
			"	DICT3.Attr_Code as CATEGORY_CODE, " + \
			"	DICT3.Attr_Description as CATEGORY_CODE_DESCRIPTION, " + \
			"	D.RTV_DATE, " + \
			"	DICT4.Attr_Code as DOCUMENT_CLASS, " + \
			"	DICT4.Attr_Description as DOCUMENT_CLASS_DESCRIPTION, " + \
			"	DICT5.Attr_Description as PROJECT_NAME, " + \
			"	D.WORK_PACK, " + \
			"	DICT6.Attr_Code as PO_NUMBER, " + \
			"	DICT6x.Attr_Description as PO_NUMBER_CONTRACTOR, " + \
			"	DICT6.Attr_Criticality as PO_NUMBER_CRITICALITY, " + \
			"	D.SEQUENCE_NUMBER, " + \
			"	DICT7.Attr_Description as SUPPLIER_NAME, " + \
			"	D.SUPPLIER_DOCUMENT_NUMBER, " + \
			"	D.SUPPLIER_REVISION_NUMBER, " + \
			"	DICT8.Attr_Code as AREA_CODE, " + \
			"	DICT8.Attr_Description as AREA_CODE_DESCRIPTION, " + \
			"	DICT9.Attr_Code as AREA_LOCATION, " + \
			"	DICT9.Attr_Description as AREA_LOCATION_DESCRIPTION, " + \
			"	DICT10.Attr_Code as LOCATOR_CODE, " + \
			"	DICT10.Attr_Description as LOCATOR_CODE_DESCRIPTION, " + \
			"	DICT11.Attr_Code as DOCUMENT_TYPE, " + \
			"	DICT11.Attr_Description as DOCUMENT_TYPE_DESCRIPTION, " + \
			"	DICT12.Attr_Code as LANGUAGE, " + \
			"	DICT12.Attr_Language as LANGUAGE_DESCRIPTION, " + \
			"	D.SUB_DRAWING, " + \
			"	DICT13.Attr_Code as ISSUE_REASON, " + \
			"	DICT13.Attr_Description as ISSUE_REASON_DESCRIPTION, " + \
			"	D.DOCUMENT_CODE, " + \
			"	D.ISSUE_DATE_PLAN, " + \
			"	D.ISSUE_DATE_FACT, " + \
			"	D.REVISION_REVIEW_DATE, " + \
			"	D.SIGN_DATE, " + \
			"	DICT14.Attr_Code as RETURN_CODE, " + \
			"	DICT14.Attr_Description as RETURN_CODE_DESCRIPTION, " + \
			"	D.SUPERSEDING, " + \
			"	D.SUPERSEDED_BY, " + \
			"	D.LOCATION, " + \
			"	D.COMPLETE_NUMBER, " + \
			"	D.WBS, " + \
			"	D.TITLE_RUSSIAN, " + \
			"	D.TITLE_ENGLISH, " + \
			"	THI.sendtime as VDR_SEND_DATE, " + \
			"	THI.due_date as VDR_DUE_DATE, " + \
			"	THI.trans_name as VDR_TRANS_NAME, " + \
			"	THO.sendtime as RTV_SEND_DATE, " + \
			"	THO.trans_name as RTV_TRANS_NAME, " + \
			"	(select count(*) from trans_recip_response C where (select SUBSTRING(Name, 1, CHARINDEX('_', Name, 1) - 1) from DTreeCore where DataID = C.document_id) = CAST(D.OWNERID AS nvarchar) and C.trans_id = THI.trans_id) as COMMENTS_COUNT, " +
			"	T.DataID as TASK_ID, " + \
			"	T.Name as TASK_NAME, " + \
			"	T.DateAssigned as TASK_DATE_ASSIGNED, " + \
			"	T.DateDue as TASK_DUE_DATE, " + \
			"	T.DateStarted as TASK_DATE_STARTED, " + \
			"	T.DateCompleted as TASK_DATE_COMPLETED, " + \
			"	case T.Status " + \
			"		when 0 then 'Pending' " + \
			"		when 1 then 'In Process' " + \
			"		when 2 then 'Issue' " + \
			"		when 3 then 'On Hold' " + \
			"		when -1 then 'Completed' " + \
			"		when -2 then 'Cancelled' " + \
			"	end as TASK_STATUS, " + \
			"	T.ExtendedData as TASK_EXTENDED_DATA " + \
			"from EDPM_ATTRS_CON1 D " + \
			"inner join DTreeCore DT on D.DATAID = DT.ParentID " + \
			"left join trans_transmittal_history THI on THI.release_id = D.PARENTID and THI.trans_name like 'VDRECM-%' " + \
			"left join trans_transmittal_history THO on THO.release_id = D.PARENTID and THO.trans_name like 'RTVECM-%' " + \
			"left join DTreeCore TL on TL.ParentID = THI.trans_id and TL.SubType = 204 " + \
			"left join DTreeCore T on T.ParentID = -TL.DataID " + \ 
			"left join KPO_Engineering_Statuses DICT1 on D.DOCUMENT_STATUS = DICT1.Attr_RecordID " + \
			"left join KPO_Engineering_Purposes DICT2 on D.PURPOSE = DICT2.Attr_RecordID " + \
			"left join KPO_Engineering_CategoryCodes DICT3 on D.CATEGORY_CODE = DICT3.Attr_RecordID " + \
			"left join KPO_EDPM_DocumentClasses DICT4 on D.DOCUMENT_CLASS = DICT4.Attr_RecordID " + \
			"left join KPO_EDPM_ProjectNames DICT5 on D.PROJECT_NAME = DICT5.Attr_RecordID " + \
			"left join KPO_EDPM_PurchaseOrders DICT6 on D.PO_NUMBER = DICT6.Attr_RecordID " + \
			"left join KPO_EDPM_SupplierNames DICT6x on DICT6.Attr_Description = DICT6x.Attr_RecordID " + \
			"left join KPO_EDPM_SupplierNames DICT7 on D.SUPPLIER_NAME = DICT7.Attr_RecordID " + \
			"left join KPO_Engineering_AreaCodes DICT8 on D.AREA_CODE = DICT8.Attr_RecordID " + \
			"left join KPO_Engineering_AreaLocations DICT9 on D.AREA_LOCATION = DICT9.Attr_RecordID " + \
			"left join KPO_Engineering_AreaLocations DICT10 on D.LOCATOR_CODE = DICT10.Attr_RecordID " + \
			"left join KPO_Engineering_DocumentTypes DICT11 on D.DOCUMENT_TYPE = DICT11.Attr_RecordID " + \
			"left join KPO_Languages DICT12 on D.LANGUAGE = DICT12.Attr_RecordID " + \
			"left join KPO_EDPM_IssueReasons DICT13 on D.ISSUE_REASON = DICT13.Attr_RecordID " + \
			"left join KPO_EDPM_ReturnCodes DICT14 on D.RETURN_CODE = DICT14.Attr_RecordID " + \
			"where " + condition + \
			"order by D.OWNERID, D.MAJOR, D.MINOR"
		)	
		
		dynamic dbr  
		if dateTo && dateFrom && projectB 
			dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query, dateFrom, dateTo, request.projectDictVal) 
		elseif projectB 
		    dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query, request.projectDictVal)
		else
			dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query, dateFrom, dateTo)
		end
		 
		if IsError(dbr)
			ret.ok = false
			ret.errMsg = 'SQL Error: ' + query
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
		end
		
		ret.ok = true
		ret.data = dbr
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
	
end
