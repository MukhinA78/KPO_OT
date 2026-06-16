package KPODDM::Utils

public Object DDMUtils inherits KPODDM::KPODDMRoot
	//TODO add data checks
	//TODO add Rights Checks by matrix/document status

	//DDM
	/* Create DDM input
	 Assoc data = Assoc{
	 *	'ProjectID',
	 * 	'ContractorID',
	 * 	'ContractID'
	 *}
	 */
	function Assoc CreateDDM(Object prgCtx, Assoc data)
		// Check project, contractor and contract exists
		Dynamic result = $KPODDM.SQLUtils.recordsExists(prgCtx, "KPO_EDPM_ProjectNames", data.ProjectID)
		if !result.ok
			return result
		end
		if !result.value
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Project", result.missingValues})
		end
		result = $KPODDM.SQLUtils.recordsExists(prgCtx, "KPO_EDPM_SupplierNames", data.ContractorID)
		if !result.ok
			return result
		end
		if !result.value
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Contractor", result.missingValues})
		end
		result = $KPODDM.SQLUtils.recordsExists(prgCtx, "KPO_EDPM_PurchaseOrders", data.ContractID)
		if !result.ok
			return result
		end
		if !result.value
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Contract", result.missingValues})
		end
		
		result = .CheckMatrixExistsByData(prgCtx, data)
		if !result.ok
			return result
		end
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err("Failed to start DB transaction")
		end
		
		String sqlStr = 	'Insert INTO KPO_DDM_Matrix(ProjectID, ContractorID, ContractID, Date, Status, AuthorID) ' +
							'VALUES(:A1, :A2, :A3, :A4, :A5, :A6); Select SCOPE_IDENTITY() as ID; '
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, data.ProjectID, data.ContractorID, data.ContractID, Date.Now(), 1, prgCtx.fUserID)
		if (isError(result))
			prgCtx.fDbConnect.EndTrans(false)
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.CreateDDM.Insert", Error.ErrorToString(result)})
		end
		Integer recID = undefined //new matrix id
		if ( Length(result) > 1 && isDefined(result[2]) && Length(result[2]) > 0 && isFeature(result[2][1], 'ID') && isDefined(result[2][1].ID) )
			recID = result[2][1].ID
		else
			sqlStr = 'Select @@IDENTITY AS ID'
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if ( !isError(result) && Length(result) > 0 && IsDefined(result[1].ID))
				recID = result[1].ID
			end
		end

		$KPODDM.AuditUtils.Audit(prgCtx, 1, recID, 'Create', undefined, undefined, data, data.ProjectID)
		
		if ( isDefined(recID) )
			result = .UpdateDDM(prgCtx, recID, data, false)
			if (!result.ok)
				prgCtx.fDbConnect.EndTrans(false)
				return result
			end
		end
		
		prgCtx.fDbConnect.EndTrans(true)
		return $KPODDM.ok(recID)
	end
	
	function Assoc DeleteDDM(Object prgCtx, Integer DDMID)
		Dynamic res = .CheckMatrixExistsByID(prgCtx, DDMID)
		if !res.ok
			return res
		end
		Assoc data = res.value
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err("Failed to start DB transaction")
		end
		
		$KPODDM.AuditUtils.Audit(prgCtx, 1, DDMID, 'Delete', undefined, data)
		
		String sqlStr  = 'delete from KPO_DDM_Matrix where ID = :A1'
		res = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDMID)
		if (isError(res))
			prgCtx.fDbConnect.EndTrans(false)
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.DeleteDDM.Delete", Error.ErrorToString(res)})
		end
		
		//delete documents
		res = .DeleteDDMDocuments(prgCtx, DDMID, {}, true)
		if !res.ok
			prgCtx.fDbConnect.EndTrans(false)
			return res
		end
		
		return $KPODDM.ok(prgCtx.fDbConnect.EndTrans(true))
	end
	
	/*
	 * Assoc data = Assoc{
	 * 	'documents': List{},
	 *	'ProjectID',
	 * 	'ContractorID',
	 * 	'ContractID',
	 * 	'StatusID'
	 * }
	 */
	function Assoc UpdateDDM(Object prgCtx, Integer DDMID, Assoc data, Boolean updateMatrix = true)
		// Check DDM, project, contractor and contract exists
		Dynamic result = .CheckMatrixExistsByID(prgCtx, DDMID)
		if (!result.ok)
			return result
		end
		//TODO get matrix old data if updateMatrix == true
		result = $KPODDM.SQLUtils.recordsExists(prgCtx, "KPO_EDPM_ProjectNames", data.ProjectID)
		if !result.ok
			return result
		end
		if !result.value
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Project", result.missingValues})
		end
		result = $KPODDM.SQLUtils.recordsExists(prgCtx, "KPO_EDPM_SupplierNames", data.ContractorID)
		if !result.ok
			return result
		end
		if !result.value
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Contractor", result.missingValues})
		end
		result = $KPODDM.SQLUtils.recordsExists(prgCtx, "KPO_EDPM_PurchaseOrders", data.ContractID)
		if !result.ok
			return result
		end
		if !result.value
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Contract", result.missingValues})
		end
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err("Failed to start DB transaction")
		end
		
		String sqlStr = 'Update KPO_DDM_Matrix set ProjectID = :A1, ContractorID = :A2, ContractID = :A3, Status = :A4, UpdateDate = :A5 where ID = :A6'
		if ( updateMatrix )
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, data.ProjectID, data.ContractorID, data.ContractID, data.StatusID, Date.Now(), DDMID)
			if (isError(result))
				prgCtx.fDbConnect.EndTrans(false)
				return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.UpdateDDM.Update", Error.ErrorToString(result)})
			end
		end

		if ( isFeature(data, 'documents') && isDefined(data.documents) && Length(data.documents) > 0 )
			// TODO ValidateDocuments(prgCtx, documents, DDMID) 
			Dynamic rec 
			for rec in data.documents
				//check validate result  if rec.error == true don't update or create document
				if ( isFeature(rec, 'ID') && isDefined(rec.ID))
					result = .UpdateDDMDocument(prgCtx, rec.ID, rec)
					if (!result.ok)
						prgCtx.fDbConnect.EndTrans(false)
						return result
					end
				else
					result = .CreateDDMDocument(prgCtx, DDMID, rec)
					if (!result.ok)
						prgCtx.fDbConnect.EndTrans(false)
						return result
					end
				end
			end
		end
		
		prgCtx.fDbConnect.EndTrans(true)
		// TODO if at least 1 document is failed - set warning and return rows with errors
		return $KPODDM.ok()
	end
	
	String GetDDMDataQuery = `
		Select
			M.ID AS DDMID,
			M.ProjectID, P.Attr_Code AS ProjectCode, P.Attr_Description AS ProjectName,
			M.ContractorID, Cs.Attr_Code AS ContractorCode, Cs.Attr_Description AS ContractorName,
			M.ContractID, C.Attr_Code AS ContractCode, C.Attr_Description AS ContractName,
			M.Date, M.UpdateDate, M.AuthorID, K.Name AS AuthorName,
			M.Status AS StatusID, MS.Attr_Code as Status, MS.Attr_Description AS StatusDescription
			%1
		From KPO_DDM_Matrix AS M
		Join KPO_EDPM_ProjectNames AS P on  P.Attr_RecordID = M.ProjectID
		Join KPO_EDPM_SupplierNames AS Cs on Cs.Attr_RecordID  = M.ContractorID
		Join KPO_EDPM_PurchaseOrders AS C on C.Attr_RecordID = M.ContractID
		Join KUAF AS K on K.ID = M.AuthorID
		Join KPO_DDM_MatrixStatuses AS MS on M.Status = MS.Attr_RecordID
	`
	
	String GetDDMDataHasRunningWfPartQuery = `
		case
			when exists (
				select 1
				from KPO_DDM_WFData WFD
				join WWork WW on WW.Work_WorkID = WFD.WFID
				where WFD.DDMID = M.ID
				  and WW.Work_Status in (1, 2) -- WAPI.WORK_STATUS_SUSPENDED, WAPI.WORK_STATUS_EXECUTING
			) then 1
			else 0
		end as HasRunningWf
	`
	
	/* filters = Assoc{
	 * 		'ProjectID',
	 * 		'ContractorID',
	 * 		'ContractID',
	 * 		'Status',
	 * 		'AuthorID',
	 * 		'Date' : Assoc{
	 * 			'from',
	 * 			'to'
	 * 		}
	 * }
	 * pagination = Assoc{
	 *  	'pageNumber',
	 * 		'pageSize'
	 * }
	 */
	function GetDDMList(Object prgCtx, Assoc filters = undefined, Assoc pagination = undefined, boolean getHasRunningWf = false)
		String mainQuery = .GetDDMDataQuery
		
		if getHasRunningWf
			mainQuery = Str.Format(mainQuery, ',' + .GetDDMDataHasRunningWfPartQuery)
		else
			mainQuery = Str.Format(mainQuery, '')
		end
		
		List filtersData
		if $KPODDM.isNotEmpty(filters)
			mainQuery = mainQuery + ' Where 1=1 '
			if $KPODDM.isNotEmpty(filters, 'ProjectID')
				mainQuery += ' and M.ProjectID = :A1 '
				filtersData = {@filtersData, filters.ProjectID}
			end
			if $KPODDM.isNotEmpty(filters, 'ContractorID')
				mainQuery += ' and M.ContractorID = :A2 '
				filtersData = {@filtersData, filters.ContractorID}
			end
			if $KPODDM.isNotEmpty(filters, 'ContractID')
				mainQuery += ' and M.ContractID = :A3 '
				filtersData = {@filtersData, filters.ContractID}
			end
			if $KPODDM.isNotEmpty(filters, 'AuthorID')
				mainQuery += ' and M.AuthorID = :A4 '
				filtersData = {@filtersData, filters.AuthorID}
			end
			if $KPODDM.isNotEmpty(filters, 'Status')
				mainQuery += ' and M.Status = :A5 '
				filtersData = {@filtersData, filters.Status}
			end
			if $KPODDM.isNotEmpty(filters, 'Date')
				if $KPODDM.isNotEmpty(filters.Date, 'from')
					mainQuery += ' and M.Date > :A6 '
					filtersData = {@filtersData, filters.Date.from}
				end
				if $KPODDM.isNotEmpty(filters.Date, 'to')
					mainQuery += ' and M.Date < :A7 '
					filtersData = {@filtersData, filters.Date.('to')}
				end
			end
		end
		
		string query = mainQuery + ' Order by M.ID'
		boolean usePaging
		if $KPODDM.isNotEmpty(pagination)
			usePaging = true
			query = $KPODDM.SQLUtils.getPagingClause(query, pagination.pageSize, pagination.pageNumber)
		end
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, filtersData)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.GetDDMList.Select", res.errMsg})
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err([KPODDM_ERROR.EntityNotFound], {"DDM"})
		end
		
		List DDMList = {}
		Dynamic rec
		for rec in res.value
			DDMList = {@DDMList, Assoc.FromRecord(rec)}
		end
		assoc retVal = $KPODDM.ok(assoc{'data': DDMList})
		
		if usePaging
			String totalQuery = $KPODDM.SQLUtils.getTotalClause(mainQuery)
			res = $KPODDM.SQLUtils.execSQL(prgCtx, totalQuery, false, filtersData)
			if !res.ok
				return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.GetDDMList.Paging", res.errMsg})
			end
			
			retVal.value.totalCount = res.value[1].cnt
			retVal.value.pageNumber = pagination.pageNumber
			retVal.value.pageSize = pagination.pageSize
		else
			retVal.value.totalCount = Length(retVal.value.data)
		end
		
		return retVal
	end
	
	/* dataDDM = Assoc{
	 * 		'projectName',
	 * 		'contractorName',
	 * 		'contractNumber',
	 * 		'ProjectID',
	 * 		'ContractorID',
	 * 		'ContractID'
	 * }
	 */
	function Assoc GetDDMData(Object prgCtx, Integer DDMID, Boolean needDocs = false, Assoc dataDDM = Undefined, Boolean getHasRunningWf = false)
		if $KPODDM.isEmpty(DDMID) && $KPODDM.isEmpty(dataDDM)
			return $KPODDM.err([KPODDM_ERROR.RequiredOneOfFields], {"DDMID, dataDDM"})
		end
		
		String sqlStr = .GetDDMDataQuery
		
		if getHasRunningWf
			sqlStr = Str.Format(sqlStr, ',' + .GetDDMDataHasRunningWfPartQuery)
		else
			sqlStr = Str.Format(sqlStr, '')
		end
		
		Dynamic result
		if $KPODDM.isEmpty(dataDDM)
			sqlStr += 'where M.ID = :A1 '
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDMID)
		else
			list params
			sqlStr += 'where 1=1 '
			
			// codes/names
			if $KPODDM.isNotEmpty(dataDDM, 'projectName')
				sqlStr += 'and P.Attr_Description = :A1 '
				params = {@params, dataDDM.projectName}
			end
			if $KPODDM.isNotEmpty(dataDDM, 'contractorName')
				sqlStr += 'and Cs.Attr_Description = :A2 '
				params = {@params, dataDDM.contractorName}
			end
			if $KPODDM.isNotEmpty(dataDDM, 'contractNumber')
				sqlStr += 'and C.Attr_Code = :A3 '
				params = {@params, dataDDM.contractNumber}
			end
			
			// ids
			if $KPODDM.isNotEmpty(dataDDM, 'ProjectID')
				sqlStr += 'and M.ProjectID = :A4 '
				params = {@params, dataDDM.ProjectID}
			end
			if $KPODDM.isNotEmpty(dataDDM, 'ContractorID')
				sqlStr += 'and M.ContractorID = :A5 '
				params = {@params, dataDDM.ContractorID}
			end
			if $KPODDM.isNotEmpty(dataDDM, 'ContractID')
				sqlStr += 'and M.ContractID = :A6 '
				params = {@params, dataDDM.ContractID}
			end
			
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, params)
		end
		if isError(result)
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.GetDDMData.Select", Error.ErrorToString(result)})
		end
		if $KPODDM.isEmpty(result)
			return $KPODDM.err([KPODDM_ERROR.EntityNotFound], {"DDM"})
		end
		assoc res = Assoc.FromRecord(result[1])
		
		if $KPODDM.isEmpty(DDMID)
			DDMID = res.DDMID
		end
		if needDocs
			result = .GetDDMDocuments(prgCtx, DDMID)
			if !result.ok
				return result
			end
			res.documents = result.value
		end
		
		result = $KPODDM.DisciplinesExtendedUtils.GetDisciplinesForDDM(prgCtx, DDMID)
		if !result.ok
			return result
		end
		res.disciplines = result.value
		
		return $KPODDM.ok(res)
	end
	
	function Assoc GetDDMRawData(Object prgCtx, Integer DDMID, assoc dataDDM = undefined)
		if $KPODDM.isEmpty(DDMID) && $KPODDM.isEmpty(dataDDM)
			return $KPODDM.err([KPODDM_ERROR.RequiredOneOfFields], {"DDMID, dataDDM"})
		end

		String query = 'Select * from KPO_DDM_Matrix '
		list params
		if $KPODDM.isEmpty(dataDDM)
			query += 'where ID = :A1'
			params = {ddmID}
		else
			query += 'where 1=1 '
			// ids
			if $KPODDM.isNotEmpty(dataDDM, 'ProjectID')
				query += 'and ProjectID = :A4 '
				params = {@params, dataDDM.ProjectID}
			end
			if $KPODDM.isNotEmpty(dataDDM, 'ContractorID')
				query += 'and ContractorID = :A5 '
				params = {@params, dataDDM.ContractorID}
			end
			if $KPODDM.isNotEmpty(dataDDM, 'ContractID')
				query += 'and ContractID = :A6 '
				params = {@params, dataDDM.ContractID}
			end
		end
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.GetDDMRawData.Select", res.errMsg})
		end
		return $KPODDM.isEmpty(res.value) ? $KPODDM.ok(assoc{}) : $KPODDM.ok(Assoc.FromRecord(res.value[1]))
	end
	
	// TODO - not in use
	function Assoc GetDDMWDocuments(Object prgCtx, Integer DDMID)
		return .GetDDMData(prgCtx, DDMID, true)
	end
	
	function Assoc CheckMatrixExistsByID(Object prgCtx, Integer ID)
		String sqlStr = 'Select ID, ProjectID, ContractorID, ContractID, Status, Date, AuthorID  from KPO_DDM_Matrix where ID = :A1'
		Dynamic result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.CheckMatrixExistsByID.Select", Error.ErrorToString(result)})
		end
		if ( Length(result) < 1)
			return $KPODDM.err([KPODDM_ERROR.EntityNotFound], {"DDM"})
		end
		return $KPODDM.ok(Assoc.FromRecord(result[1]))
	end
	
	function Assoc CheckMatrixExistsByData(Object prgCtx, Assoc data)
		String sqlStr = 'select ID from KPO_DDM_Matrix where ProjectID = :A1 and ContractorID = :A2 and ContractID = :A3'
		list params = {data.ProjectID, data.ContractorID, data.ContractID}
		Dynamic result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, params)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.CheckMatrixExistsByData.Select", Error.ErrorToString(result)})
		end
		if $KPODDM.isEmpty(result)
			return $KPODDM.ok()
		end
		String ids = Str.ReplaceAll(Str.String(RecArray.ColumnToList(result, "ID")), "G", "") // TODO replace by convert to integer function
		return $KPODDM.err([KPODDM_ERROR.DDMAlreadyExistsByData], {ids})
	end
	
	function Assoc UpdateMatrixStatus(Object prgCtx, Integer DDMID, Integer StatusId, String StatusCode = undefined)
		if $KPODDM.isEmpty(StatusId) && $KPODDM.isEmpty(StatusCode)
			return $KPODDM.err([KPODDM_ERROR.RequiredOneOfFields], {"StatusId, StatusCode"})
		end
		
		assoc res = .CheckMatrixExistsByID(prgCtx, DDMID)
		if !res.ok
			return res
		end
		Assoc data = res.value
		
		string query
		list params
		if $KPODDM.isNotEmpty(StatusId)
			query = 'Select Attr_RecordID as StatusId from KPO_DDM_MatrixStatuses where Attr_RecordID = :A1'
			params = {StatusId}
		else
			query = 'Select Attr_RecordID as StatusId from KPO_DDM_MatrixStatuses where Attr_Code = :A1'
			params = {StatusCode}
		end
		
		res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.UpdateMatrixStatus.Select", res.errMsg})
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Matrix status", params[1]})
		end
		Integer status = res.value[1].StatusId
		
		query = 'Update KPO_DDM_Matrix Set Status = :A1 where ID = :A2'
		params = {status, DDMID}
		res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.UpdateMatrixStatus.Update", res.errMsg})
		end
		
		$KPODDM.AuditUtils.Audit(prgCtx, 1, DDMID, 'Change attribute', 'Status', data.Status, status)
		
		return $KPODDM.ok()
	end
	
	//DDMDocuments
	private function Assoc CheckDDMDocumentNumberDuplicate(Object prgCtx, Integer DDMID, String DocumentNumber, Integer ExcludeDocumentID = undefined)
		if $KPODDM.isEmpty(DocumentNumber)
			return $KPODDM.ok(false)
		end
		
		String query = 	'Select ID ' +
						'from KPO_DDM_Documents ' +
						'where DDMID = :A1 ' +
							'and DocumentNumber = :A2 '
		list params = {DDMID, DocumentNumber}
		
		if $KPODDM.isNotEmpty(ExcludeDocumentID)
			query += 'and ID <> :A3 '
			params = {@params, ExcludeDocumentID}
		end
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.CheckDDMDocumentNumberDuplicate.Select", res.errMsg})
		end
		if $KPODDM.isNotEmpty(res.value)
			return $KPODDM.err([KPODDM_ERROR.DocumentNumberAlreadyExistsInDDM], {DocumentNumber, DDMID})
		end
		
		return $KPODDM.ok(false)
	end
	
	private function Assoc CheckDDMDocumentNumbersDuplicate(Object prgCtx, Integer DDMID, List documents)
		list usedDocumentNumbers
		
		Dynamic rec
		for rec in documents
			if $KPODDM.isEmpty(rec.DocumentNumber)
				continue
			end
			
			String documentNumber = $KPODDM.isString(rec.DocumentNumber) ? rec.DocumentNumber : Str.String(rec.DocumentNumber)
			if documentNumber in usedDocumentNumbers > 0
				return $KPODDM.err([KPODDM_ERROR.DuplicateDocumentNumberInInputData], {documentNumber})
			end
			usedDocumentNumbers = {@usedDocumentNumbers, documentNumber}
			
			Assoc res = .CheckDDMDocumentNumberDuplicate(prgCtx, DDMID, documentNumber)
			if !res.ok
				return res
			end
		end
		
		return $KPODDM.ok()
	end

	/*
	 * List = {
	 * 		Assoc{
	 * 			'DocumentNumber', 
	 * 			'Title', 
	 * 			'KPODocumentNumber', 
	 * 			'Discipline', 
	 * 			'BookSequenceNumber', 
	 * 			'ParentBookDocNum', 
	 * 			'DocumentStatus'
	 * 			'disciplines': List {}
	 * 		}
	 * }
	 */
	function Assoc CreateDDMDocuments(Object prgCtx, Integer DDMID, List documents)
		assoc res = .CheckMatrixExistsByID(prgCtx, DDMID)
		if !res.ok
			return res
		end
		
		if $KPODDM.isEmpty(documents)
			return $KPODDM.ok({})
		end
		
		res = .CheckDDMDocumentNumbersDuplicate(prgCtx, DDMID, documents)
		if !res.ok
			return res
		end
		res = .CheckDDMDocumentsDataRefs(prgCtx, documents)
		if !res.ok
			return res
		end
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err("Failed to start DB transaction")
		end
		
		List documentIDs = {}
		Dynamic rec
		
		for rec in documents
			res = .CreateSingleDDMDocument(prgCtx, DDMID, rec)
			if !res.ok
				prgCtx.fDbConnect.EndTrans(false)
				return res
			end
			
			documentIDs = {@documentIDs, res.value}
			 
			res = .SaveDDMDocumentDisciplines(prgCtx, res.value, rec)
			if !res.ok
				prgCtx.fDbConnect.EndTrans(false)
				return res
			end
		end
		
		prgCtx.fDbConnect.EndTrans(true)
		
		List data
		integer documentID
		for documentID in documentIDs
			data = {@data, Assoc{'DocumentID' : documentID}}
		end
		
		return $KPODDM.ok(data)
	end
	
	function Assoc CreateDDMDocument(Object prgCtx, Integer DDMID, Assoc data)
		assoc res = .CreateDDMDocuments(prgCtx, DDMID, {data})
		if !res.ok
			return res
		end
		
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err([KPODDM_ERROR.InsertedEntityIDReadFailed], {"DDM document"})
		end
		
		return $KPODDM.ok(res.value[1])
	end
	
	private function Assoc CreateSingleDDMDocument(Object prgCtx, Integer DDMID, Assoc data)
		String query = 'Insert into KPO_DDM_Documents ' +
						'	(DDMID, DocumentNumber, Title, KPODocumentNumber, Discipline, BookSequenceNumber, ParentBookDocNum, DocumentStatus, DocMetaData) ' +
						'Values (:A1, :A2, :A3, :A4, :A5, :A6, :A7, :A8, :A9); ' +
						'Select SCOPE_IDENTITY() as ID;'
		list params = {DDMID, data.DocumentNumber, data.Title, data.KPODocumentNumber, data.Discipline,
						data.BookSequenceNumber, data.ParentBookDocNum, data.DocumentStatus, data.DocMetaData}
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.CreateSingleDDMDocument.Insert", res.errMsg})
		end
		
		integer insertedId = undefined
		if $KPODDM.isList(res.value) && length(res.value) > 1 && $KPODDM.isRecArray(res.value[2]) && $KPODDM.isNotEmpty(res.value[2][1], "ID")
			insertedId = res.value[2][1].ID
		end
		
		// fallback
		if $KPODDM.isEmpty(insertedId)
			res = $KPODDM.SQLUtils.execSQL(prgCtx, 'Select @@IDENTITY AS ID')
			if !res.ok
				return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.CreateSingleDDMDocument.Select", res.errMsg})
			end
			if $KPODDM.isEmpty(res.value)
				return $KPODDM.err([KPODDM_ERROR.InsertedEntityIDReadFailed], {"DDM document"})
			end
			insertedId = res.value[1].ID
		end
		
		$KPODDM.AuditUtils.Audit(prgCtx, 2, insertedId, 'Create', undefined, undefined, data)
		return $KPODDM.ok(insertedId)
	end
	
	
	function Assoc DeleteDDMDocument(Object prgCtx, Integer DDMID, Integer documentID)
		return .DeleteDDMDocuments(prgCtx, DDMID, {documentID})
	end
	
	function Assoc DeleteDDMDocuments(Object prgCtx, Integer DDMID, List documentIDs, Boolean deleteAll = false)
		assoc res = .CheckMatrixExistsByID(prgCtx, DDMID)
		if !res.ok
			return res
		end
		
		if !deleteAll
			if !(isDefined(documentIDs) && Length(documentIDs) > 0)
				return $KPODDM.err([KPODDM_ERROR.ArgumentEmpty], {"documentIDs"})
			end
		end
		
		Dynamic result
		CAPI.StartTransaction(prgCtx.fDBConnect.fConnection)
		if (deleteAll)
			//get all documentIDS for matrix
			String documentIDsSql = 'Select ID from KPO_DDM_Documents where DDMID = :A1'
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, documentIDsSql, DDMID)
			if (isError(result))
				CAPI.EndTransaction( prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK )
				return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.DeleteDDMDocuments.DeleteDDMDocuments.SelectAllDocuments", Error.ErrorToString(result)})
			end
			documentIDs = RecArray.ColumnToList(result, 'ID' )
		end
		if (Length(documentIDs) > 0)
			String sqlStr = 'Select ID, DDMID, DocumentNumber, Title, KPODocumentNumber, Discipline, BookSequenceNumber, ParentBookDocNum, DocumentStatus ' +
							'from KPO_DDM_Documents where DDMID = :A1 and ID in %1 '
			sqlStr = Str.Format(sqlStr, Str.SQLString(documentIDs) )
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDMID)
			if (isError(result))
				CAPI.EndTransaction( prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK )
				return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.DeleteDDMDocuments.SelectDocuments", Error.ErrorToString(result)})
			end
			RecArray documentsData = result
			
			Dynamic rec
			for rec in documentsData
				$KPODDM.AuditUtils.Audit(prgCtx, 2, rec.ID, 'Delete', undefined, Assoc.FromRecord(rec))
			end
			
			sqlStr = 'delete from KPO_DDM_Documents where DDMID = :A1 and ID in %1 '
			sqlStr = Str.Format(sqlStr, Str.SQLString(documentIDs) )
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDMID)
			if (isError(result))
				CAPI.EndTransaction( prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK )
				return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.DeleteDDMDocuments.Delete", Error.ErrorToString(result)})
			end

			for rec in documentIDs
				result = .DeleteDDMDocumentDisciplineByDocument(prgCtx, rec)
				if ( !result.ok )
					CAPI.EndTransaction( prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK )
					return result
				end
			end
		end
		CAPI.EndTransaction( prgCtx.fDBConnect.fConnection, CAPI.COMMIT )
		return $KPODDM.ok()
	end
	
	/*
	 * Assoc data = Assoc{
	 * 'DocumentNumber', 
	 * 'Title', 
	 * 'KPODocumentNumber',
	 * 'Discipline', 
	 * 'BookSequenceNumber', 
	 * 'ParentBookDocNum', 
	 * 'DocumentStatus',
	 * 'disciplines': List{}
	 */
	function Assoc UpdateDDMDocument(Object prgCtx, Integer DocumentID, Assoc data, Boolean needCheck = false)
		assoc res = .CheckDDMDocumentsDataRefs(prgCtx, {data})
		if !res.ok
			return res
		end
		
		String query = 	'Select ID, DDMID, DocumentNumber, Title, KPODocumentNumber, Discipline, BookSequenceNumber, ParentBookDocNum, DocumentStatus ' +
						'from KPO_DDM_Documents ' +
						'where ID = :A1 '
		list params = {DocumentID}
		
		res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.UpdateDDMDocument.Select", res.errMsg})
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Document", DocumentID})
		end
		Assoc oldData = Assoc.FromRecord(res.value[1])
		
		res = .CheckMatrixExistsByID(prgCtx, oldData.DDMID)
		if !res.ok
			return res
		end
		
		if isFeature(data, 'DocumentNumber')
			String documentNumber = $KPODDM.isString(data.DocumentNumber) ? data.DocumentNumber : Str.String(data.DocumentNumber)
			
			res = .CheckDDMDocumentNumberDuplicate(prgCtx, oldData.DDMID, documentNumber, DocumentID)
			if !res.ok
				return res
			end
		end
		
		if needCheck
			// TODO - perform validation checks for document
		end
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err("Failed to start DB transaction")
		end
		
		query = 'Update KPO_DDM_Documents ' +
				'Set DocumentNumber = :A1, Title = :A2, KPODocumentNumber = :A3, Discipline = :A4, ' +
				'	BookSequenceNumber = :A5, ParentBookDocNum = :A6, DocumentStatus = :A7 ' +
				'where ID = :A8 '
		params = {data.DocumentNumber, data.Title, data.KPODocumentNumber, data.Discipline,
			data.BookSequenceNumber, data.ParentBookDocNum, data.DocumentStatus,
			DocumentID}
		
		res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			prgCtx.fDbConnect.EndTrans(false)
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.UpdateDDMDocument.Update", res.errMsg})
		end
		
		Dynamic key
		for key in Assoc.Keys(oldData)
			if isFeature(data, key) && oldData.(key) != data.(key)
				$KPODDM.AuditUtils.Audit(prgCtx, 2, DocumentID, 'Change attribute', key, oldData.(key), data.(key))
			end
		end
		
		res = .SaveDDMDocumentDisciplines(prgCtx, DocumentID, data)
		if !res.ok
			prgCtx.fDbConnect.EndTrans(false)
			return res
		end
		
		// TODO - check if DocMetaData needed to update
		
		prgCtx.fDbConnect.EndTrans(true)
		return $KPODDM.ok()
	end
	
	function Assoc SaveDDMDocumentDisciplines(Object prgCtx, Integer DocumentID, Assoc data)
		if !isFeature(data, 'disciplines')
			return $KPODDM.ok()
		end
		if !$KPODDM.isList(data.disciplines)
			return $KPODDM.err([KPODDM_ERROR.ArgumentInvalidType], {"data.disciplines", "List"})
		end
		
		assoc res
		if $KPODDM.isEmpty(data, 'disciplines') // clean-up
			res = .DeleteDDMDocumentDisciplineByDocument(prgCtx, DocumentID)
			if !res.ok
				return res
			end
			return $KPODDM.ok()
		end
	
		Dynamic rec
		for rec in data.disciplines
			if $KPODDM.isNotEmpty(rec, 'ID')
				res = .UpdateDDMDocumentDiscipline(prgCtx, rec.ID, DocumentID, rec.DisciplineID, rec.Role)
				if !res.ok
					return res
				end
			else
				res = .CreateDDMDocumentDiscipline(prgCtx, DocumentID, rec.DisciplineID, rec.Role)
				if !res.ok
					return res
				end
			end
		end
		
		return $KPODDM.ok()
	end
	
	 // TODO check sql
	function Assoc GetDDMDocuments(Object prgCtx, Integer DDMID)
		assoc res = .CheckMatrixExistsByID(prgCtx, DDMID)
		if !res.ok
			return res
		end

		Dynamic result, rec
		List documents = {}
		String sqlStr = 	'Select M.ID as DDMID, D.ID as DocumentID, D.DocumentNumber, D.Title, D.KPODocumentNumber, D.Discipline, D.BookSequenceNumber, D.ParentBookDocNum, D.DocumentStatus, D.DocMetaData '+
							'From KPO_DDM_Matrix AS M '+
							'Join KPO_DDM_Documents AS D on D.DDMID = M.ID '+
							'Join KPO_DDM_DocumentStatuses AS DS on DS.Attr_RecordID = D.DocumentStatus '+
							'Where M.ID = :A1 '
							//'ORDER BY D.BookSequenseNumber ASC, D.ID '
		//TODO get documents in order 
		/*
		 * Book 1, sequencenumber 1
		 * 	Document 1, sequencenumber is null order by documentnumber
		 * 	Document 2, sequencenumber is null order by documentnumber
		 * Book 2, sequenceNumber 2
		 * 	Document 3, sequencenumber is null 
		 * Document 4
		 * 
		 */
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDMID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.GetDDMDocuments.SelectDocuments", Error.ErrorToString(result)})
		end
		if (Length(result) > 0)
			for rec in result
				documents = {@documents, Assoc.FromRecord(rec)}
			end
		end
		//get DisciplinesRoles for documents
		sqlStr = 	'Select M.ID as DDMID, D.ID as DocumentID, DS.Attr_RecordID as DisciplineID, DD.ID as ID, DD.Role ' +
					'From KPO_DDM_Matrix AS M '+
					'Join KPO_DDM_Documents AS D on D.DDMID = M.ID '+
					'Join KPO_DDM_DocumentDisciplines AS DD on DD.DDMDocumentID = D.ID '+
					'Join KPO_EDPM_DisciplineEngineers AS DS on DS.Attr_RecordID = DD.DisciplineID '+
					'Where M.ID = :A1 '
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDMID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.GetDDMDocuments.SelectDisciplines", Error.ErrorToString(result)})
		end
		if (Length(result) > 0)
			rec = undefined
			for rec in result
				Dynamic rec2
				for rec2 in documents
					if (rec2.DocumentID == rec.DocumentID)
						if ( !isFeature(rec2, 'disciplines') )
							rec2.disciplines = {Assoc.FromRecord(rec)}
						else
							rec2.disciplines = {@rec2.disciplines, Assoc.FromRecord(rec)}
						end
						break
					end
				end
			end
		end
		
		return $KPODDM.ok(documents)
	end
	
	// TODO - not in use
	function Assoc UpdateDocumentStatus(Object prgCtx, Integer ID, Integer Status)
		String sqlStr = 'Select Attr_RecordID from KPO_DDM_DocumentStatuses where Attr_RecordID = :A1'
		Dynamic result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, Status)
		if ( isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.UpdateDocumentStatus.SelectStatus", Error.ErrorToString(result)})
		end
		if (Length(result) < 1)
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Document status", Status})
		end
		
		sqlStr = 'Select ID, Status from KPO_DDM_Documents where ID = :A1'
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ID)
		if ( isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.UpdateDocumentStatus.Select", Error.ErrorToString(result)})
		end
		if (Length(result) < 1)
			return $KPODDM.err([KPODDM_ERROR.EntityNotFound], {"Document"})
		end
		Integer oldStatus = result[1].status
		
		sqlStr = 'Update KPO_DDM_Documents Set Status = :A1 where ID = :A2'
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, Status, ID)
		if ( isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.UpdateDocumentStatus.Update", Error.ErrorToString(result)})
		end
		
		$KPODDM.AuditUtils.Audit(prgCtx, 2, ID, 'Change attribute', 'Status', oldStatus, Status)
		
		return $KPODDM.ok()
	end
	
	//DDMDocumentsDisipline
	function Assoc CreateDDMDocumentDiscipline(Object prgCtx, Integer documentID, Integer disciplineID, String role)
		String query = 'merge KPO_DDM_DocumentDisciplines as T ' +
						'using (select :A1 as DDMDocumentID, :A2 as DisciplineID, :A3 as Role) as S ' +
						'	on T.DDMDocumentID = S.DDMDocumentID ' +
						'	and T.DisciplineID = S.DisciplineID ' +
						'when matched then ' +
						'	update set Role = S.Role  '  +
						'when not matched then ' +
						'	insert (DDMDocumentID, DisciplineID, Role) ' +
						'	values (S.DDMDocumentID, S.DisciplineID, S.Role); '
		list params = {documentID, disciplineID, role}
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.CreateDDMDocumentDiscipline.Merge", res.errMsg})
		end
		
		//TODO may be change Discipline role to Discipline Name? And new value to role literal? 
		$KPODDM.AuditUtils.Audit(prgCtx, 2, documentID, 'Change role', 'Discipline roles', undefined, Assoc{'DisciplineID': disciplineID, 'Role': role})
	
		return $KPODDM.ok()
	end
	
	function Assoc UpdateDDMDocumentDiscipline(Object prgCtx, Integer ID, Integer DocumentID, Integer DisciplineID, String Role) 
		String query = 'Update KPO_DDM_DocumentDisciplines set DDMDocumentID = :A1, DisciplineID = :A2, Role = :A3 where ID = :A4 '
		list params = {DocumentID, DisciplineID, Role, ID}
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.UpdateDDMDocumentDiscipline.Update", res.errMsg})
		end
		$KPODDM.AuditUtils.Audit(prgCtx, 2, DocumentID, 'Change role', 'Discipline roles', undefined, Assoc{'DisciplineID': DisciplineID, 'Role': Role})
		return $KPODDM.ok()
	end
	
	function Assoc DeleteDDMDocumentDisciplineByDocument(Object prgCtx, Integer DocumentID)
		String sqlStr = 'Select ID, DDMDocumentID, DisciplineID, Role from KPO_DDM_DocumentDisciplines where DDMDocumentID = :A1'
		Dynamic result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DocumentID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.DeleteDDMDocumentDisciplineByDocument.Select", Error.ErrorToString(result)})
		end
		if ( Length(result) < 1)
			$KPODDM.ok()
		end
		RecArray data = result
		
		sqlStr = 'delete from KPO_DDM_DocumentDisciplines where DDMDocumentID = :A1'
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DocumentID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.DeleteDDMDocumentDisciplineByDocument.Delete", Error.ErrorToString(result)})
		end
		
		Dynamic rec
		for rec in data
			$KPODDM.AuditUtils.Audit(prgCtx, 2, DocumentID , 'Change role', 'Discipline roles', Assoc.FromRecord(rec))
		end
		
		return $KPODDM.ok()
	end
	
	// TODO - not in use
	function Assoc ValidateDocuments(Object prgCtx, List documents, Integer DDMID = undefined)
		//Note, list may have only one element, so checks only will work through DB data
		Assoc res
		Dynamic result, rec
		Integer i = undefined
		Integer j = undefined
		for (i = Length(documents); i > 0; i = i-1)
			//Check Duplicate of DocumentNumber 
			if ( isFeature(documents[i], 'DocumentNumber') && isDefined(documents[i].DocumentNumber) )
				if ( Length(documents) > 1 )
					for (j = Length(documents); j > 0; j = j-1 )
						if ( i != j )
							if ( documents[i].DocumentNumber == documents[j].DocumentNumber )
								documents[i].error = true
								documents[i].errMsg = [KPODDM_ERROR.DuplicateDocumentNumber]
								break
							end
						end
					end
					j = undefined
					if ( documents[i].error == true )
						continue
					end
				end
				String sqlStr = 'Select ID from KPO_DDM_Documents where DDMID = :A1 and DocumentNumber = :A2'
				result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDMID, documents[i].DocumentNumber)
				if ( isError(result) )
					return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.ValidateDocuments.SelectDocumentNumber", Error.ErrorToString(result)})
				end
				if ( Length(result) > 0  )
					documents[i].error = true
					documents[i].errMsg = [KPODDM_ERROR.DuplicateDocumentNumber]
					continue
				end
			end
			//Check Duplicate of BookSequenceNumber 
			if ( isFeature(documents[i], 'BookSequenceNumber') && isDefined(documents[i].BookSequenceNumber) )
				if ( Length(documents) > 1 )
					for (j = Length(documents); j > 0; j = j-1 )
						if ( i != j && isDefined(documents[j].BookSequenceNumber) )
							if ( documents[i].BookSequenceNumber == documents[j].BookSequenceNumber )
								documents[i].error = true
								documents[i].errMsg = [KPODDM_ERROR.BookSequenceNumberDuplicate]
								break
							end
						end
					end
					j = undefined
					if ( documents[i].error == true )
						continue
					end
				end
				String sqlStr = 'Select ID from KPO_DDM_Documents where DDMID = :A1 and BookSequenceNumber = :A2'
				result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDMID, documents[i].BookSequenceNumber)
				if ( isError(result) )
					return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.ValidateDocuments.SelectBookSequenceNumber", Error.ErrorToString(result)})
				end
				if ( Length(result) > 0 )
					documents[i].error = true
					documents[i].errMsg = [KPODDM_ERROR.BookSequenceNumberDuplicate]
					continue
				end
			end
			//Check existence of Parent document
			if ( isFeature(documents[i], 'ParentBookDocNum') && isDefined(documents[i].ParentBookDocNum) )
				//Validation ensures that the book exists in either the current update or a previously saved matrix.
				//loop data.documents again, check rec.ParentBookDocNum == rec2.DoumentNumber
				Boolean parentBookExists = false
				if ( Length(documents) > 1 )
					for rec in documents
						if ( rec.DocumentNumber != documents[i].DocumentNumber)
							if ( rec.DocumentNumber == documents[i].ParentBookDocNum)
								parentBookExists = true
								break
							end
						end
					end
					rec = undefined
				end
				//check in KPO_DDM_Documents where DDMID = :A1
				if ( isDefined(DDMID) )
					String sqlStr = 'select ID from KPO_DDM_Documents where DDMID = :A1 and DocumentNumber = :A2'
					result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDMID, documents[i].ParenBookDocNum)
					if (isError(result))
						return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.ValidateDocuments.SelectParentBookDocNum", Error.ErrorToString(result)})
					end
					if (Length(result) > 0 && isFeature(result[1], 'ID') && isDefined(result[1].ID))
						parentBookExists = true
					end
				end
				if ( !parentBookExists )
					documents[i].error = true
					documents[i].errMsg = [KPODDM_ERROR.ParentBookDocumentNumberNotFound]
					res.errors = true
					continue
				end
			else
				//For books, the Book Sequence Number is mandatory
				//No parentBooknum == this is book
				if ( isFeature(documents[i], 'BookSequenceNumber') && ( !isDefined(documents[i].BookSequenceNumber) || documents[i].BookSequenceNumber == '' ) )
					res.errors = true
					documents[i].error = true
					documents[i].errMsg = [KPODDM_ERROR.SequenceNumberNotSpecified]
					continue
				end
			end
		end
		
		res.documents = documents
		return $KPODDM.ok(res)
	end
	
	function Assoc getDocumentRoles(Object prgCtx)
		String query  = 'select Attr_Code from KPO_DDM_Roles'
		Dynamic result = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.getDocumentRoles.Select", Error.ErrorToString(result)})
		end
		
		return $KPODDM.ok(RecArray.ColumnToList(result, 'Attr_Code'))
	end
	
	private function Assoc CheckDDMDocumentStatusesExist(Object prgCtx, Dynamic statuses)
		statuses = $KPODDM.isList(statuses) ? statuses : {statuses}
		statuses = $KPODDM.cleanList(statuses, /*valueType*/undefined, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		if $KPODDM.isEmpty(statuses)
			return $KPODDM.ok()
		end
	
		assoc res = $KPODDM.SQLUtils.recordsExists(prgCtx, "KPO_DDM_DocumentStatuses", statuses)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.CheckDDMDocumentStatusesExist.Select", res.errMsg})
		end		
		if !res.value
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Document status", res.missingValues})
		end
		return $KPODDM.ok()
	end
	
	private function Assoc CheckDDMRolesExist(Object prgCtx, Dynamic roles)
		roles = $KPODDM.isList(roles) ? roles : {roles}
		roles = $KPODDM.cleanList(roles, /*valueType*/undefined, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		if $KPODDM.isEmpty(roles)
			return $KPODDM.ok()
		end
	
		assoc res = $KPODDM.SQLUtils.recordsExists(prgCtx, "KPO_DDM_Roles", roles, "Attr_Code")
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DDMUtils.CheckDDMRolesExist.Select", res.errMsg})
		end
		if !res.value
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Role", res.missingValues})
		end
		return $KPODDM.ok()
	end
	
	private function Assoc CheckDDMDocumentsDataRefs(Object prgCtx, List documents)
		list statuses, roles
		
		Dynamic data
		for data in documents
			if isFeature(data, 'DocumentStatus') && $KPODDM.isNotEmpty(data.DocumentStatus)
				statuses = {@statuses, data.DocumentStatus}
			end
			
			if isFeature(data, 'disciplines')
				if !$KPODDM.isList(data.disciplines)
					return $KPODDM.err([KPODDM_ERROR.ArgumentInvalidType], {"data.disciplines", "List"})
				end
				
				Dynamic rec
				for rec in data.disciplines
					if isFeature(rec, 'Role') && $KPODDM.isNotEmpty(rec.Role)
						String role = $KPODDM.isString(rec.Role) ? rec.Role : Str.String(rec.Role)
						roles = {@roles, role}
					end
				end
			end
		end
		
		assoc res = .CheckDDMDocumentStatusesExist(prgCtx, statuses)
		if !res.ok
			return res
		end
		res = .CheckDDMRolesExist(prgCtx, roles)
		if !res.ok
			return res
		end
		return $KPODDM.ok()
	end
	
	// TODO - not in use
	function Assoc DeleteDDMDocumentDiscipline(Object prgCtx, Integer ID)
		String sqlStr = 'Select ID, DDMDocumentID, DisciplineID, Role from KPO_DDM_DocumentDisciplines where ID = :A1'
		Dynamic result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.DeleteDDMDocumentDisciplineSQLError])
		end
		if ( Length(result) < 1)
			return $KPODDM.err([KPODDM_ERROR.DeleteDDMDocumentDisciplineNoDiscipline])
		end
		Assoc documentDisciplineData = Assoc.FromRecord(result[1])
		
		sqlStr = 'delete from KPO_DDM_DocumentDisciplines where ID = :A1'
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.DeleteDDMDocumentDisciplineDeleteSQLError])
		end
		
		$KPODDM.AuditUtils.Audit(prgCtx, 2, documentDisciplineData.DDMDocumentID , 'Change role', 'Discipline roles', documentDisciplineData)
		
		return $KPODDM.ok()
	end
	
	// TODO - not in use
	function Assoc GetDDMIdByDocumentId(Object prgCtx, Integer id)
		String sqlStr = 'Select DDMID from KPO_DDM_Documents where ID = :A1'
		Dynamic result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, id)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.CheckRightsDocumentSQLError])
		end
		if ( Length(result) > 0 && isFeature(result[1], 'DDMID') && isDefined(result[1].DDMID) )
			return $KPODDM.ok(result[1].DDMID)
		else
			return $KPODDM.err([KPODDM_ERROR.CheckRightsDocumentMatrixNotFound])
		end
	end
	
	// TODO - not in use
	function Assoc GetDDMIdByDocumentDisciplineId(Object prgCtx, Integer id)
		String sqlStr = 'Select DD.DDMID as DDMID ' +
						'from  KPO_DDM_DocumentDisciplines DD  ' +
						'join  KPO_DDM_Documents D on D.ID = DD.DDMDocumentID ' +
						'where DD.ID = :A1'
		Dynamic result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, id)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.CheckRightsDocumentSQLError])
		end
		if ( Length(result) > 0 && isFeature(result[1], 'DDMID') && isDefined(result[1].DDMID) )
			return $KPODDM.ok(result[1].DDMID)
		else
			return $KPODDM.err([KPODDM_ERROR.CheckRightsDocumentMatrixNotFound])
		end
	end
	
	function void _test(Object prgCtx = $sscommon.Utils.getAdminPrgCtx(), dynamic res = undefined)
		EchoInfo('start test')
		
		Assoc discipline = Assoc{
			'DisciplineID' : 154, 
			'Role' : 'A',
			'ID': 20
		}
		Assoc document = Assoc{
			'DocumentNumber' : 'test document number', 
			'Title': 'test title', 
			'KPODocumentNumber' : 'test kpo doc number', 
			'Discipline' : 1, 
			'BookSequenceNumber' : 1, 
			'ParentBookDocNum' : undefined, 
			'DocumentStatus' : 1,
			'disciplines': {discipline}
		}
		Assoc document2 = Assoc{
			'ID': 11,
			'DocumentNumber' : 'test document number',  //same as prev
			'Title': 'test title', 
			'KPODocumentNumber' : 'test kpo doc number', 
			'Discipline' : 1, 
			'BookSequenceNumber' : 2, 
			'ParentBookDocNum' : undefined, 
			'DocumentStatus' : 2,
			'disciplines': {discipline}
		}
		Assoc document3 = Assoc{
			'ID': 125,
			'DocumentNumber' : 'test1',
			'Title': 'test',
			'KPODocumentNumber' : 'tets',
			'Discipline' : 1,
			'BookSequenceNumber' : 3, //ok
			'ParentBookDocNum' : undefined,
			'DocumentStatus' : 2
		}
		Assoc document4 = Assoc{
			'ID' : 124,
			'DocumentNumber' : 'test2',
			'Title' : 'test',
			'BookSequenceNumber': 3, //same as prev
			'ParentBookDocNum' : undefined
			
		}
		Assoc document5 = Assoc{
			'DocumentNumber' : 'test3',
			'BookSequenceNumber' : 4, //ok
			'ParentBookDocNum' : undefined
		}
		Assoc document6 = Assoc{
			'DocumentNumber' : 'test5',
			'BookSequenceNumber' : undefined,
			'ParentBookDocNum' : 'test6' //no such number
		}
			
		List documents= {document, document2, document3, document4, document5, document6}
		Assoc data = Assoc{
			'ProjectID': 1,
			'ContractorID': 1,
			'ContractID' : 1,
			'StatusID' : 1,
			'documents': documents
		}
		res = .CreateDDM(prgCtx,  data) //tested
		echo(res)
		
		//Dynamic result = .DeleteDDM(prgCtx, 1) //tested
							//.CheckMatrixExistsByID() //tested
		//Dynamic result = .CreateDDMDocument(prgCtx, 3, document) //tested
							//.CreateDDMDocuments() //tested
							//.CreateDDMDocumentDiscipline() //tested
		//Dynamic result = .DeleteDDM(prgCtx,2) //tested
							//.DeleteDDMDocuments() //tested
							//.DeleteDDMDocuments() //tested
							//.DeleteDDMDocument() //tested
		//Dynamic result = .GetDDMData(prgCtx, 3, true) //tested
							//.GetDDMDocuments() //tested
							//.GetDDMWDocuments() //tsted
		//Dynamic result = .GetDDMList(prgCtx) //tested
		//Dynamic result = .UpdateDDM(prgCtx, 3,  data) //tested
							//.UpdateDDMDocument() //tested
							//.UpdateDDMDocumentDiscipline() //tested
		//Dynamic result = .ValidateDocuments(prgCtx, documents, 3) //tested
						
		//GetDisciplinesForDDM //tested

		EchoInfo('end test')
	end
end


