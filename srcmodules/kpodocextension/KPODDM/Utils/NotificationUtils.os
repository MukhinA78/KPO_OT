package KPODDM::Utils

public Object NotificationUtils inherits KPODDM::KPODDMRoot
	
	public function String GetOtcsURL(Object prgCtx)
		Assoc res = $KPODDM.Utils.getKIniSettings(prgCtx, "KPODDM", "OtcsURL")
		if res.ok && $KPODDM.isString(res.value)
			return res.value
		end
		
		res = $LLAGENT.Utils.ConfigLoad(prgCtx.fDBConnect.fConnection, 100)
		if $KPODDM.isNotEmpty(res, "URL")
			return res.URL
		end
		
		String otcsURL = $KPONOTIFICATIONS.Utils.getFrontURL()
		if $KPODDM.isNotEmpty(otcsURL)
			return otcsURL
		end
		
		otcsURL = $Kernel.SystemPreferences.GetPref('general', 'Server', undefined)
		return $KPODDM.ifNULL(otcsURL, "")
	end

	public function Assoc GetTemplateData(Object prgCtx, String notificationTemplateId)
		if $KPODDM.isEmpty(notificationTemplateId)
			return $KPODDM.err("Notification template id is empty.")
		end
		
		String query = "select Subject, Message from SSEmailTemplates where TemplateID = :A1"
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {notificationTemplateId})
		if !res.ok
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err("Notification template not found: %1", {notificationTemplateId})
		end
		return $KPODDM.ok(Assoc.FromRecord(res.value[1]))
	end
	
	public function Assoc BuildTagDataForDDMNotify(
		Object prgCtx,
		Assoc attrsValues,
		Dynamic taskInfo = undefined,
		Assoc advancedTagData = assoc{}, // TODO - maybe it's no more actual
		Boolean force = false,
		Dynamic requiredTagNames = undefined
	)
		Assoc logContext = $KPODDM.Utils.PrepareNotifyLogContext(assoc{"SOURCE": "BuildTagDataForDDMNotify", "ATTRSVALUES": attrsValues})
		
		Boolean needProjectName = .NeedTag(requiredTagNames, "KPODDM_ProjectName")
		Boolean needDDMId = .NeedTag(requiredTagNames, "KPODDM_DDMId")
		Boolean needOtcsUrl = .NeedTag(requiredTagNames, "KPODDM_OtcsUrl")
		Boolean needMatrixLink = .NeedTag(requiredTagNames, "KPODDM_MatrixLink")
		Boolean needTaskLink = .NeedTag(requiredTagNames, "KPODDM_TaskLink")
		Boolean needTaskTitle = .NeedTag(requiredTagNames, "KPODDM_TaskTitle")
		Boolean needDueDate = .NeedTag(requiredTagNames, "KPODDM_DueDate")
		Boolean needAssigneeNameFormatted = .NeedTag(requiredTagNames, "KPODDM_AssigneeNameFormatted")
		Boolean needDLENameFormatted = .NeedTag(requiredTagNames, "KPODDM_DLENameFormatted")
		Boolean needEISNameFormatted = .NeedTag(requiredTagNames, "KPODDM_EISNameFormatted")
		
		Boolean needTaskInfoData = needTaskLink || needTaskTitle || needDueDate || needAssigneeNameFormatted || needDLENameFormatted
		Boolean needDDMData = needProjectName || needDDMId || needMatrixLink || needDLENameFormatted || needEISNameFormatted
		
		String emptyValue = "-"
		Assoc tagData = assoc{}
		if needProjectName
			tagData.("KPODDM_ProjectName") = emptyValue
		end
		if needDDMId
			tagData.("KPODDM_DDMId") = emptyValue
		end
		if needOtcsUrl
			tagData.("KPODDM_OtcsUrl") = .GetOtcsURL(prgCtx)
		end
		if needMatrixLink
			tagData.("KPODDM_MatrixLink") = emptyValue
		end
		if needTaskLink
			tagData.("KPODDM_TaskLink") = emptyValue
		end
		if needTaskTitle
			tagData.("KPODDM_TaskTitle") = emptyValue
		end
		if needDueDate
			tagData.("KPODDM_DueDate") = emptyValue
		end
		if needAssigneeNameFormatted
			tagData.("KPODDM_AssigneeNameFormatted") = emptyValue
		end
		if needDLENameFormatted
			tagData.("KPODDM_DLENameFormatted") = emptyValue
		end
		if needEISNameFormatted
			tagData.("KPODDM_EISNameFormatted") = emptyValue
		end
		
		Assoc res
		if needTaskInfoData && $KPODDM.isNotEmpty(taskInfo) && ($KPODDM.isRecArray(taskInfo) || $KPODDM.isRecord(taskInfo))
			Assoc taskInfoData = $KPODDM.isRecArray(taskInfo) ? Assoc.FromRecord(taskInfo[1]) : Assoc.FromRecord(taskInfo)
			
			if needTaskLink
				tagData.("KPODDM_TaskLink") = Str.Format("/app/processes/%1/%2/%3",
					$KPODDM.ifNULL(taskInfoData.SubWork_WorkID, ""),
					$KPODDM.ifNULL(taskInfoData.SubWork_SubWorkID, ""),
					$KPODDM.ifNULL(taskInfoData.SubWorkTask_TaskID, "")
				)
			end
			
			if needTaskTitle
				tagData.("KPODDM_TaskTitle") = $KPODDM.ifNULL(taskInfoData.SubWorkTask_Title, emptyValue)
			end
			
			if needDueDate
				tagData.("KPODDM_DueDate") = $KPODDM.isDate(taskInfoData.SubWork_DateDue_Min) ? Date.DateToString(taskInfoData.SubWork_DateDue_Min, '%d/%m/%Y') : emptyValue
			end
			
			if needAssigneeNameFormatted
				res = $KPODDM.WorkUtils.getPerformerId(taskInfo)
				if res.ok
					Integer assigneeKuafId = res.value
					
					res = .GetKuafNameFormatted(prgCtx, assigneeKuafId)
					if res.ok
						tagData.("KPODDM_AssigneeNameFormatted") = $KPODDM.ifNULL(res.value, emptyValue)
					else
						$KPODDM.Logger.logError("[%SOURCE%] GetKuafNameFormatted, attrsValues '%ATTRSVALUES%', error: %MSG%", $KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg}))
						if force
							return res
						end
					end
				else
					$KPODDM.Logger.logError("[%SOURCE%] getPerformerId, attrsValues '%ATTRSVALUES%', error: %MSG%", $KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg}))
					if force
						return res
					end
				end
			end
		end
		
		if needDDMData
			// Resolve DDM by unique keys
			Assoc DDMUniqueKeys = assoc{
				"ProjectID" : attrsValues.ProjectID,
				"ContractorID" : attrsValues.ContractorID,
				"ContractID" : attrsValues.ContractID
			}
			$KPODDM.UnexpandAssocValues(DDMUniqueKeys, IntegerType, /*makeCopy*/false)
			
			res = $KPODDM.DDMUtils.GetDDMData(prgCtx, /*DDMID*/undefined, /*needDocs*/false, DDMUniqueKeys)
			if res.ok
				Assoc DDMData = res.value
				
				if needProjectName
					tagData.("KPODDM_ProjectName") = $KPODDM.ifNULL(DDMData.ProjectName, emptyValue)
				end
				
				if needDDMId
					tagData.("KPODDM_DDMId") = $KPODDM.DDMWorkUtils.createDDMIdTitle(/*requestData*/assoc{}, DDMData)
				end
				
				if needMatrixLink
					tagData.("KPODDM_MatrixLink") = $KPODDM.DDMWorkUtils.createDDMIdURL(DDMData, /*includeOtcsPart*/false)
				end
				
				if needEISNameFormatted
					res = .GetKuafNameFormatted(prgCtx, DDMData.AuthorID)
					if res.ok
						tagData.("KPODDM_EISNameFormatted") = $KPODDM.ifNULL(res.value, emptyValue)
					else
						$KPODDM.Logger.logError("[%SOURCE%] GetKuafNameFormatted, attrsValues '%ATTRSVALUES%', error: %MSG%", $KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg}))
						if force
							return res
						end
					end
				end
				
				if needDLENameFormatted && $KPODDM.isNotEmpty(taskInfo)
					res = .GetDLEKuafNamesFormattedByTaskInfo(prgCtx, DDMData, taskInfo)
					if res.ok
						tagData.("KPODDM_DLENameFormatted") = $KPODDM.ifNULL(res.value, emptyValue)
					else
						$KPODDM.Logger.logError("[%SOURCE%] GetDLEKuafNamesFormattedByTaskInfo, attrsValues '%ATTRSVALUES%', error: %MSG%", $KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg}))
						if force
							return res
						end
					end
				end
			else
				$KPODDM.Logger.logError("[%SOURCE%] GetDDMData, attrsValues '%ATTRSVALUES%', error: %MSG%", $KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg}))
				if force
					return res
				end 
			end
		end
		
		if $KPODDM.isNotEmpty(advancedTagData)
			String advancedTagName
			for advancedTagName in Assoc.Keys(advancedTagData)
				if .NeedTag(requiredTagNames, advancedTagName)
					tagData.(advancedTagName) = advancedTagData.(advancedTagName)
				end
			end
		end
		
		return $KPODDM.ok(tagData)
	end
	
	public function Assoc BuildTagDataForDDMNotifyByTaskInfo(
		Object prgCtx,
		Dynamic taskInfo,
		Assoc advancedTagData = assoc{},
		Boolean force = false,
		Dynamic requiredTagNames = undefined
	)
		if $KPODDM.isEmpty(taskInfo) || !($KPODDM.isRecArray(taskInfo) || $KPODDM.isRecord(taskInfo))
			return $KPODDM.err("Argument taskInfo must be record or recarray.")
		end
		
		Assoc taskInfoData = $KPODDM.isRecArray(taskInfo) ? Assoc.FromRecord(taskInfo[1]) : Assoc.FromRecord(taskInfo)
		
		Integer workID = taskInfoData.SubWork_WorkID
		Integer subWorkID = taskInfoData.SubWork_SubWorkID
		
		Assoc res = $KPODDM.DDMWorkUtils.GetPreparedDDMAttrsFromWF(prgCtx, workID, subWorkID)
		if !res.ok
			return res
		end
		
		return .BuildTagDataForDDMNotify(prgCtx, res.value, taskInfo, advancedTagData, force, requiredTagNames)
	end
	
	public function Assoc TagTemplateDataForDDMNotify(
		Object prgCtx,
		Assoc templateData,
		Assoc attrsValues,
		Dynamic taskInfo = undefined,
		Assoc advancedTagData = assoc{}
	)
		List requiredTagNames = .GetRequiredDDMNotifyTagNamesFromTemplate(templateData, advancedTagData)
		if $KPODDM.isEmpty(requiredTagNames)
			return $KPODDM.ok(templateData)
		end
		
		Assoc res = .BuildTagDataForDDMNotify(
			prgCtx,
			attrsValues,
			taskInfo,
			advancedTagData,
			/*force*/false,
			requiredTagNames
		)
		if !res.ok
			return res
		end
		
		Assoc tagData = res.value
		
		templateData.subject = .ReplaceTags(templateData.subject, tagData)
		templateData.message = .ReplaceTags(templateData.message, tagData)
		
		return $KPODDM.ok(templateData)
	end
	
	private function List GetSupportedDDMNotifyTagNames()
		return {
			"KPODDM_ProjectName",
			"KPODDM_DDMId",
			"KPODDM_OtcsUrl",
			"KPODDM_MatrixLink",
			"KPODDM_TaskLink",
			"KPODDM_TaskTitle",
			"KPODDM_DueDate",
			"KPODDM_AssigneeNameFormatted",
			"KPODDM_DLENameFormatted",
			"KPODDM_EISNameFormatted"
		}
	end
	
	private function Boolean NeedTag(Dynamic requiredTagNames, String tagName)
		if $KPODDM.isEmpty(requiredTagNames)
			return true
		end
		
		Dynamic requiredTagName
		for requiredTagName in requiredTagNames
			if Str.String(requiredTagName) == tagName
				return true
			end
		end
		return false
	end
	
	private function Boolean TemplateHasTag(String text, String tagName)
		if $KPODDM.isEmpty(text) || $KPODDM.isEmpty(tagName)
			return false
		end
		
		String marker = "%" + tagName + "%"
		return text != Str.ReplaceAll(text, marker, "")
	end
	
	public function List GetRequiredDDMNotifyTagNamesFromTemplate(Assoc templateData, Assoc advancedTagData = assoc{})
		List supportedTagNames = .GetSupportedDDMNotifyTagNames()
		
		if $KPODDM.isNotEmpty(advancedTagData)
			supportedTagNames = {@supportedTagNames, @Assoc.Keys(advancedTagData)}
		end
		
		supportedTagNames = $KPODDM.cleanList(supportedTagNames, StringType, /*uniqueOnly*/true)
		
		String subject = $KPODDM.ifNULL(templateData.subject, "")
		String message = $KPODDM.ifNULL(templateData.message, "")
		
		List requiredTagNames
		String tagName
		for tagName in supportedTagNames
			if .TemplateHasTag(subject, tagName) || .TemplateHasTag(message, tagName)
				requiredTagNames = {@requiredTagNames, tagName}
			end
		end
		return $KPODDM.cleanList(requiredTagNames, StringType, /*uniqueOnly*/true)
	end
	
	public function String ReplaceTags(String message, Assoc replacementTags)
		if $KPODDM.isEmpty(message) || $KPODDM.isEmpty(replacementTags)
			return message
		end
		
		String key
		for key in Assoc.Keys(replacementTags)
			String tagVal = Str.String(replacementTags.(key))
			message = Str.ReplaceAll(message, "%" + key + "%", tagVal)
		end
		
		return message
	end
	
	public function String GetMailSender(Object prgCtx)
		Dynamic kiniMailSender = $KPODDM.Utils.getKIniSettings(prgCtx, "KPODDM", "DDMMailSender", /*force*/false).value
		return $KPODDM.isNotEmpty(kiniMailSender) ? Str.String(kiniMailSender) : "ecmsupport@kpo.kz"
	end
	
	public function List NormalizeEmails(List emails)
		emails = $KPODDM.cleanList(emails, StringType, /*uniqueOnly*/true)
		
		Object emailChecker = $WEBDSP.RequestHandlerSubsystem.GetItem('multifile.ZipEmailMulti2')
		return emailChecker.CheckEmailAddresses(emails) // includes trimming
	end
	
	public function Assoc GetKuafNameFormatted(Object prgCtx, Integer kuafID)
		if $KPODDM.isEmpty(kuafID)
			return $KPODDM.ok("")
		end
		
		Assoc res = $KPODDM.Utils.getKuafRecordDefinition(prgCtx, kuafID)
		if !res.ok
			return res
		end
		
		Assoc kuafData = res.value
		return $KPODDM.ok($KPODDM.ifNULL(kuafData.name_formatted, ""))
	end
	
	public function Assoc GetKuafNamesFormatted(Object prgCtx, List kuafIDs, String delimiter = ", ")
		if $KPODDM.isEmpty(kuafIDs)
			return $KPODDM.ok("")
		end
		
		kuafIDs = $KPODDM.cleanList(kuafIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		List names
		Integer kuafID
		for kuafID in kuafIDs
			Assoc res = .GetKuafNameFormatted(prgCtx, kuafID)
			if !res.ok
				return res
			end
			
			continueif $KPODDM.isEmpty(res.value)
			names = {@names, res.value}
		end
		
		if $KPODDM.isEmpty(names)
			return $KPODDM.ok("")
		end
		
		return $KPODDM.ok(Str.Join(names, delimiter))
	end
	
	private function Assoc GetDLEKuafNamesFormattedByTaskInfo(Object prgCtx, Assoc DDMData, Dynamic taskInfo)
		if $KPODDM.isEmpty(DDMData, "ProjectID") || $KPODDM.isEmpty(DDMData, "DDMID")
			return $KPODDM.ok("")
		end
		
		if $KPODDM.isEmpty(taskInfo) || !($KPODDM.isRecArray(taskInfo) || $KPODDM.isRecord(taskInfo))
			return $KPODDM.ok("")
		end
		
		Assoc res = $KPODDM.WFRoleTaskAssignmentUtils.GetDLEUserIDsByTaskInfo(
			prgCtx,
			DDMData,
			taskInfo,
			$KPODDM.DDMWorkUtils.SelectingRolesOfDDMEngineersStepTypeName
		)
		if !res.ok
			return res
		end
		
		List dleUserIDs = res.value
		dleUserIDs = $KPODDM.cleanList(dleUserIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		if $KPODDM.isEmpty(dleUserIDs)
			return $KPODDM.ok("")
		end
		
		return .GetKuafNamesFormatted(prgCtx, dleUserIDs)
	end
	
	public function Assoc SendDDMNotification(
		Object prgCtx,
		Assoc attrsValues,
		List recipientsEmails,
		Assoc additionalParams = assoc{},
		Dynamic taskInfo = undefined,
		Assoc advancedTagData = assoc{},
		Assoc logContext = assoc{}
	)
		logContext = $KPODDM.Utils.PrepareNotifyLogContext(logContext)
		
		// Normalize recipients
		recipientsEmails = .NormalizeEmails(recipientsEmails)
		
		if $KPODDM.isEmpty(recipientsEmails)
			$KPODDM.Logger.logInfo(
				"[%SOURCE%] recipientsEmails is empty, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%'",
				logContext
			)
			return $KPODDM.ok()
		end
		
		// Get sender and template id
		String sender = .GetMailSender(prgCtx)
		String notificationTemplateId = $KPODDM.ifNULL(additionalParams.notificationTemplateId, "")
		
		// Load and tag template
		Assoc res = .GetTemplateData(prgCtx, notificationTemplateId)
		if !res.ok
			$KPODDM.Logger.logError(
				"[%SOURCE%] GetTemplateData, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
			return res
		end
		Assoc templateData = res.value
		
		res = .TagTemplateDataForDDMNotify(prgCtx, templateData, attrsValues, taskInfo, advancedTagData)
		if !res.ok
			$KPODDM.Logger.logError(
				"[%SOURCE%] TagTemplateDataForDDMNotify, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
			return res
		end
		Assoc taggedTemplateData = res.value
		
		String notificationSubject = taggedTemplateData.subject
		String notificationBody = taggedTemplateData.message
		
		// Log final payload
		if additionalParams.logSendMessageData
			$KPODDM.Logger.logInfo(
				"[%SOURCE%] sendMessage, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', data:%EOL%" +
				"[sender]: %SENDER%%EOL%" +
				"[recipientsEmails]: %RECIPIENTSEMAILS%%EOL%" +
				"[notificationSubject]: %NOTIFICATIONSUBJECT%%EOL%" +
				"[notificationBody]: %NOTIFICATIONBODY%%EOL%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{
					"EOL": Str.EOL(),
					"SENDER": sender,
					"RECIPIENTSEMAILS": recipientsEmails,
					"NOTIFICATIONSUBJECT": notificationSubject,
					"NOTIFICATIONBODY": notificationBody
				})
			)
		end
		
		// Send notification
		res = $KPONOTIFICATIONS.Utils.sendMessage(prgCtx, recipientsEmails, /*ListCc*/{}, sender, notificationBody, notificationSubject)
		if !res.ok
			$KPODDM.Logger.logError(
				"[%SOURCE%] sendMessage, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
			if additionalParams.forceSend
				return res
			end
		end
		
		if $KPODDM.isNotEmpty(res.errMsg) // Bad addresses
			$KPODDM.Logger.logWarning(
				"[%SOURCE%] sendMessage, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', warning: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
		end
		
		return $KPODDM.ok()
	end
	
	public function Assoc SendDDMNotifyToTaskAssignee(
		Object prgCtx,
		Integer workID,
		Integer subWorkID,
		Integer taskID,
		Assoc attrsValues,
		Dynamic taskInfo = undefined,
		Assoc additionalParams = assoc{},
		Assoc advancedTagData = assoc{},
		Assoc logContext = assoc{}
	)
		logContext = $KPODDM.Utils.PrepareNotifyLogContext(logContext)
		
		// Resolve task info
		Assoc res
		if $KPODDM.isEmpty(taskInfo)
			res = $KPODDM.WorkUtils.getTaskInfo(prgCtx, workID, subWorkID, taskID)
			if !res.ok
				$KPODDM.Logger.logError(
					"[%SOURCE%] getTaskInfo, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
					$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
				)
				return res
			end
			taskInfo = res.value
		end
		
		// Get assignee
		res = $KPODDM.WorkUtils.getPerformerId(taskInfo)
		if !res.ok
			$KPODDM.Logger.logError(
				"[%SOURCE%] getPerformerId, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
			return res
		end
		
		Integer assigneeKuafId = res.value
		if $KPODDM.isEmpty(assigneeKuafId)
			return $KPODDM.ok()
		end
		
		// Send to current assignee
		res = $KPODDM.Utils.getKuafEmails(prgCtx, {assigneeKuafId})
		if !res.ok
			$KPODDM.Logger.logError(
				"[%SOURCE%] getKuafEmails, workID '%WFID%', subWorkID '%SUBWFID%', taskID '%TASKID%', error: %MSG%",
				$KPODDM.Utils.ExtendLogContext(logContext, assoc{"MSG": res.errMsg})
			)
			return res
		end
		list kuafEmails = res.value
		
		return .SendDDMNotification(
			prgCtx,
			attrsValues,
			kuafEmails,
			additionalParams,
			taskInfo,
			advancedTagData,
			logContext
		)
	end
end