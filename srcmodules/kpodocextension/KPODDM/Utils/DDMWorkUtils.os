package KPODDM::Utils

public Object DDMWorkUtils inherits KPODDM::KPODDMRoot
	string DDMMatrixStatusWhenStartWF = 'In Progress'
	String SelectingRolesOfDDMEngineersStepTypeName = 'SelectingRolesOfDDMEngineers'
	
	public function assoc RunDDMWF(object prgCtx, assoc requestData)
		assoc res = $KPODDM.DDMUtils.GetDDMData(prgCtx, requestData.DDMID, /*needDocs*/false, /*dataDDM*/undefined, /*getHasRunningWf*/true)
		if !res.ok
			return res
		end
		assoc DDMData = res.value
		
		boolean forceRunWF = !!$KPODDM.Utils.getKIniSettings(prgCtx, "KPODDM", "ForceRunWF", /*force*/false).value
		if !!DDMData.HasRunningWf && !forceRunWF
			return $KPODDM.err([KPODDM_ERROR.WorkflowForDDMAlreadyStarted])
		end
		
		if $KPODDM.isEmpty(DDMData, 'ProjectID')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'ProjectID'})
		end
		if $KPODDM.isEmpty(DDMData, 'ContractorID')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'ContractorID'})
		end
		if $KPODDM.isEmpty(DDMData, 'ContractID')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'ContractID'})
		end		
		if $KPODDM.isEmpty(DDMData, 'Date')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'Date'})
		end
		
		res = $KPODDM.WorkUtils.getWfInfo('DDM_Main_process')
		if !res.ok
			return res
		end
		record mapInfo = res.value.mapInfo
		DAPINode wfNode = res.value.wfNode
		
		string DDMIdTitle = .createDDMIdTitle(requestData, DDMData)
		
		res = $KPODDM.WorkUtils.getAttachmentsFolder(mapInfo.WORK_PACKAGES)
		if !res.ok
			return res
		end
		integer mapAttachsFolderId = res.value
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err("Failed to start DB transaction")
		end
		
		res = $KPODDM.DDMUtils.UpdateMatrixStatus(prgCtx, requestData.DDMID, /*StatusId*/undefined, .DDMMatrixStatusWhenStartWF)
		if !res.ok
			return $KPODDM.endTransReturnRes(prgCtx, res)
		end
		
		res = .prepareWfAttrs(prgCtx, mapInfo, requestData, DDMData, DDMIdTitle, mapAttachsFolderId)
		if !res.ok
			return $KPODDM.endTransReturnRes(prgCtx, res)
		end
		
		res = $KPODDM.WorkUtils.runWorkFlow(mapInfo, DDMIdTitle, prgCtx)
		if !res.ok
			return $KPODDM.endTransReturnRes(prgCtx, res)
		end
		integer workId = res.value
		
		// Remove info about URL attachs of WF from audit
		res = $KPODDM.WorkUtils.getTaskAttachmentsFolder(prgCtx, workid, workId, 1)
		if !res.ok
			return $KPODDM.endTransReturnRes(prgCtx, res)
		end
		integer taskAttachsFolderId = res.value

		res = $KPODDM.Utils.getNodeChildren(prgCtx, taskAttachsFolderId, $TypeURL)
		if !res.ok
			return $KPODDM.endTransReturnRes(prgCtx, res)
		end
		list taskAttachsFolderChildrenIds = res.value
		
		string query
		if $KPODDM.isNotEmpty(taskAttachsFolderChildrenIds)
			query = Str.Format("delete from DAuditNewCore where DataID in %1", Str.SQLString(taskAttachsFolderChildrenIds))
			res = $KPODDM.SQLUtils.execSQL(prgCtx, query)
			if !res.ok
				return $KPODDM.endTransReturnRes(prgCtx, res)
			end
		end
		
		// Create link DDM - started WF
		query = "insert into dbo.KPO_DDM_WFData (DDMID, WFID, MapID, MapVersion, InitKUAFID, DateStart) " +
				"values (:A1, :A2, :A3, :A4, :A5, :A6)"
		list params = {requestData.DDMID, workId, wfNode.pId, wfnode.pVersionnum, prgCtx.fUserId, Date.Now()}
		res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.endTransReturnRes(prgCtx, res)
		end
		
		// Clean wf map attachs folder
		res = $KPODDM.Utils.deleteNodeChildren(prgCtx, mapAttachsFolderId, $TypeURL)
		if !res.ok
			return $KPODDM.endTransReturnRes(prgCtx, res)
		end

		return $KPODDM.endTransReturnRes(prgCtx, $KPODDM.ok(), /*commit*/true)
	end
	
	public function string createDDMIdTitle(assoc requestData, assoc DDMData)
		String DDMIdTitle
		if $KPODDM.isEmpty(requestData, 'WFTitle')
			DDMIdTitle = Str.Format('%1. %2. %3', DDMData.ProjectName, DDMData.ContractorName, DDMData.ContractCode)
			if $KPODDM.isNotEmpty(requestData) && !requestData.IsNewDDM
				DDMIdTitle = Str.Format("%1 (update)", DDMIdTitle)
			end
		else
			DDMIdTitle = requestData.WFTitle
		end
		
		// TODO check name for any special symbols?
		
		while Str.ByteLength(DDMIdTitle) > 248
			DDMIdTitle = DDMIdTitle[1:length(DDMIdTitle) - 1]
		end
		
		return DDMIdTitle
	end
	
	public function string createDDMIdURL(assoc DDMData, boolean includeOtcsPart = true)
		string otcsPartURL = '/otcs/cs.exe'
		string DDMWidetPartURL = '/app/ddm/%1/%2/%3'
		String buildedURL = Str.Format(DDMWidetPartURL, DDMData.ProjectID, DDMData.ContractorID, DDMData.ContractID)
		return includeOtcsPart ? otcsPartURL + buildedURL : buildedURL
	end
	
	private function assoc prepareWfAttrs(object prgCtx, record mapInfo, assoc requestData, assoc DDMData, string urlNodeName, integer mapAttachsFolderId)
		if $KPODDM.isEmpty(requestData)
			return $KPODDM.ok(mapInfo.WORK_PACKAGES)
		end
		
		assoc attrsValues
		
		// Fill base wf attrs
		attrsValues.('Project Name') = DDMData.ProjectID
		attrsValues.('Contractor Name') = DDMData.ContractorID
		attrsValues.('Contract Number') = DDMData.ContractID
		
		attrsValues.('Date') = DDMData.('Date')
		attrsValues.Deadline = $KPODDM.Utils.calculateDate(DDMData.('Date'), /*days*/5)
		
		attrsValues.IsNewDDM = !!requestData.IsNewDDM
		attrsValues.IsWithoutResponseEngineers = !!requestData.IsWithoutResponseEngineers
		
		// Fill discipline engineers
		assoc res = $KPODDM.DisciplinesExtendedUtils.GetDisciplinesIDsForDDM(prgCtx, DDMData.DDMID)
		if !res.ok
			return res
		end
		if $KPODDM.isNotEmpty(res.value, 'disciplinesIDs')
			attrsValues.('Responsible discipline') = $KPODDM.Utils.convertValueListToIntegers(res.value.disciplinesIDs, /*force*/false).value
		end
		if $KPODDM.isNotEmpty(res.value, 'leadDisciplinesIDs')
			attrsValues.('Discipline Lead Engineer') = $KPODDM.Utils.convertValueListToIntegers(res.value.leadDisciplinesIDs, /*force*/false).value
		end
		
		// Fill DDM widget url
		assoc createinfo
		createinfo.CatalogSetting = 2 // Hidden: Hide node form tab "Attachments" of tash in SmartView
		createinfo.request = assoc{}
		createinfo.request.TargetURL = .createDDMIdURL(DDMData)
		
		res = $KPODDM.Utils.createNewNode(prgCtx, mapAttachsFolderId, urlNodeName, $TypeURL, createinfo)
		if !res.ok && res.apiError == 'Could not create path.' // URL node with such name already exists, so try to rename it
			urlNodeName = Str.Format("%1 (%2)", urlNodeName, $KPODDM.Utils.convertDateToTimestamp(Date.Now()))
			res = $KPODDM.Utils.createNewNode(prgCtx, mapAttachsFolderId, urlNodeName, $TypeURL, createinfo)
		end
		if !res.ok
			return res
		end
		attrsValues.('DDM id') = res.value.pID
		
		// Fill Shared DDM in Excel format
		if $KPODDM.isNotEmpty(requestData, "sharedLink")
			createinfo = assoc{}
			createinfo.CatalogSetting = 2 // Hidden: Hide node form tab "Attachments" of tash in SmartView
			createinfo.request = assoc{}
			createinfo.request.TargetURL = requestData.sharedLink
			
			String sharedLinkUrlNodeName = "Shared link for " + urlNodeName
			
			res = $KPODDM.Utils.createNewNode(prgCtx, mapAttachsFolderId, sharedLinkUrlNodeName, $TypeURL, createinfo)
			if !res.ok && res.apiError == 'Could not create path.' // URL node with such name already exists, so try to rename it
				urlNodeName = Str.Format("%1 (%2)", sharedLinkUrlNodeName, $KPODDM.Utils.convertDateToTimestamp(Date.Now()))
				res = $KPODDM.Utils.createNewNode(prgCtx, mapAttachsFolderId, urlNodeName, $TypeURL, createinfo)
			end
			if !res.ok
				if res.errMsg == "Invalid URL."
					// Shared DDM in Excel format
					return $KPODDM.err('Invalid URL in field "Shared DDM in Excel format": ' + $KPODDM.ifNULL(requestData.sharedLink, "''"))
				end
				return res
			end
			attrsValues.('Shared DDM in Excel format') = res.value.pID
		end
		
		// Fill EIS user
		attrsValues.('EIS user') = prgCtx.fUserId
		
		// Fill DDM status
		res = $KPODDM.SQLUtils.execSQL(prgCtx, 'Select Attr_RecordID as StatusId from KPO_DDM_MatrixStatuses where Attr_Code = :A1', false, {.DDMMatrixStatusWhenStartWF})
		if !res.ok
			return res
		end
		attrsValues.('DDM Matrix status') = $KPODDM.Utils.convertValueToInteger(res.value[1].StatusId, /*force*/false).value
		
		// Wf keeps attrs names with underscores like 'Project_Name' instead 'Project Name', so do replace
		$KPODDM.ReplaceSubstringInAssocKeys(attrsValues, ' ', '_', /*makeCopy*/false)
		
		return $KPODDM.WorkUtils.updateWorkAttrValues(prgCtx, mapInfo.WORK_PACKAGES, attrsValues)
	end
	
	public function Assoc GetPreparedDDMAttrsFromWF(Object prgCtx, Integer workID, Integer subWorkID, List extraAttrNames = {})
		// Get and normalize DDM attrs from WF
		List DDMWfBaseAttrs = {'Project Name', 'Contractor Name', 'Contract Number'}
		List attrNames = $KPODDM.cleanList({@extraAttrNames, @DDMWfBaseAttrs}, StringType, /*uniqueOnly*/true)
		attrNames = $KPODDM.ReplaceSubstringInListStringValues(attrNames, " ", "_")
		
		Assoc res = $KPODDM.WorkUtils.GetWorkAttrValues(prgCtx, /*work*/undefined, workID, subWorkID, attrNames)
		if !res.ok
			return res
		end
		
		Assoc attrsValues = res.value
		$KPODDM.ReplaceSubstringInAssocKeys(attrsValues, '_', ' ', /*makeCopy*/false)
		$KPODDM.ReplaceAssocKeysByLists(attrsValues, DDMWfBaseAttrs, {"ProjectID", "ContractorID", "ContractID"}, /*makeCopy*/false)
		
		return $KPODDM.ok(attrsValues)
	end
	
	/*
	 * Проверяет, есть ли на пользователе активная задача для указанного Step type name
	 * в запущенном маршруте по проекту.
	 *
	 * Ключевое:
	 * - StepTypeName ищется через like, потому что значение хранится внутри сериализованного assoc.
	 */
	function Assoc HasActiveTaskForUser(Object prgCtx, Integer ProjectID, Integer UserID, String StepTypeName = undefined)
		if $KPODDM.isEmpty(ProjectID) || $KPODDM.isEmpty(UserID)
			return $KPODDM.err('ProjectID and UserID are required')
		end
		
		String query = 	'select top 1 1 as HasActiveTask ' +
						'from KPO_DDM_Matrix as M ' +
						'join KPO_DDM_WFData as WFD on WFD.DDMID = M.ID ' +
						'join WWork as WW on WW.Work_WorkID = WFD.WFID ' +
						'join WSubWorkTask as WSWT on WSWT.SubWorkTask_WorkID = WFD.WFID ' +
						'join WSubWork as WSW on WSW.SubWork_WorkID = WSWT.SubWorkTask_WorkID ' +
						'	and WSW.SubWork_SubWorkID = WSWT.SubWorkTask_SubWorkID ' +
						'join WMapTask as WMT on WMT.MapTask_MapID = WSW.SubWork_MapID ' +
						'	and WMT.MapTask_TaskID = WSWT.SubWorkTask_TaskID ' +
						'where M.ProjectID = :A1 ' +
						'  and WSWT.SubWorkTask_PerformerID = :A2 ' +
						'  and WW.Work_Status in (:A3, :A4) ' +
						'  and WSWT.SubWorkTask_Status in (:A5, :A6, :A7, :A8) ' +
						'  and WMT.MapTask_Form like :A9 '
		
		List params = {ProjectID, UserID,
			WAPI.WORK_STATUS_SUSPENDED, WAPI.WORK_STATUS_EXECUTING,
			WAPI.SUBWORKTASK_STATUS_WAITING, WAPI.SUBWORKTASK_STATUS_READY, WAPI.SUBWORKTASK_STATUS_STARTED, WAPI.SUBWORKTASK_STATUS_EXECUTING,
			'%' + StepTypeName + '%'
		}
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err('Failed to check active task for user. ' + res.errMsg)
		end
		
		return $KPODDM.ok($KPODDM.isNotEmpty(res.value))
	end
end
