package KPODDM::Utils

public Object WorkUtils inherits KPODDM::KPODDMRoot
	list attrPkgType
	
	public function assoc runWorkFlow(record mapInfo, string title, object prgCtxMapInitiator = Undefined)
		if $KPODDM.isEmpty(prgCtxMapInitiator)
			prgCtxMapInitiator = $sscommon.Utils.getAdminPrgCtx()
		end

		assoc res = $WFMain.WAPIPkg.StartWF(prgCtxMapInitiator, mapInfo, title)
		if !res.ok
			return res
		end
		return $KPODDM.ok(res.workId)
	end
	
	public function Assoc ExecuteWFAction(Object prgCtx, Assoc params)
		if $KPODDM.isEmpty(params, 'WorkID')
			return $KPODDM.err("[ExecuteWFAction] Parameter WorkID is required")
		end
		if $KPODDM.isEmpty(params, 'Action')
			return $KPODDM.err("[ExecuteWFAction] Parameter Action is required")
		end
		
		Integer workId = params.WorkID
		String action = Str.Lower(params.Action)
		String comment = $KPODDM.isNotEmpty(params, 'Comment') ? params.Comment : undefined
		Boolean markTasksAsUnready = $KPODDM.isNotEmpty(params, 'MarkTasksAsUnready') ? params.MarkTasksAsUnready : false
		
		Assoc res
		switch(action)
			case "stop"
				res = .stopWork(prgCtx, workId, comment, markTasksAsUnready)
			end
			case "archive"
				res = .archiveWork(prgCtx, workId)
			end
			case "delete"
				res = .deleteWork(prgCtx, workId)
			end
			case "stopandarchive"
				res = .stopAndArchiveWork(prgCtx, workId, comment, markTasksAsUnready)
			end
			case "stopanddelete"
				res = .stopAndDeleteWork(prgCtx, workId, comment, markTasksAsUnready)
			end
			case "stopwithcompletionaction"
				res = .stopWorkWithCompletionAction(prgCtx, workId, comment, markTasksAsUnready)
			end
			default
				return $KPODDM.err("[ExecuteWFAction] Unsupported workflow action: %1", {params.Action})
			end
		end
		
		if !res.ok
			$KPODDM.Logger.logError("[ExecuteWFAction] Failed to execute workflow action. WorkID: %WORKID%, Action: %ACTION%, Error: %MSG%",
				assoc{"WORKID": workId, "ACTION": action, "MSG": res.errMsg})
			return res
		end
		
		Assoc statusRes = .getWorkStatus(prgCtx, workId)
		Integer finalStatus = statusRes.ok ? statusRes.value : undefined
		String finalStatusCode = isDefined(finalStatus) ? .getWorkStatusCode(finalStatus) : undefined
		
		return $KPODDM.ok(assoc{
			"WorkID": workId,
			"RequestedAction": action,
			"FinalStatus": finalStatus,
			"FinalStatusCode": finalStatusCode,
			"Result": res.value
		})
	end
	
	public function assoc getWfInfo(string wfNickname)
		object prgCtx = $sscommon.Utils.getAdminPrgCtx()

		assoc res = $KPODDM.Utils.getNodeByNickname(prgCtx, wfNickname)
		if !res.ok
			return $KPODDM.err("Failed get workflow by nickname %1. Error: %2", {wfNickname, res.errMsg})
		end
		DAPINode wfNode = res.value

		record mapInfo = $WFMain.WFMapPkg.LoadMap(prgCtx, {wfNode, undefined})
		if $KPODDM.isEmpty(mapInfo)
			return $KPODDM.err("Failed to load workflow map data. Map nickname %1", {wfNickname})
		end
		
		return $KPODDM.ok(assoc{"mapInfo": mapInfo, "wfNode": wfNode})
	end
	
	public function Assoc GetGroupTaskParticipants(Object prgCtx, Integer WorkID, Integer SubWorkID, Integer TaskID, Boolean onlyActive = false, Boolean excludeCurrentTask = false)
		if $KPODDM.isEmpty(WorkID) || $KPODDM.isEmpty(SubWorkID) || $KPODDM.isEmpty(TaskID)
			return $KPODDM.err('WorkID, SubWorkID and TaskID are required')
		end
		
		String statusClause = ''
		List params = {WorkID, SubWorkID}
		
		if onlyActive
			statusClause = ' and WSWT.SubWorkTask_Status in (:A3, :A4, :A5, :A6) '
			params = {@params,
				WAPI.SUBWORKTASK_STATUS_WAITING,
				WAPI.SUBWORKTASK_STATUS_READY,
				WAPI.SUBWORKTASK_STATUS_STARTED,
				WAPI.SUBWORKTASK_STATUS_EXECUTING
			}
		end
		
		String query = 	'select ' +
						'	WSWT.SubWorkTask_WorkID as WorkID, ' +
						'	WSWT.SubWorkTask_SubWorkID as SubWorkID, ' +
						'	WSWT.SubWorkTask_TaskID as TaskID, ' +
						'	WSWT.SubWorkTask_PerformerID as PerformerID, ' +
						'	WSWT.SubWorkTask_Status as TaskStatus ' +
						'from WSubWorkTask as WSWT ' +
						'where WSWT.SubWorkTask_WorkID = :A1 ' +
						'  and WSWT.SubWorkTask_SubWorkID = :A2 ' +
						'  and WSWT.SubWorkTask_PerformerID is not null ' +
						statusClause +
						'order by WSWT.SubWorkTask_TaskID, WSWT.SubWorkTask_PerformerID'
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err('Failed to get group task participants. ' + res.errMsg)
		end
		
		List data = {}
		Dynamic rec
		
		for rec in res.value
			Assoc item = Assoc.FromRecord(rec)
			
			item.IsCurrentTask = item.TaskID == TaskID ? 1 : 0
			
			item.IsActiveTask = (
				item.TaskStatus == WAPI.SUBWORKTASK_STATUS_WAITING ||
				item.TaskStatus == WAPI.SUBWORKTASK_STATUS_READY ||
				item.TaskStatus == WAPI.SUBWORKTASK_STATUS_STARTED ||
				item.TaskStatus == WAPI.SUBWORKTASK_STATUS_EXECUTING
			) ? 1 : 0
			
			if excludeCurrentTask && item.IsCurrentTask == 1
				continue
			end
			
			data = {@data, item}
		end
		
		return $KPODDM.ok(data)
	end
	
	public function Assoc GetOtherActiveGroupTaskParticipants(Object prgCtx, Integer WorkID, Integer SubWorkID, Integer TaskID)
		Assoc res = .GetGroupTaskParticipants(
			prgCtx,
			WorkID,
			SubWorkID,
			TaskID,
			/*onlyActive*/true,
			/*excludeCurrentTask*/true
		)
		if !res.ok
			return res
		end
		
		List otherParticipants = res.value
		
		return $KPODDM.ok(Assoc{
			'HasOtherActiveParticipants' : Length(otherParticipants) > 0,
			'OtherActiveParticipants' : otherParticipants
		})
	end
	
	function assoc updateWorkAttrValues(object prgCtx, RecArray workData, assoc attrValues)
		assoc res = .getAttrPkgType()
		if !res.ok
			return res
		end
		list pkgType = res.value

		record pkg
		for pkg in workData
			continueif {pkg.type, pkg.subtype} != pkgType
			assoc attrPkg = pkg.USERDATA.Content.RootSet

			res = .getWorkAttrDefs(prgCtx, undefined, undefined, undefined, attrPkg)
			if !res.ok
				return res
			end
			assoc attrNames = res.value.defsName

			string attrName
			for attrName in assoc.Keys(attrValues)
				if !isFeature(attrNames, attrName)
					return $KPODDM.err([KPODDM_ERROR.WorkflowAttributeValueReadFailed], {attrName})
				end
				integer attrID = attrNames.(attrName)
				if isFeature(attrPkg.ValueTemplate.Values[1], attrID)
					dynamic values = attrValues.(attrName)
					values = $KPODDM.isList(values) ? values : {values}
					attrPkg.ValueTemplate.Values[1].(attrID).Values = values
				end
			end
			pkg.USERDATA.Content.RootSet = attrPkg
		end

		return $KPODDM.ok(workData)
	end

	function assoc getAttrPkgType()
		if $KPODDM.isNotEmpty(.attrPkgType)
			return $KPODDM.ok(.attrPkgType)
		end

		object attrPkgType = $WFMain.WFPackageSubsystem.getItemByName("WFAttributes")
		if isUndefined(attrPkgType)
			return $KPODDM.err([KPODDM_ERROR.WorkflowPackageObjectReadFailed])
		end

		integer fType = attrPkgType.fType, fSubType = attrPkgType.fSubType

		.attrPkgType = {fType, fSubType}
		return $KPODDM.ok(.attrPkgType)
	end

	public function assoc getWorkAttrDefs(object prgCtx, WAPIWORK work, integer workId, integer subWorkId, assoc attrPkg = undefined)
		if IsUndefined(attrPkg)
			assoc res = .getWorkAttrPkg(prgCtx, work, workId, subWorkId)
			if !res.ok
				return res
			end
			attrPkg = res.value
		end

		Assoc defsName, attr
		for attr in attrPkg.Children
			defsName.(attr.Name) = attr.ID
		end

		return $KPODDM.ok(assoc{"defsName": defsName, "attrPkg": attrPkg})
	end

	public function assoc getWorkAttrPkg(object prgCtx, WAPIWORK work, integer workId, integer subWorkId)
		boolean allocated = false
		if isUndefined(work)
			allocated = true
			object wSession = prgCtx.WSession()
			work = wSession.AllocWork()
			WAPI.AccessWork(work, workId, subWorkId)
		end

		recArray workData = .loadWorkData(prgCtx, work, {'WFAttributes'})
		if isError(workData) or isUndefined(workData) or length(workData) == 0
			return $KPODDM.err([KPODDM_ERROR.WorkflowDataLoadFailed], {workId, subWorkId})
		end

		if allocated
			WAPI.FreeWork(work)
		end

		return ._getWorkAttrPackage(workData)
	end
	
	private function assoc _getWorkAttrPackage(recarray workData)
		assoc res = .getAttrPkgType()
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.WorkflowAttributesPackageDataNotFound], {workData, res.errMsg})
		end
		list pkgType = res.value

		dynamic pkg
		for pkg in workData
			continueif {pkg.type, pkg.subtype} != pkgType
			assoc attrPkg = $kernel.DataTools.deepCopy(pkg.USERDATA.Content.RootSet)
			return $KPODDM.ok(attrPkg)
		end

		return $KPODDM.err([KPODDM_ERROR.WorkflowAttributesPackageByTypeNotFound], {workData, Str.string(pkgType)})
	end

	// Оптимальная версия $WFMain.WAPIPkg.loadWorkData(prgCtx, work) для получения данных только по определенным pkg
	public function recArray loadWorkData(object prgCtx, WAPIWORK work, list pkgNames = {}, boolean audit = false)
		recArray pkgRecs = $WFMain.WAPIPkg.LoadWorkPkgRec(prgCtx, work)
		if !prgCtx.wSession().checkRetVal(pkgRecs)
			return pkgRecs
		end

		if $KPODDM.isNotEmpty(pkgNames)
			pkgNames = $KPODDM.cleanList(pkgNames, StringType, false, true)

			integer i
			for i = 1 to length(pkgNames)
				continueif !$KPODDM.isString(pkgNames[i])
				pkgNames[i] = Str.Lower(pkgNames[i])
			end
		end

		record r
		for r in pkgRecs
			assoc loadFormParameter
			dynamic data
			object pkgType = $WFMain.WFPackageSubsystem.GetItem({r.TYPE, r.SUBTYPE})

			continueif isUndefined(pkgType)
			continueif length(pkgNames) > 0 and !(Str.lower(pkgType.OSName) in pkgNames)

			// In case of form write audit if requested
			if r.SUBTYPE == 4 && audit
				loadFormParameter.ID = r.USERDATA
				loadFormParameter.Audit = TRUE
				data = pkgType.LoadWorkData(prgCtx, work, loadFormParameter)
			else
				data = pkgType.LoadWorkData(prgCtx, work, r.USERDATA)
			end

			if isNotError(data)
				r.USERDATA = data
			else
				pkgRecs = data
			end
		end

		return pkgRecs
	end
	
	function assoc getAttachmentsFolder(RecArray packages)
		Object objPkg = $WFMAIN.WFPackageSubsystem.GetItemByName("DAPIAttachments")

		Record r
		for r in packages
			if ((r.type == objPkg.fType) && (r.subtype == objPkg.fSubType))
				return $KPODDM.ok(r.USERDATA)
			end
		end

		return $KPODDM.err("Attachments Folder not exists or no sufficient permissions")
	end
	
	public function assoc getWorkAttrValue(object prgCtx, WAPIWORK work, integer workId, integer subWorkId, string attrName)
		assoc res = .getWorkAttrValues(prgCtx, work, workID, subWorkID, {attrName})
		if !res.ok
			return res
		end

		assoc attrVals = res.value
		if !isFeature(attrVals, attrName)
			return $KPODDM.err([KPO_DDMWORKFLOW_ERROR.CantGetWorkAttrVal], attrName)
		end

		return $KPODDM.ok(attrVals.(attrName))
	end

	public function assoc getWorkAttrValues(object prgCtx, WAPIWORK work, integer workId, integer subWorkId, list attrNames = undefined, boolean silent = false, assoc attrDefs = undefined, assoc attrPkg = undefined)
		assoc res
		if isUndefined(attrPkg)
			boolean allocated = false
			if isUndefined(work)
				allocated = true
				object wSession = prgCtx.WSession()

				// Get work object
				work = wSession.AllocWork()
				WAPI.AccessWork(work, workId, subWorkId)
			end

			recArray workData = $KPODDM.WorkUtils.loadWorkData(prgCtx, work, {'WFAttributes'})
			if isError(workData) or isUndefined(workData) or length(workData) == 0
				return $KPODDM.err([KPO_DDMWORKFLOW_ERROR.CantLoadWorkData], {workId, subWorkId})
			end

			if allocated
				WAPI.FreeWork(work)
			end

			res = ._getWorkAttrPackage(workData)
			if !res.ok
				return res
			end
			attrPkg = res.value	//pkg.USERDATA.Content.RootSet
		end

		// Get attributes definitions
		if isUndefined(attrDefs)
			res = .getWorkAttrDefs(prgCtx, work, workID, subWorkID, attrPkg)
			if !res.ok
				return res
			end
			attrDefs = res.value.defsName
		end

		attrNames = isUndefined(attrNames) ? assoc.Keys(attrDefs) : attrNames

		//Check that required attributes are exists in workflow
		if !silent
			string attrName
			for attrName in attrNames
				if !isFeature(attrDefs, attrName)
					return $KPODDM.err([KPO_DDMWORKFLOW_ERROR.CantGetWorkAttrValInWorkData], {attrName, Str.SQLString({workID, subWorkID})})
				end
			end
		end

		// Prepare attributes values
		assoc attrVals, attrDef
		for attrDef in attrPkg.Children
			continueif IsUndefined(attrDef.name) || !(attrDef.name in attrNames)
			attrVals.(attrDef.name) = attrPkg.ValueTemplate.Values[1].(attrDef.ID).Values
		end

		return $KPODDM.ok(attrVals)
	end
	
	public function Assoc GetPreparedAttrsFromWF(Object prgCtx, Integer workID, Integer subWorkID, List attrNames)
		// Get and normalize attrs from WF
		attrNames = $KPODDM.cleanList(attrNames, StringType, /*uniqueOnly*/true)
		attrNames = $KPODDM.ReplaceSubstringInListStringValues(attrNames, " ", "_")
		
		Assoc res = $KPODDM.WorkUtils.GetWorkAttrValues(prgCtx, /*work*/undefined, workID, subWorkID, attrNames)
		if !res.ok
			return res
		end
		Assoc attrsValues = res.value
		
		$KPODDM.ReplaceSubstringInAssocKeys(attrsValues, "_", " ", /*makeCopy*/false)
		return $KPODDM.ok(attrsValues)
	end
	
	function assoc setWorkAttrValues(object prgCtx, WAPIWORK work, integer workId, integer subWorkId, assoc attrValues, boolean silent = false)
		if $KPODDM.isEmpty(attrValues)
			return $KPODDM.ok()
		end
	
		boolean allocated = false
		if isUndefined(work)
			allocated = true
			object wSession = prgCtx.WSession()
			work = wSession.AllocWork()
			WAPI.AccessWork(work, workId, subWorkId)
		end
	
		recarray workData = $WFMain.WAPIPkg.loadWorkData(prgCtx, work)
		if isError(workData) or isUndefined(workData) or length(workData) == 0
			return $KPODDM.err([KPODDM_ERROR.WorkflowDataLoadFailed], {workId, subWorkId})
		end
	
		object pkgType = $WFMain.WFPackageSubsystem.GetItemByName("WFAttributes")
		if IsUndefined(pkgType)
			return $KPODDM.err([KPODDM_ERROR.WorkflowPackageObjectReadFailed])
		end
	
		dynamic pkg, res
		for pkg in workData
			continueif {pkg.TYPE, pkg.SUBTYPE} != {pkgType.fType, pkgType.fSubType}
			assoc attrPkg = pkg.USERDATA.Content.RootSet
			assoc attrData = attrPkg.ValueTemplate.Values[1]
	
			// Get attributes definitions
			res = .getWorkAttrDefs(prgCtx, work, workId, subWorkId, attrPkg)
			if !res.ok
				return res
			end
			assoc wfAttrsDefs = res.value.defsName
	
			// Set values
			boolean needSave = false
			string attrName
			list attrsNames = assoc.keys(attrValues)
			for attrName in attrsNames
				if !isFeature(wfAttrsDefs, attrName)
					continueif silent
					return $KPODDM.err([KPODDM_ERROR.WorkflowAttributeValueReadFailed], {attrName})
				end
	
				integer attrID = wfAttrsDefs.(attrName)
				continueif !isFeature(attrData, attrID)
				dynamic rec
				assoc attrDefinition = undefined
				for rec in attrPkg.Children
					if rec.ID == attrID
						attrDefinition = rec
						break
					end
				end
	
				if IsUndefined(attrDefinition)
					return $KPODDM.err('Attribute definition with name (%1) not found in package. WorkID: %2, SubWorkID %3', {attrName, workId, subWorkId})
				end
	
				if $KPODDM.IsNotEmpty(attrDefinition.Children)
					dynamic values = attrValues.(attrName)
					attrData.(attrID).Values = Type(values) == ListType ? values : {values}
					needSave = true
				else
					list vals = $KPODDM.isList(attrValues.(attrName)) ? attrValues.(attrName) : {attrValues.(attrName)}
	
					if !$KPODDM.equalsList(vals, attrData.(attrID).Values)
						attrData.(attrID).Values = vals
						needSave = true
					end
				end
			end
	
			if needSave
				res = pkgType.SaveWorkData(prgCtx, work, undefined, pkg.USERDATA)
				if !res.ok
					return res
				end
			end
	
			if allocated
				WAPI.FreeWork(work)
			end
			break
		end
	
		return $KPODDM.ok()
	end
	
	public function string getTaskDisposition(object prgCtx, integer subWorkId, integer taskId)
		string query = "select WF_Value from WFDispositions where WF_WorkflowID = :A1 and WF_TaskID = :A2;"
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {subWorkId, taskId})
		if res.ok && length(res.value) > 0
			return res.value[1][1]
		end
		return ""
	end
	
	public function assoc getTaskAttachmentsFolder( object prgCtx, integer workid, integer subworkid, integer taskid )
		assoc res = .getTaskPackages( prgCtx, workid, subworkid, taskid )
		if !res.ok
			return res
		end
		
		res = .getAttachmentsFolder(res.value)
		if !res.ok
			return res
		end
		integer taskAttachsFolderId = res.value

		return $KPODDM.ok(taskAttachsFolderId)
	end
	
	function Assoc getTaskPackages( object prgCtx, integer workid, integer subworkid, integer taskid )
		object wapiCtx = prgCtx.WSession()

		// Get a task record
		dynamic taskInfo = wapiCtx.LoadTaskStatus( workID, subWorkID, taskID )
		assoc res = $KPODDM.Utils.CheckError( prgCtx, taskInfo, [Web_ErrMsg2.CouldNotAccessTaskstatus] )
		if !res.ok
			return res
		end

		res = .getPackagesFromTaskRec( prgCtx, taskInfo[1] )
		return res
	end
	
	function assoc getPackagesFromTaskRec(object prgCtx, record taskInfo)
		integer workid = taskInfo.SubWork_WorkID, subworkid = taskInfo.SubWork_SubWorkID
		object wapiCtx = prgCtx.WSession()

		// Allocate a work handle
		WAPIWORK work = wapiCtx.AllocWork()
		assoc res = $KPODDM.Utils.CheckError( prgCtx, work, [Web_ErrMsg2.CouldNotAllocwork] )
		if !res.ok
			WAPI.FreeWork(work)
			return res
		end

		dynamic status = WAPI.AccessWork( work, workID, subWorkID )
		res = $KPODDM.Utils.CheckError( prgCtx, status, [Web_ErrMsg2.CouldNotStarttask] )
		if !res.ok
			WAPI.FreeWork(work)
			return res
		end

		// Get the work packages
		RecArray packages = $WFMain.WAPIPkg.GetWorkPackages( prgCtx, work, taskInfo )
		res = $KPODDM.Utils.CheckError( prgCtx, packages, [Web_ErrMsg2.CouldNotAccessWorkpackage] )
		if !res.ok
			WAPI.FreeWork(work)
			return res
		end

		// Free the handle
		WAPI.FreeWork(work)
		return $KPODDM.ok(packages)
	end
	
	public function assoc getTaskInfo(object prgCtx, integer workId, integer subWorkId, integer taskId = 0)
		object wSession = prgCtx.WSession()
		recarray taskInfo = wSession.LoadTaskStatus(workId, subWorkId, taskId)
		assoc res = $KPODDM.Utils.CheckError(prgCtx, taskInfo, '')
		if !res.ok
			return res
		end

		return $KPODDM.ok(taskInfo)
	end
	
	public function Assoc getPerformerId(dynamic taskInfo)
		if $KPODDM.isEmpty(taskInfo)
			return $KPODDM.err("Empty argument 'taskInfo'")
		end
		if $KPODDM.isRecArray(taskInfo)
			return $KPODDM.ok(taskInfo[1].SUBWORKTASK_PERFORMERID)
		end
		if $KPODDM.isRecord(taskInfo)
			return $KPODDM.ok(taskInfo.SUBWORKTASK_PERFORMERID)
		end
		return $KPODDM.err("Incorrect argument 'taskInfo'")
	end
	
	public function boolean isOrchestraStep(dynamic taskInfo)
		// Шаг считается оркестровым, если:
		// * по типу шаг пользовательский, т.е. MapTask_Type = 1 и MapTask_SubType = 101
		// * на шаге не определен исполнитель, т.е. SubWorkTask_PerformerId = undefined
		//
		// $WFMain.WFTaskSubsystem:
		// {1, 100} = WFStartTask (Начать)
		// {1, 101} = GenericUserTask (Пользователь)
		// {1, 102} = Conditional (Оценка)
		// {1, 103} = MileStone (Промежуточный отчет)
		// {1, 104} = InitiatorTask (Инициатор)
		// {1, 110} = FormTask (Задание формы)
		// {1, 111} = Process (Процесс)
		// {1, 115} = DocManipulationTask (Обработчик элемента)
	
		if $KPODDM.isEmpty(taskInfo)
			return false
		end
		
		record taskInfoRecord
		if $KPODDM.isRecArray(taskInfo)
			taskInfoRecord = taskInfo[1]
		elseif $KPODDM.isRecord(taskInfo)
			taskInfoRecord = taskInfo
		else
			return false
		end
		
		if $KPODDM.isEmpty(taskInfoRecord, 'MapTask_Type') || $KPODDM.isEmpty(taskInfoRecord, 'MapTask_SubType')
			return false
		end
	
		if taskInfoRecord.MapTask_Type != 1 || taskInfoRecord.MapTask_SubType != 101
			return false
		end
	
		return $KPODDM.isEmpty(taskInfoRecord, 'SubWorkTask_PerformerId')
	end
	
	public function assoc getOrchestraStepPerformers(object prgCtx, integer workId, integer subWorkId, integer taskId, boolean onlyActive = true)
		string statusClause = ""
		list params = {workId, subWorkId, taskId}
	
		if onlyActive
			statusClause = " and wst.SubWorkTask_Status in (:A4, :A5, :A6, :A7)"
			params = {@params, WAPI.SUBWORKTASK_STATUS_READY}
			params = {@params, WAPI.SUBWORKTASK_STATUS_STARTED}
			params = {@params, WAPI.SUBWORKTASK_STATUS_EXECUTING}
			params = {@params, WAPI.SUBWORKTASK_STATUS_WAITING}
		end
	
		string query = "select distinct wst.SubWorkTask_PerformerID as PerformerID " +
			"from WSubWork sw " +
			"join WSubWorkTask wst on wst.SubWorkTask_WorkID = sw.SubWork_WorkID " +
				"and wst.SubWorkTask_SubWorkID = sw.SubWork_SubWorkID " +
			"where sw.SubWork_WorkID = :A1 " +
			"and sw.SubWork_ReturnSubWorkID = :A2 " +
			"and sw.SubWork_ReturnTaskID = :A3 " +
			"and wst.SubWorkTask_PerformerID is not null " +
			statusClause
	
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return res
		end
		
		list performers = RecArray.ColumnToList(res.value, "PerformerID")
		performers = $KPODDM.cleanList(performers, IntegerType, /*uniqueOnly*/true)
		return $KPODDM.ok(performers)
	end
	
	public function assoc getOrchestraStepPerformersByTaskInfo(object prgCtx, dynamic taskInfo, boolean onlyActive = true)
		record taskInfoRecord
		if $KPODDM.isRecArray(taskInfo)
			taskInfoRecord = taskInfo[1]
		elseif $KPODDM.isRecord(taskInfo)
			taskInfoRecord = taskInfo
		else
			return $KPODDM.ok({})
		end
		
		if !$KPODDM.WorkUtils.isOrchestraStep(taskInfoRecord)
			return $KPODDM.ok({})
		end
	
		if $KPODDM.isEmpty(taskInfoRecord, 'SubWorkTask_WorkID') ||
			$KPODDM.isEmpty(taskInfoRecord, 'SubWorkTask_SubWorkID') ||
			$KPODDM.isEmpty(taskInfoRecord, 'SubWorkTask_TaskID')
	
			return $KPODDM.err("TaskInfo does not contain workflow task identifiers")
		end
	
		return .getOrchestraStepPerformers(
			prgCtx,
			taskInfoRecord.SubWorkTask_WorkID,
			taskInfoRecord.SubWorkTask_SubWorkID,
			taskInfoRecord.SubWorkTask_TaskID,
			true
		)
	end
	
	public function Assoc getParentTaskInfoForSubWorkTask(Object prgCtx, Dynamic taskInfo)
		if $KPODDM.isEmpty(taskInfo) || !($KPODDM.isRecArray(taskInfo) || $KPODDM.isRecord(taskInfo))
			return $KPODDM.err('Argument taskInfo must be record or recarray.')
		end
		
		Record taskInfoData = $KPODDM.isRecArray(taskInfo) ? taskInfo[1] : taskInfo
		
		if $KPODDM.isEmpty(taskInfoData.SubWork_WorkID) || $KPODDM.isEmpty(taskInfoData.SubWork_ReturnSubWorkID) || $KPODDM.isEmpty(taskInfoData.SubWork_ReturnTaskID)
			return $KPODDM.ok()
		end
		
		// Если текущий SubWorkID совпадает с ReturnSubWorkID, то мы не внутри дочернего подмаршрута.
		if taskInfoData.SubWork_SubWorkID == taskInfoData.SubWork_ReturnSubWorkID
			return $KPODDM.ok()
		end
		
		return .getTaskInfo(
			prgCtx,
			taskInfoData.SubWork_WorkID,
			taskInfoData.SubWork_ReturnSubWorkID,
			taskInfoData.SubWork_ReturnTaskID
		)
	end
	
	function assoc finishUserTaskByDisposition(object prgCtx, integer workID, integer subworkid, integer taskid, string disposition = undefined, string comment = undefined, boolean stopBranch = false, boolean forceCleanWLock = false)
		assoc res = $KPODDM.WorkUtils.getTaskInfo(prgCtx, workID, subworkid, taskid)
		if !res.ok
			return res
		end
		record taskInfo = res.value[1]
		assoc data = taskInfo.SUBWORKTASK_USERDATA

		list dispositions = {}
		if $KPODDM.isNotEmpty(data, 'PERMFLAGS') and $KPODDM.isNotEmpty(data.PERMFLAGS, 'Dispositions')
			dispositions = data.PERMFLAGS.Dispositions
		end

		if $KPODDM.isEmpty(disposition) and $KPODDM.isNotEmpty(data, 'PERMFLAGS') and $KPODDM.isNotEmpty(data.PERMFLAGS, 'Dispositions')
			if IsFeature(data.PERMFLAGS, 'DispositionDefault') and IsDefined(data.PERMFLAGS.DispositionDefault)
				disposition = data.PERMFLAGS.Dispositions[data.PERMFLAGS.DispositionDefault]
			end
		end
		if !(disposition in dispositions)
			return $KPODDM.err([KPODDM_ERROR.WorkflowTaskFinishInvalidDisposition], {disposition})
		end

		return $KPODDM.WorkUtils.finishWorkTask(prgCtx, workID, subworkid, taskid, disposition, comment, stopBranch, forceCleanWLock)
	end
	
	public function Assoc finishWorkTask(object prgCtx, integer workId, integer subWorkId, integer taskId, string disposition, string comment = undefined, boolean stopBranch = false, boolean forceCleanWLock = false)
		object wSession = prgCtx.WSession()
		WAPIWORK work = wSession.AllocWork()
	
		dynamic status = WAPI.AccessWork(work, workId, subWorkId)
		if IsError(status)
			WAPI.FreeWork(work)
			$KPODDM.Logger.logError("[finishWorkTask] Failed to access work <%workid%, %subworkid%, %taskid%>, error <%error%> ", assoc{'workid': workId, 'subworkid': subWorkId, 'taskid': taskId, 'error': status})
			return $KPODDM.err([Web_ErrMsg2.CouldNotAccessWork])
		end
	
		integer userId = prgCtx.fUserId
		dynamic res = .setWorkManager(prgCtx, work, workId, userId)
		if !res.ok
			WAPI.FreeWork(work)
			$KPODDM.Logger.logError("[finishWorkTask] Failed to set work manager <%workid%, %subworkid%, %taskid%>, error <%error%> ", assoc{'workid': workId, 'subworkid': subWorkId, 'taskid': taskId, 'error': res.errMsg})
			return $KPODDM.err([KPODDM_ERROR.WorkflowTaskFinishFailed])
		end
		boolean isManager = res.value
	
		Integer flags = WAPI.STARTTASK_FLAG_REEXECUTE | WAPI.STARTTASK_FLAG_NOAUDIT | WAPI.STARTTASK_FLAG_FORTASKDONE
		status = WAPI.StartTask(work, workId, subWorkId, taskId, flags)
		if IsError(status)
			WAPI.FreeWork(work)
			$KPODDM.Logger.logError("[finishWorkTask] Failed to start task <%workid%, %subworkid%, %taskid%>, error <%error%>", assoc{'workid': workId, 'subworkid': subWorkId, 'taskid': taskId, 'error': status})
			return $KPODDM.err([Web_ErrMsg2.CouldNotStartTask])
		end
	
		res = .getTaskInfo(prgCtx, workId, subWorkId, taskId)
		if !res.ok
			WAPI.FreeWork(work)
			$KPODDM.Logger.logError("[finishWorkTask] Failed to get task info <%workid%, %subworkid%, %taskid%>, error <%error%>", assoc{'workid': workId, 'subworkid': subWorkId, 'taskid': taskId, 'error': res.errMsg})
			return $KPODDM.err([KPODDM_ERROR.WorkflowTaskFinishFailed])
		end
		record taskInfo = res.value[1]
	
		res = $WFMain.WAPIPkg.SaveDisposition(prgCtx, work, taskInfo, disposition)
		if !res.ok
			WAPI.FreeWork(work)
			$KPODDM.Logger.logError("[finishWorkTask] Failed to save disposition <%workid%, %subworkid%, %taskid%>, error <%error%>", assoc{'workid': workId, 'subworkid': subWorkId, 'taskid': taskId, 'error': res.errMsg})
			return $KPODDM.err([KPODDM_ERROR.WorkflowTaskFinishFailed])
		end
	
		res = .SaveTaskComment(prgCtx, work, taskInfo, comment)
		if !res.ok
			WAPI.FreeWork(work)
			$KPODDM.Logger.logError("[finishWorkTask] Failed to save task comment <%workid%, %subworkid%, %taskid%>, error <%error%>", assoc{'workid': workId, 'subworkid': subWorkId, 'taskid': taskId, 'error': res.errMsg})
			return $KPODDM.err([KPODDM_ERROR.WorkflowTaskFinishFailed])
		end
	
		if forceCleanWLock // Зачищаем WLock по подмаршруту и маршруту
			res = .cleanWLock(prgCtx, subWorkId)
			if res.ok and workId != subWorkId
				res = .cleanWLock(prgCtx, workId)
			end
		end
	
		if stopBranch
			res = WAPI.TaskDone(work, WAPI.FALSE)
			if IsError(res)
				WAPI.FreeWork(work)
				$KPODDM.Logger.logError("[finishWorkTask] Error. Failed to cancel task for work work for workID = %1", {workId})
				return $KPODDM.err(Str.Format("Error. Failed to cancel task for work work for workID = %1", workId))
			end
		else
			res = $WFMain.WAPIPkg.FinishTask(prgCtx, work, taskInfo)
			if !res.ok
				string errMsg = res.errMsg
				errMsg = $KPODDM.isNotEmpty(res.apiError) ? Str.Format("%1. %2", errMsg, res.apiError) : errMsg
				errMsg = $KPODDM.isNotEmpty(wSession.fErrorMsg) ? Str.Format("%1. %2", errMsg, wSession.fErrorMsg) : errMsg
	
				WAPI.FreeWork(work)
				$KPODDM.Logger.logError("[finishWorkTask] Failed to finish task <%workid%, %subworkid%, %taskid%>, error <%error%>", assoc{'workid': workId, 'subworkid': subWorkId, 'taskid': taskId, 'error': res.errMsg})
				return $KPODDM.err([KPODDM_ERROR.WorkflowTaskFinishFailedWithDetails], {errMsg})
			end
		end
	
		res = .removeWorkManager(prgCtx, work, workId, userId, isManager)
		if !res.ok
			WAPI.FreeWork(work)
			$KPODDM.Logger.logError("[finishWorkTask] Failed to remove work manager <%workid%, %subworkid%, %taskid%, %userId%>, error <%error%>",
				assoc{'workid': workId, 'subworkid': subWorkId, 'taskid': taskId, 'userId': userId, 'error': res.errMsg})
			return $KPODDM.err([KPODDM_ERROR.WorkflowTaskFinishFailed])
		end
		WAPI.FreeWork(work)
	
		return $KPODDM.ok(taskInfo.SubWorkTask_PerformerID)
	end
	
	public function assoc setWorkManager(object prgCtx, object work, integer workId, integer kuafId)
		string query = "insert into WWorkACL (WorkACL_WorkID, WorkACL_RightID, WorkACL_Permissions) " +
						" select :A1, :A2, 1023 " +
						"where not exists(select 1 from WWorkACL where WorkACL_WorkID = :A3 and WorkACL_RightID = :A4)"
	
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {workId, kuafId, workId, kuafId})
		if !res.ok
			return res
		end
		return $KPODDM.ok(res.value == 0)
	end
	
	public function assoc removeWorkManager(object prgCtx, object work, integer workId, integer kuafId, boolean isManager = false)
		if isManager
			return $KPODDM.ok()
		end
	
		string query = "delete from WWorkACL " +
			"where WorkACL_WorkID = :A1 and WorkACL_RightID = :A2 and WorkACL_Permissions = 1023"
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {workId, kuafId})
		return res
	end
	
	public function assoc saveTaskComment(object prgCtx, WAPIWORK work, record taskInfo, string comment)
		assoc res = $KPODDM.WorkUtils.GetPackagesFromTaskRec(prgCtx, taskInfo)
		if !res.ok
			return res
		end
		RecArray packages = res.value
	
		res = $WFMain.WAPIPkg._SaveComment(prgCtx, taskInfo, packages, work, comment)
		return res
	end
	
	public function assoc cleanWLock(object prgCtx, integer workId)
		string query = 'delete from WLock where WLock_WorkID = :workId'
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {workId})
	
		if !res.ok
			$KPODDM.Logger.logError('Failed to clean wlock. Error:', {res.errMsg})
			return $KPODDM.err([KPODDM_ERROR.WorkflowUnlockFailed])
		end
		return res
	end
	
	public function Assoc stopWork(object prgCtx, integer workId, string comment = undefined, boolean markTasksAsUnready = false)
		// TODO replace on function getWorkflowRecord(prgCtx, workid) ?
		assoc res = .getWorkStatus(prgCtx, workId)
		if !res.ok
			return res
		end

		integer workStatus = res.value
		if workStatus != WAPI.WORK_STATUS_EXECUTING
			return $KPODDM.err("[stopWork] Workflow cannot be stopped. WorkID = %1, current status = %2", {workId, workStatus})
		end

		object wSession = prgCtx.WSession()
		WAPIWORK work = wSession.AllocWork()

		dynamic status = WAPI.AccessWork(work, workId, workId)
		if IsError(status)
			WAPI.FreeWork(work)
			return $KPODDM.err("Error. Failed to access work for WorkID = %1. %2", {workId, Error.ErrorToString(status)})
		end

		res = .getWorkActiveTasks(prgCtx, workId)
		if !res.ok
			goto ret
		end
		recarray tasks = res.value
		
		record task
		for task in tasks
			continueif IsUndefined(task.SUBWORKTASK_PERFORMERID) || task.SUBWORKTASK_PERFORMERID <= 0

			res = .getTaskInfo(prgCtx, workId, task.SubWorkTask_SubWorkID, task.SubWorkTask_TaskID)
			if !res.ok
				goto ret
			end
			record taskInfo = res.value[1]

			if markTasksAsUnready
				res = .markTaskAsUnready(prgCtx, taskInfo)
				if !res.ok
					goto ret
				end
			end

			if $KPODDM.isNotEmpty(comment)
				res = .SaveTaskComment(prgCtx, work, taskInfo, comment)
				if !res.ok
					goto ret
				end
			end
		end

		status = WAPI.StopWork(work, workId)
		if IsError(status)
			res = $KPODDM.err("Error. Failed to stop workflow by WorkID = %1. %2", {workId, Error.ErrorToString(status)})
			goto ret
		end

		res = .StopAllSubWork(prgCtx, workId)

		ret:
		if isDefined(work)
			WAPI.FreeWork(work)
		end

		if !res.ok
			return res
		end

		return $KPODDM.ok(status)
	end

	public function Assoc archiveWork(object prgCtx, integer workId)
		assoc res = .getWorkStatus(prgCtx, workId)
		if !res.ok
			return res
		end
		integer workStatus = res.value

		if workStatus == WAPI.WORK_STATUS_ARCHIVED
			return $KPODDM.err("[archiveWork] Workflow is already archived. WorkID = %1", {workId})
		end

		if workStatus != WAPI.WORK_STATUS_STOPPED && workStatus != WAPI.WORK_STATUS_DONE
			return $KPODDM.err("[archiveWork] Workflow cannot be archived. WorkID = %1, current status = %2", {workId, workStatus})
		end

		object wSession = prgCtx.WSession()
		WAPIWORK work = wSession.AllocWork()

		dynamic status = WAPI.AccessWork(work, workId, workId)
		if IsError(status)
			WAPI.FreeWork(work)
			return $KPODDM.err("Error. Failed to access work for WorkID = %1. %2", {workId, Error.ErrorToString(status)})
		end

		status = WAPI.ArchiveWork(work, workId)
		if IsError(status)
			WAPI.FreeWork(work)
			return $KPODDM.err("Error. Failed to archive workflow by WorkID = %1. %2", {workId, Error.ErrorToString(status)})
		end

		res = .StopAllSubWork(prgCtx, workId)
		if !res.ok
			return res
		end

		if isDefined(work)
			WAPI.FreeWork(work)
		end

		return $KPODDM.ok(status)
	end

	public function Assoc deleteWork(object prgCtx, integer workId)
		assoc res = .getWorkStatus(prgCtx, workId)
		if !res.ok
			return res
		end
		integer workStatus = res.value

		if workStatus == WAPI.WORK_STATUS_EXECUTING || workStatus == WAPI.WORK_STATUS_SUSPENDED
			return $KPODDM.err("[deleteWork] Active workflow cannot be deleted. WorkID = %1, current status = %2", {workId, workStatus})
		end

		if workStatus != WAPI.WORK_STATUS_STOPPED &&
			workStatus != WAPI.WORK_STATUS_ARCHIVED &&
			workStatus != WAPI.WORK_STATUS_DONE

			return $KPODDM.err("[deleteWork] Workflow cannot be deleted. WorkID = %1, current status = %2", {workId, workStatus})
		end

		object wSession = prgCtx.WSession()
		WAPIWORK work = wSession.AllocWork()

		dynamic status = WAPI.AccessWork(work, workId, workId)
		if IsError(status)
			WAPI.FreeWork(work)
			return $KPODDM.err("Error. Failed to access work for WorkID = %1. %2", {workId, Error.ErrorToString(status)})
		end

		status = WAPI.DeleteWork(work, workId)
		if IsError(status)
			WAPI.FreeWork(work)
			return $KPODDM.err("Error. Failed to delete workflow by WorkID = %1. %2", {workId, Error.ErrorToString(status)})
		end

		if isDefined(work)
			WAPI.FreeWork(work)
		end

		return $KPODDM.ok(status)
	end

	public function Assoc stopAndArchiveWork(object prgCtx, integer workId, string comment = undefined, boolean markTasksAsUnready = false)
		assoc res = .getWorkStatus(prgCtx, workId)
		if !res.ok
			return res
		end
		integer workStatus = res.value

		if workStatus == WAPI.WORK_STATUS_EXECUTING
			res = .stopWork(prgCtx, workId, comment, markTasksAsUnready)
			if !res.ok
				return res
			end

			return .archiveWork(prgCtx, workId)
		end

		if workStatus == WAPI.WORK_STATUS_STOPPED || workStatus == WAPI.WORK_STATUS_DONE
			return .archiveWork(prgCtx, workId)
		end

		if workStatus == WAPI.WORK_STATUS_ARCHIVED
			return $KPODDM.err("[stopAndArchiveWork] Workflow is already archived. WorkID = %1", {workId})
		end

		return $KPODDM.err("[stopAndArchiveWork] Workflow cannot be stopped and archived. WorkID = %1, current status = %2", {workId, workStatus})
	end

	public function Assoc stopAndDeleteWork(object prgCtx, integer workId, string comment = undefined, boolean markTasksAsUnready = false)
		assoc res = .getWorkStatus(prgCtx, workId)
		if !res.ok
			return res
		end
		integer workStatus = res.value

		if workStatus == WAPI.WORK_STATUS_EXECUTING
			res = .stopWork(prgCtx, workId, comment, markTasksAsUnready)
			if !res.ok
				return res
			end

			return .deleteWork(prgCtx, workId)
		end

		if workStatus == WAPI.WORK_STATUS_STOPPED ||
			workStatus == WAPI.WORK_STATUS_ARCHIVED ||
			workStatus == WAPI.WORK_STATUS_DONE

			return .deleteWork(prgCtx, workId)
		end

		return $KPODDM.err("[stopAndDeleteWork] Workflow cannot be stopped and deleted. WorkID = %1, current status = %2", {workId, workStatus})
	end

	public function Assoc stopWorkWithCompletionAction(object prgCtx, integer workId, string comment = undefined, boolean markTasksAsUnready = false)
		assoc res = .loadMapInfo(prgCtx, workId, workId)
		if !res.ok
			return res
		end
		string completionAction = "none"

		if $KPODDM.isNotEmpty(res.value, "mapinfo") && $KPODDM.isNotEmpty(res.value.mapinfo, "flags")
			integer mapFlags = $KPODDM.convertValue(res.value.mapinfo.flags, IntegerType)
			completionAction = .getCompletionActionByMapFlags(mapFlags)
		end

		if completionAction == "archive"
			return .stopAndArchiveWork(prgCtx, workId, comment, markTasksAsUnready)
		end

		if completionAction == "delete"
			return .stopAndDeleteWork(prgCtx, workId, comment, markTasksAsUnready)
		end

		return .stopWork(prgCtx, workId, comment, markTasksAsUnready)
	end

	public function assoc getWorkActiveTasks(object prgCtx, integer workId)
		string hierarchyQuery = $KPODDM.SQLUtils.getHierarchyClause("tasks", "SubWorkTask_SubWorkID", "SubWork_ReturnSubWorkID", "SubWork_ReturnSubWorkID = 0")
		string query = Str.Format("with tasks as (" +
			"	select * from WSubWorkTask t " +
			"	left join WSubWork wsw on t.SubWorkTask_WorkID = wsw.SubWork_WorkID and t.SubWorkTask_SubWorkID = wsw.SubWork_SubWorkID " +
			"	left join WWork ww on ww.Work_WorkID = wsw.SubWork_WorkID " +
			"	left join WMapTask wmt on wmt.MapTask_MapID = wsw.SubWork_MapID and wmt.MapTask_TaskID = t.SubWorkTask_TaskID " +
			"	where t.SubWorkTask_WorkID = :A1 and t.SubWorkTask_Status in (2,3,4,5) " + // TODO - fix magic numbers
			"and %1 <= getdate() " +
			"), " +
			hierarchyQuery +
			"select t.* from tasks t " +
			"join hierarchy_data hd on hd.node_id = t.SubWorkTask_SubWorkID " +
			"order by hd.hierarchy_level desc", $KPODDM.SQLUtils.getIsNullClause("wmt.MapTask_StartDate", "getdate()"))

		assoc res = $KPODDM.SQLUtils.ExecSQL(prgCtx, query, false, {workId})
		return res
	end

	public function Assoc markTaskAsUnready(object prgCtx, record taskInfo)
		string sqlStr = Str.Format("update WSubWorkTask set SubWorkTask_Status = 1 " +
			"where SubWorkTask_WorkID = %1 and SubWorkTask_SubWorkID = %2 " +
				"and SubWorkTask_TaskID = %3",
			taskInfo.SubWorkTask_WorkID, taskInfo.SubWorkTask_SubWorkID, taskInfo.SubWorkTask_TaskID)
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, sqlStr)
		return res
	end

	// Must be used after work stopped or archived
	public function assoc StopAllSubWork(object prgCtx, integer workId = undefined)
		//Найти подмаршруты остановленных/заархивированных маршрутов, которые необходимо остановить
		string query = "select wsw.SubWork_WorkID as work_id, wsw.SubWork_SubWorkID as subwork_id " +
					   "from WWork ww "+
					   "join WSubWork wsw on wsw.SubWork_WorkID = ww.Work_WorkID and wsw.SubWork_WorkID != wsw.SubWork_SubWorkID " +
							"and wsw.SubWork_Status != :A1 "+
					   "where ww.Work_Status in (:A2, :A3)"
		list params = {WAPI.SUBWORK_STATUS_DONE, WAPI.WORK_STATUS_STOPPED, WAPI.WORK_STATUS_ARCHIVED}
		
		//Для конкретного маршрута, иначе для всех маршрутов в системе
		if isDefined(workId)
			query += " and ww.Work_WorkID = :A4"
			params = {@params, workId}
		end
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return res
		end
		recArray unfinishedSubworks = res.value
		
		record task
		for task in unfinishedSubworks
			//Обновить статус подмаршрута
			query = "update WSubWork " +
				"set SubWork_Status = :A1 " +
				"where SubWork_WorkID = :A2 " +
					"and SubWork_SubWorkID = :A3"
			params = {WAPI.SUBWORK_STATUS_DONE, task.work_id, task.subwork_id}
			
			res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
			if !res.ok
				return res
			end
			
			query = "update WSubWorkTask set SubWorkTask_Status = :A1 where SubWorkTask_WorkID = :A2 and SubWorkTask_SubWorkID = :A3 and SubWorkTask_Status in (:A4,:A5)"
			params = {WAPI.SUBWORKTASK_STATUS_KILLED, task.work_id, task.subwork_id, WAPI.SUBWORKTASK_STATUS_READY, WAPI.SUBWORKTASK_STATUS_WAITING}
			
			res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
			if !res.ok
				return res
			end
		end

		return $KPODDM.ok()
	end

	function assoc loadMapInfo(object prgCtx, integer workId, integer subWorkId)
		assoc res = .getWFObjMapID(prgCtx, workId, subWorkId)
		if !res.ok
			return $KPODDM.err('[LoadMapInfo] Failed to get map object id by workId: %1 and subworkId %2. Error: %3', {workId, subWorkId, res.ErrMsg})
		end
		integer mapId = res.value

		res = $WFMain.MapStoragePkg.GetHolderByID(prgCtx, mapId)
		if !res.ok
			return $KPODDM.err('[LoadMapInfo] Error get holder for nodeid: %1. Error: %2', {mapId, res.ErrMsg})
		end

		DAPINODE holder = res.Holder
		if holder.pSUBTYPE != $TypeWFMap
			return $KPODDM.err('[LoadMapInfo] ID <%1> is no worlflow map', {mapId})
		end

		DAPIVERSION version = DAPI.GetVersion(holder, DAPI.VERSION_GET_CURRENT)
		if IsError(version)
			return $KPODDM.err('[LoadMapInfo] Error get version for nodeid: %1', {mapId})
		end

		res = $WFMAIN.MapStoragePkg.LoadMap(prgCtx, {holder, version}, false)
		if !res.ok
			return $KPODDM.err('[LoadMapInfo] Error loadMap nodeid: %1. Error: %2', {mapId, res.ErrMsg})
		end

		return $KPODDM.ok(res.mapRec)
	end
		
	public function assoc getWFObjMapID(object prgCtx, integer workId, integer subWorkId = undefined)
		subWorkId = $KPODDM.ifNull(subWorkId, workId)
		string query = "select m.Map_MapObjID from WSubWork w " +
					"join WMap m on m.Map_MapID = w.SubWork_MapID " +
					"where w.SubWork_WorkID = :A1 " +
						"and w.SubWork_SubWorkID = :A2 " +
						"and m.Map_MapObjID is not null"

		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {workId, subWorkId})
		if !res.ok
			return res
		end

		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err([KPODDM_ERROR.WorkflowInitMapIDNotFound], {workID})
		end
		integer mapObjID = res.value[1][1]
		return $KPODDM.ok(mapObjID)
	end

	public function boolean hasMapFlag(integer flags, integer flag)
		if isUndefined(flags) || isUndefined(flag)
			return false
		end
		return (flags & flag) == flag
	end

	public function string getCompletionActionByMapFlags(integer flags)
		if .hasMapFlag(flags, WAPI.MAP_FLAG_DELETEONCOMPLETE)
			return "delete"
		end
		if .hasMapFlag(flags, WAPI.MAP_FLAG_ARCHIVEONCOMPLETE)
			return "archive"
		end
		return "none"
	end

	public function Assoc getWorkStatus(object prgCtx, integer workId)
		assoc res = $WFMain.WAPIPkg.GetMapStatusInfo(prgCtx, workId, workId)
		if !res.ok
			return res
		end

		if $KPODDM.isEmpty(res, "workRec") || $KPODDM.isEmpty(res.workRec, "Work_Status")
			return $KPODDM.err("[getWorkStatus] Failed to get Work_Status for WorkID = %1", {workId})
		end

		return $KPODDM.ok(res.workRec.Work_Status)
	end
	
	public function String getWorkStatusCode(Integer workStatus)
		if workStatus == WAPI.WORK_STATUS_ARCHIVED
			return "archived"
		end
		if workStatus == WAPI.WORK_STATUS_STOPPED
			return "stopped"
		end
		if workStatus == WAPI.WORK_STATUS_DONE
			return "done"
		end
		if workStatus == WAPI.WORK_STATUS_SUSPENDED
			return "suspended"
		end
		if workStatus == WAPI.WORK_STATUS_EXECUTING
			return "executing"
		end
		return "unknown"
	end

	public function boolean isWorkExecuting(integer workStatus)
		return workStatus == WAPI.WORK_STATUS_EXECUTING
	end

	public function boolean isWorkStopped(integer workStatus)
		return workStatus == WAPI.WORK_STATUS_STOPPED
	end

	public function boolean isWorkArchived(integer workStatus)
		return workStatus == WAPI.WORK_STATUS_ARCHIVED
	end

	public function boolean isWorkDone(integer workStatus)
		return workStatus == WAPI.WORK_STATUS_DONE
	end
	
	public function assoc setWFTaskDueDate(object prgCtx, integer workId, integer subWorkId, integer taskId, date dueDate)
		if isUndefined(dueDate)
			return $KPODDM.err("[setWFTaskDueDate] Due date is undefined. WorkID: %1, SubWorkID: %2, TaskID: %3", {workId, subWorkId, taskId})
		end
	
		list params = {dueDate, dueDate, workId, subWorkId, taskId}
		string query = "update WSubWorkTask set " +
				"SubWorkTask_DateDue_Min = :A1, " +
				"SubWorkTask_DateDue_Max = :A2 " +
			"where SubWorkTask_WorkID = :A3 " +
				"and SubWorkTask_SubWorkID = :A4 " +
				"and SubWorkTask_TaskID = :A5 "
	
		assoc res = $KPODDM.SQLUtils.getBindClauseFromList("SubWorkTask_Status",
			{
				WAPI.SUBWORKTASK_STATUS_READY,
				WAPI.SUBWORKTASK_STATUS_WAITING,
				WAPI.SUBWORKTASK_STATUS_STARTED,
				WAPI.SUBWORKTASK_STATUS_EXECUTING
			  },
			params
		)
		if !res.ok
			return res
		end
		query += res.value.clause
		params = res.value.params
	
		res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return res
		end
	
		return $KPODDM.ok(res.value)
	end

	private function _test(dynamic res = undefined, object prgCtx = $SSCommon.Utils.getAdminPrgCtx())
//		list attrNames = $KPODDM.ReplaceSubstringInListStringValues({'Project Name', 'Contractor Name', 'Contract Number', 'DDM Matrix status'}, " ", "_")
//		integer workID = 11666458
//		integer subWorkID = workID
//		res = $KPODDM.WorkUtils.GetWorkAttrValues(prgCtx, /*work*/undefined, workID, subWorkID, attrNames)

		integer workID = 11693119
		integer subWorkID = workID
//		integer taskid = 0 // taskData	E648871951	Error	
		integer taskid = 1
		res = .getTaskAttachmentsFolder(prgCtx, workid, subworkid, taskid)

		echo(res)
	end
end
