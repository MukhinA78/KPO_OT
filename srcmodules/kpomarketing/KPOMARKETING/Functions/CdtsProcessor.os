package KPOMARKETING::Functions

public Object CdtsProcessor inherits KPOMARKETING::KPOMarketingRoot
	Boolean	_Running = false
	String	InvoiceTypeValue = "Invoice"
	String	ActTypeValue = "Act"
	String	_NotificationTemplateId = "CdtsIntegrationError"
	String	_LoggerName =  "kpomarketing_cdts_processor"
			
	Boolean	_DebugLogOn = undefined
	Integer	_RepeatPeriod = undefined
	String	_SupportRecipient = undefined 
	Integer	_BusinessNotificationRecipientId = undefined
	
	Object _CdtsApiWrapper = undefined
	Object _Logger = undefined
	
	function Assoc _SetSettings(Object prgCtx)
		
		Assoc settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsSettings_AttrName )
		if !IsDefined(settings)
			._Logger = .GetLogger(prgCtx, false)
			String errorMessage = "Settings for CDTS Integration is not found."
			._Logger.ErrorLog(errorMessage)
			return .ERR(errorMessage)
		end 
		
		._DebugLogOn = settings.DebugLogOn
		if( !IsDefined(._DebugLogOn) )
			._DebugLogOn = FALSE
		end	
		
		._Logger = .GetLogger(prgCtx, ._DebugLogOn)
		
		String repeatPeriodVal = settings.RepeatPeriod
		._RepeatPeriod = Str.StringToInteger( repeatPeriodVal )
		if( !IsDefined(._RepeatPeriod) || ._RepeatPeriod == 0)
			._RepeatPeriod = 60
		end
		
		String businessResIdVal = settings.RecipientID
		._BusinessNotificationRecipientId = Str.StringToInteger( businessResIdVal )
		if( !IsDefined(._BusinessNotificationRecipientId) || ._BusinessNotificationRecipientId == 0)
			String errorMessage = "CDTS Integration. Recipient notification is not setted."
			._Logger.ErrorLog(errorMessage)
			return .ERR(errorMessage)
		end
		
		._SupportRecipient = settings.SupportEmail
		if( !IsDefined(._SupportRecipient) || ._SupportRecipient == '')
			Assoc configMail = $LLAgent.Utils.ConfigLoad( prgCtx.fDBConnect.fConnection, 100 )
			if( IsError(configMail) || !IsDefined(configMail.DftMsgFromAddress) || configMail.DftMsgFromAddress == '' )
				String errorMessage = "CDTS Integration. Support recipient error notification is not setted."
				._Logger.ErrorLog(errorMessage)
				return .ERR(errorMessage)
			end
			._SupportRecipient = configMail.DftMsgFromAddress
		end
		
		if( !IsDefined(settings.BaseUrl) || settings.BaseUrl == '')
			settings.BaseUrl = 'cdtsapitst'
		end
		
		if( !IsDefined(settings.Login) || settings.Login == '')
			settings.Login = 'ECM'
		end
		
		if( !IsDefined(settings.Password) || settings.Password == '')
			settings.Password = '54634rhgdfh@$$dsfdJHKGK'
		end
		
		settings.LogPrefix = ._LoggerName
		._CdtsApiWrapper = .GetApiWrapper(settings)
		return .OK() 
	end
	
	function Assoc Execute ( Object prgCtx = $sscommon.Utils.getAdminPrgCtx() )
		
		List	replications, businessResipients
		String	errorMessage
		Dynamic	currentItem
		Assoc	res, retVal
		Integer	countErrors = 0
		
		res = ._SetSettings(prgCtx)
		if(!res.ok)
			return res
		end
		
		._Logger.DebugLog("start script cdts_data_processing_run.e")
		
		//wait prev process completed
		if(._Running)
			errorMessage = 'Processing CDTS Data is running, waiting completed'
			._Logger.DebugLog(errorMessage)
			retVal.ok = FALSE
			retVal.errMsg = errorMessage
			return retVal
		end
		
		._Running = true
				
		res = ._GetBusinessRecipients(prgCtx)
		if(!res.ok)
			._Running = false
			return res
		end
		businessResipients = res.value
		
		//get all Replications for processing
		res = .GetNotProcessedReplications(prgCtx)
		if(!res.ok)
			._Running = false
			return res
		end
		replications = res.value
		if( !IsDefined(replications) || Length(replications) == 0)
			._Logger.DebugLog("Script cdts_data_processing_run.e complete. Not items for processing.")
			._Running = false
			return .OK()
		end
		
		for currentItem in replications
			._Logger.DebugLog( Str.Format("Processing replications (cdtsId = %1) start.", currentItem.CDTS_Id))
			
			Assoc cdtsData
			res = .GetCdtsDataByReplication(prgCtx, currentItem)
			if(!res.ok)
				if(res.NotFound)
					.CdtsNotFoundHandler(prgCtx, currentItem)
				else
					countErrors +=1
					._SetErrorMessage(prgCtx, currentItem, res.errMsg)
				end
				continue
			end
			
			cdtsData = res.value
			res = ._ProcessingCdtsReplication(prgCtx, currentItem, cdtsData, businessResipients)
			if(!res.ok)
				countErrors +=1
				._SetErrorMessage(prgCtx, currentItem, res.errMsg, res.IsSkipped)
				continue
			end
			
			._Logger.DebugLog( Str.Format("Processing replications (cdtsId = %1) complete successfully.", currentItem.CDTS_Id ) )
		end
		
		if(countErrors > 0)
			._SendNotificationToSupport(prgCtx)
		end
		
		._Logger.DebugLog( Str.Format("Script cdts_data_processing_run.e complete. All processing: %1, Error: %2", Length(replications), countErrors))
		._Running = false
		return .OK()
	end
	
	function void _SetErrorMessage(Object prgCtx, Assoc replication, String errorMessage, Boolean isSkipped = FALSE)
		
		Assoc ret
		String sqlQueryStr = "update [dbo].[CDTS_Integration] set [ErrorMessage] = :A1, [IsSkipped] = :A2, [UpdateDate] = GETDATE()" +
			" where CDTS_Id = :A3 and [Tenant] = '%1' and [Type] = '%2' and [IsDone]=0"
		String errorMessage200, sqlQuery = Str.Format(sqlQueryStr, replication.Tenant, replication.Type )
		
		if(Length(errorMessage)>200)
			errorMessage200 = errorMessage[ 1:200 ]
		else
			errorMessage200 = errorMessage
		end
		
		ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlQuery, true, { errorMessage200, (isSkipped ? 1:0), replication.CDTS_Id } )
		
		if( !ret.OK )
		
			errorMessage = Str.Format('Update CDTS_Integration is failed: %1. Error sql query: %2', ret.errMsg, sqlQuery)
			._Logger.ErrorLog(errorMessage)
		end
		
		._Logger.DebugLog( Str.Format("Processing replications (cdtsId = %1) failed.", replication.CDTS_Id))
	end
	
	//get all Replications where IsDone = 0
	function Assoc GetNotProcessedReplications(Object prgCtx)
		
		String  errorMessage
		List    replications = {}
		Dynamic item
		
		String  sqlQuery = "select cdts.*, r.NodeId from " +
								"(select item.[CDTS_Id], item.[Type], item.[Tenant], item.[IsSkipped] " +
								"from [dbo].[CDTS_Integration] item " +
								"where item.[IsDone] = 0 and " +
									"(" +
										"(item.ErrorMessage is null) or " +
										"(item.[IsSkipped] = 1) or (" +
										"item.ErrorMessage is not null and item.UpdateDate < dateadd(minute, -:A1, getdate())" +
										")" +
									")" +
								"group by item.[CDTS_Id], item.[Type], item.[Tenant], item.[IsSkipped] " +
								") cdts " +
							"left join [dbo].[CDTS_Node_Relations] r on r.CDTS_Id = cdts.[CDTS_Id] " +
							"and r.Tenant = cdts.Tenant and r.[Type] = cdts.[Type] " +
							"order by cdts.[IsSkipped] desc"
							
		Assoc  res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlQuery, false, {._RepeatPeriod} )
		
		if(!res.OK) 
			errorMessage = Str.Format('Get CDTS data is failed: %1. Error sql query: %2', res.errMsg, sqlQuery)
			._Logger.ErrorLog(errorMessage)
			return res
		end
			
		if(!IsDefined(res.data))
			errorMessage = Str.Format('Get CDTS data is failed. Error sql query: %1', sqlQuery)
			._Logger.ErrorLog(errorMessage)
			return .ERR(errorMessage)
		end
		
		
		if( Length( res.data) > 0 )
			
			for item in res.data
				Assoc replication = Assoc.FromRecord(item)
				replications = {@replications, replication}
			end
			
		end
		
		return .OK( replications )
		
	end
		
	function Assoc CreateInvoice(Object prgCtx, Assoc cdtsData, String tenant, Object invoiceService)
		
		String  pName
		Assoc   invoiceData, attrValues, res, retVal
		retVal.errMsg = undefined
		retVal.NotSetAttrValues = {}
		Dynamic bwCreatedNodeId
		
		if(!IsDefined(cdtsData))
			return .ERR( Str.Format("CreateInvoice failed: cdtsData is not defined.") )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData))
			return .ERR( Str.Format("CreateInvoice failed: cdtsData.cdtsDocData is not defined.") )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData.Id))
			return .ERR( Str.Format("CreateInvoice failed: cdtsData.cdtsDocData.Id is not defined.") )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData.InvoiceNumber))
			return .ERR( Str.Format("CreateInvoice failed: InvoiceNumber is not defined (cdtsId = %1).", cdtsData.cdtsDocData.Id) )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData.InvoiceDate))
			return .ERR( Str.Format("CreateInvoice failed: InvoiceDate is not defined (cdtsId = %1).", cdtsData.cdtsDocData.Id) )
		end
		
		invoiceData = cdtsData.cdtsDocData
		attrValues = invoiceService.GetAttrValuesByCdtsData(invoiceData, tenant)
		
		pName = invoiceService.GenerateNameByCdtsData(invoiceData, tenant)

		//create workspace
		res = invoiceService.Create(prgCtx, attrValues, pName)
		
		if(!res.ok)

			return .ERR( Str.Format("CreateInvoice failed: %1", res.errMsg) )
			
		else	
			
			if(!IsDefined(res.value) || !IsDefined(res.value.bwNodeId))	
				return .ERR( Str.Format("CreateInvoice failed: bwNodeId (returned from SalesInvoiceUtils.Create) is not defined.") )
			end
		
			bwCreatedNodeId=res.value.bwNodeId
			retVal.NodeId = bwCreatedNodeId
			retVal.NodeName = pName
								
			if(IsDefined(res.value.NotSetAttrValues))
				
				retVal.NotSetAttrValues = res.value.NotSetAttrValues
				
			end
			if(IsDefined(res.value.errMsg) && res.value.errMsg != '')
				
				retVal.errMsg = res.value.errMsg
				
			end
			
		end

		if(IsDefined(cdtsData.cdtsAttachmentData))
			
			if(!IsDefined(cdtsData.cdtsAttachmentData.Base64))
				return .ERR( Str.Format("CreateInvoice failed: cdtsData.cdtsAttachmentData.Base64 is not defined.") )
			end
			
			if(!IsDefined(cdtsData.cdtsAttachmentData.FileName))
				return .ERR( Str.Format("CreateInvoice failed: cdtsData.cdtsAttachmentData.fileName is not defined.") )
			end

			res = invoiceService.CreateAttachmentFromBase64(prgCtx, bwCreatedNodeId, cdtsData.cdtsAttachmentData.FileName, cdtsData.cdtsAttachmentData.Base64)			
			if(!res.ok)
				return res
			end
			
		end
		
		return .OK(retVal)
	end
	
	function Assoc UpdateInvoice(Object prgCtx, DAPINODE node, Assoc cdtsData, String tenant, Object invoiceService)
		
		Assoc   invoiceData, attrValues, res, retVal
		retVal.NodeId = node.pID
		retVal.NodeName = node.pName
		retVal.errMsg = undefined
		retVal.NotSetAttrValues = {}
		List attaches
		DAPINODE attachNode
		
		if(!IsDefined(cdtsData))
			return .ERR( Str.Format("UpdateInvoice failed: cdtsData is not defined.") )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData))
			return .ERR( Str.Format("UpdateInvoice failed: cdtsData.cdtsDocData is not defined.") )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData.Id))
			return .ERR( Str.Format("UpdateInvoice failed: cdtsData.cdtsDocData.Id is not defined.") )
		end
		
		invoiceData = cdtsData.cdtsDocData
		attrValues = invoiceService.GetAttrValuesByCdtsData(invoiceData, tenant)
		
		//update workspace
		res = invoiceService.Update(prgCtx, node, attrValues)
		
		if(!res.ok)
			return res
		else
			if(IsDefined(res.value.NotSetAttrValues))
				retVal.NotSetAttrValues = res.value.NotSetAttrValues
			end
			if(IsDefined(res.value.errMsg) && res.value.errMsg != '')
				retVal.errMsg = res.value.errMsg
			end
		end
		
		if(IsDefined(cdtsData.cdtsAttachmentData))
			
			if(!IsDefined(cdtsData.cdtsAttachmentData.Base64))
				return .ERR( Str.Format("UpdateInvoice failed: cdtsData.cdtsAttachmentData.Base64 is not defined.") )
			end
			if(!IsDefined(cdtsData.cdtsAttachmentData.FileName))
				return .ERR( Str.Format("UpdateInvoice failed: cdtsData.cdtsAttachmentData.fileName is not defined.") )
			end
			
			DAPINODE bwNode = DAPI.GetNodeByID(prgCtx.DapiSess(), -node.pID)
			res = $KPOMARKETING.NodeUtils.GetNodeChildsByFolderName(prgCtx, \
													InvoiceService.AttachmentFolderName,\
													bwNode )
			if(!res.ok)
				return res
			end
			
			attaches = res.Value
			if( Length(attaches) == 0)
				//create attaches
				res = invoiceService.CreateAttachmentFromBase64(prgCtx, node.pID, \
									cdtsData.cdtsAttachmentData.FileName, cdtsData.cdtsAttachmentData.Base64)
			else
				attachNode = attaches[1]
				//update attaches
				res = invoiceService.AddDocVersionFromBase64(prgCtx, attachNode, \
									cdtsData.cdtsAttachmentData.FileName, cdtsData.cdtsAttachmentData.Base64)
			end
			
			if(!res.ok)
				return res
			end
		end
		
		return .OK(retVal)
	end
	
	function Assoc GetCdtsDataByReplication(Object prgCtx, Assoc replication)
		
		Assoc retVal, res
		retVal.errMsg = ''
		retVal.ok = true
		
		//get data from cdts
		if(replication.Type == .InvoiceTypeValue)
			
			Assoc cdtsInvoiceData, cdtsDataAttachment
			res = ._CdtsApiWrapper.GetSalesInvoice(prgCtx, replication.CDTS_Id, replication.Tenant)
			if(!res.ok)
				return res
			end
			cdtsInvoiceData = res.value
				
			res = ._CdtsApiWrapper.GetAttachment(prgCtx, replication.CDTS_Id, replication.Tenant)
			if(!res.ok)
				return res
			end
			
			cdtsDataAttachment = res.value
			retVal.cdtsDocData = cdtsInvoiceData
			retVal.cdtsAttachmentData = cdtsDataAttachment
			
		else			
			res = ._CdtsApiWrapper.GetAcceptanceAct(prgCtx, replication.CDTS_Id)
			if(!res.ok)
				return res
			end
			retVal.cdtsDocData = res.value
		end
		
		return .OK(retVal)
	end
	
	function Assoc CreateAct(Object prgCtx, Assoc cdtsData, Object acceptanceActService)
		
		String  pName
		Assoc   actData, attrValues, res, retVal
		retVal.errMsg = undefined
		retVal.NotSetAttrValues = {}
		Dynamic bwCreatedNodeId
		
		if(!IsDefined(cdtsData))
			return .ERR( Str.Format("CreateAct failed: cdtsData is not defined.") )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData))
			return .ERR( Str.Format("CreateAct failed: cdtsData.cdtsDocData is not defined.") )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData.Id))
			return .ERR( Str.Format("CreateAct failed: cdtsData.cdtsDocData.Id is not defined.") )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData.ActNumber) || cdtsData.cdtsDocData.ActNumber == '')
			return .ERR( Str.Format("CreateAct failed: ActNumber is not defined (cdtsId = %1).", cdtsData.cdtsDocData.Id) )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData.ActDate))
			return .ERR( Str.Format("CreateAct failed: ActDate is not defined (cdtsId = %1).", cdtsData.cdtsDocData.Id) )
		end
		
		actData = cdtsData.cdtsDocData
		attrValues = acceptanceActService.GetAttrValuesByCdtsData(prgCtx, actData)

		pName = acceptanceActService.GenerateNameByCdtsData(actData)
		String actType = attrValues.(acceptanceActService.ActType_AttrName)
		if(IsDefined(actType))
			pName = Str.Format("%1/%2", pName, actType)
		end

		//create workspace
		res = acceptanceActService.Create(prgCtx, attrValues, pName)
		
		if(!res.ok)
			return .ERR( Str.Format("CreateAct failed: %1", res.errMsg) )
		end
		
		if(!IsDefined(res.value) || !IsDefined(res.value.bwNodeId))
			return .ERR( Str.Format("CreateAct failed: bwNodeId (returned from SalesInvoiceUtils.Create) is not defined.") )
		end
		
		bwCreatedNodeId=res.value.bwNodeId
		retVal.NodeId = bwCreatedNodeId
		retVal.NodeName = pName
		
		if(IsDefined(res.value.NotSetAttrValues))
			retVal.NotSetAttrValues = res.value.NotSetAttrValues
		end
		
		if(IsDefined(res.value.errMsg) && res.value.errMsg != '')
			retVal.errMsg = res.value.errMsg
		end
		
		return .OK(retVal)
	end
	
	function Assoc UpdateAct(Object prgCtx, DAPINODE node, Assoc cdtsData, Object acceptanceActService)
	
		Assoc   actData, attrValues, res, retVal
		retVal.NodeId = node.pID
		retVal.NodeName = node.pName
		retVal.errMsg = undefined
		retVal.NotSetAttrValues = {}
		
		if(!IsDefined(cdtsData))
			return .ERR( Str.Format("UpdateAct failed: cdtsData is not defined.") )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData))
			return .ERR( Str.Format("UpdateAct failed: cdtsData.cdtsDocData is not defined.") )
		end
		
		if(!IsDefined(cdtsData.cdtsDocData.Id))
			return .ERR( Str.Format("UpdateAct failed: cdtsData.cdtsDocData.Id is not defined.") )
		end
		
		actData = cdtsData.cdtsDocData
		attrValues = acceptanceActService.GetAttrValuesByCdtsData(prgCtx, actData)
		
		//update workspace
		res = acceptanceActService.Update(prgCtx, node, attrValues)
		
		if(!res.ok)
			return res
		else
			if(IsDefined(res.value.NotSetAttrValues))
				retVal.NotSetAttrValues = res.value.NotSetAttrValues
			end
			
			if(IsDefined(res.value.errMsg) && res.value.errMsg != '')
				retVal.errMsg = res.value.errMsg
			end
		end
		
		return .OK(retVal)
	end
	
	function Assoc _ProcessingCdtsReplication(Object prgCtx, Assoc replication, Assoc cdtsData, List businessResipients)
		Assoc 	res, retVal
		Boolean isNewNode = !IsDefined(replication.NodeId)
		Dynamic bwNode, nodeId
		List notSetAttrValues = {}
		String errorMessage = undefined, nodeName
		Object service
		
		if(replication.Type == .InvoiceTypeValue)
			res = $KPOMARKETING.WorkspaceSubsystem.GetItem("SalesInvoiceService")
		else
			res = $KPOMARKETING.WorkspaceSubsystem.GetItem("AcceptanceActService")
		end
		service = res.value
	
		retVal.IsSkipped = FALSE
		
		if(!isNewNode)
			bwNode = DAPI.GetNodeByID(prgCtx.DapiSess(), replication.NodeId)
			if IsError(bwNode)
				return .ERR(bwNode)
			end
			
			res = $KPOMARKETING.NodeUtils.CheckActiveWfByInitiateItem(prgCtx, bwNode)
			if(!res.ok)
				return .ERR(Str.Format('CheckActiveWfByInitiateItem failed (NodeId = %1): %2',
					replication.NodeId, res.errMsg ))
			end
			
			if( !IsDefined(res.value) || !IsDefined(res.value.hasActiveWorks))
				return .ERR(Str.Format('CheckActiveWfByInitiateItem failed (NodeId = %1): hasActiveWorks undefined.', replication.NodeId ))
			end
			
			if(res.value.hasActiveWorks)
				retVal.IsSkipped = TRUE
				retVal.errMsg = Str.Format("Node (id = %1) has active wf: %2", replication.NodeId, Web.ToJSON(res.value.activeWorks))
				retVal.ok = FALSE
				return retVal
			end
		end
		
		//begin trans
		CAPI.StartTransaction(prgCtx.fDbConnect.fconnection)
		
		if(replication.Type == .InvoiceTypeValue)
			if(isNewNode)
				//create invoice workspace and attachment
				res = .CreateInvoice(prgCtx, cdtsData, replication.Tenant, service)
			else
				//update invoice workspace, create or update attachment
				res = .UpdateInvoice(prgCtx, bwNode, cdtsData, replication.Tenant, service)
			end
		else
			if(isNewNode)
				res = .CreateAct(prgCtx, cdtsData, service)
			else
				res = .UpdateAct(prgCtx, bwNode, cdtsData, service)	
			end
		end
		
		if(!res.ok)
			CAPI.EndTransaction(prgCtx.fDbConnect.fconnection, CAPI.ROLLBACK)
			return res	
		end
		nodeId = res.value.NodeId 
		nodeName = res.value.NodeName
		
		if(IsDefined(res.value.errMsg))
			errorMessage = res.value.errMsg
		end
		
		if(IsDefined(res.value.NotSetAttrValues))
			notSetAttrValues = res.value.NotSetAttrValues
		end
		
		res = .UpdateReplication(prgCtx, replication, nodeId, isNewNode, notSetAttrValues, errorMessage, false )
		if(!res.ok)
			CAPI.EndTransaction(prgCtx.fDbConnect.fconnection, CAPI.ROLLBACK)
			return res
		end
		
		//end trans
		CAPI.EndTransaction(prgCtx.fDbConnect.fconnection, CAPI.COMMIT)
				
		//send message
		if( IsDefined( notSetAttrValues ) && Length(notSetAttrValues) > 0 )
			String cdtsInfo
			Assoc nodeData
			nodeData.Id = nodeId
			nodeData.Name = nodeName
			
			if(replication.Type == .InvoiceTypeValue)
				cdtsInfo =  service.GetCdtsInfo(cdtsData.cdtsDocData, replication.Tenant)
			else
				cdtsInfo = service.GetCdtsInfo(cdtsData.cdtsDocData)
			end
			
			res = service.SendNotificationAboutError(prgCtx, notSetAttrValues, businessResipients, nodeData, cdtsInfo )
			if(!res.ok)
				._Logger.ErrorLog( Str.Format("%1 For repeat sending: UPDATE [CDTS_Integration] set" +
					" [IsDone] = 0  where [CDTS_Id] = %2", res.errMsg, replication.CDTS_Id))
			end
		end
		
		return .OK(retVal)
	end
	
	function Assoc UpdateReplication(Object prgCtx, \ 
									Assoc 	replication, \
									Dynamic nodeId, \
									Boolean isNewNode, \
									List    notUpdatedFields = undefined, \
									String  errorMessage = undefined, \
									Boolean transaction = FALSE)
		
		Assoc ret
		String notUpdatedFieldsJson = undefined, errMsg, sqlQuery, sqlQueryStr
		
		if( IsDefined(notUpdatedFields) && Length(notUpdatedFields) > 0)
			notUpdatedFieldsJson = Web.ToJSON(notUpdatedFields)
		end
		
		if(isNewNode)
			sqlQuery = "insert into [CDTS_Node_Relations] ([CDTS_Id], [NodeId], [Tenant], [Type]) values (:A1, :A2, :A3, :A4)"
			ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlQuery, transaction, { replication.CDTS_Id, nodeId, \
										   replication.Tenant, replication.Type } )
			
			if(!ret.OK) 
			
				errMsg = Str.Format('Insert CDTS_Node_Relations is failed: %1. Error sql query: %2', ret.errMsg, sqlQuery)
				._Logger.ErrorLog(errMsg)
				return .ERR(errMsg)
				
			end
			
		end	

		sqlQueryStr = "update [dbo].[CDTS_Integration] set [ErrorMessage] = %1, " +
					  "[NotUpdatedFieldsJson] = %2, IsDone = 1, [IsSkipped] = 0, [UpdateDate] = GETDATE() where [CDTS_Id] = %3" + 
					  " and [Tenant] = '%4' and [Type] = '%5' and [IsDone] = 0 "
		String errMessVal = IsDefined(errorMessage) ? \
											 Str.Format("'%1'", errorMessage) : 'NULL'
		String notUpdatedFieldsJsonVal = IsDefined(notUpdatedFieldsJson) ? \
											 Str.Format("'%1'", notUpdatedFieldsJson) : 'NULL'
		sqlQuery = Str.Format(sqlQueryStr, errMessVal, notUpdatedFieldsJsonVal, replication.CDTS_Id,
							  replication.Tenant, replication.Type )
		ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlQuery, transaction )
		
		if( !ret.OK )
			errMsg = Str.Format('Update CDTS_Integration is failed: %1. Error sql query: %2', ret.errMsg, sqlQuery)
			._Logger.ErrorLog(errMsg)
			return .ERR(errMsg)
		end
		
		return .OK()
	end
	
	function void _Test()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .Execute(prgCtx)
		if(!res.ok)
			echo("test cdts creator fail")
			return
		end
		//res = ._SendNotificationToSupport(prgCtx)
		
		//res = .processesCDTSInt(prgCtx)
		//._GetBusinessRecipients(prgCtx)
		//._SendNotificationToSupport(prgCtx)
		//.processesCDTSInt(prgCtx)
		//.processesCDTSData(prgCtx) 
		//.GetNotProcessedReplications(prgCtx)
		echo("test cdts creator success")
	end	
	
	function void _TestInvoice()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		._SetSettings(prgCtx)
		
		Assoc replication
		replication.Route = 'Cpc'
		replication.Type = "Invoice"
		replication.CDTS_Id = 8107
		replication.NodeId = undefined//if need test create - NodeId = undefined
		
		Dynamic cdtsData = .GetCdtsDataByReplication(prgCtx, replication)
 		Assoc res = ._ProcessingCdtsReplication(prgCtx, replication, cdtsData.value, {'nikolt@kpo.kz'})
		if(!res.ok)
			._SetErrorMessage(prgCtx, replication, res.errMsg, res.IsSkipped)
		end
		echo("test Invoice")
	end
	
	function void _TestGetContractorData()
		
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		String		cdtsVal = 'KPO 095'
		Dynamic		res
		Object		service
		
		res = $KPOMARKETING.WorkspaceSubsystem.GetItem("AcceptanceActService")
		service = res.value
		
		res = service.GetContractorData(prgCtx,cdtsVal)
		
		echo('end')
		
	end
	
	function void _TestAct()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		._SetSettings(prgCtx)
		Assoc replication
		replication.Tenant = 'Org'
		replication.Type = "Act"
		replication.CDTS_Id = 5591//4553
		//replication.NodeId = 7964954//7946141
		
		Dynamic cdtsData = .GetCdtsDataByReplication(prgCtx, replication)
		Assoc res = ._ProcessingCdtsReplication(prgCtx, replication, cdtsData.value, {'nikolt@kpo.kz'})
		if(!res.ok)
			._SetErrorMessage(prgCtx, replication, res.errMsg, res.IsSkipped)
		end	
		echo("test Act")
	end	
	
	function void _TestCdtsNotFoundHandler()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		._SetSettings(prgCtx)
		Assoc replication
		replication.Tenant = 'Org'
		replication.Type = "Act"
		replication.CDTS_Id = 25
		.CdtsNotFoundHandler(prgCtx, replication)
		echo("test processesCDTSInt")
	end
	
	function Assoc _GetBusinessRecipients(Object prgCtx)
		
		List allEmails = {}
		//Dynamic recipient 
		Dynamic recipientsList = $Collections.CollectionsUtils.GetEmailAddress( prgCtx, ._BusinessNotificationRecipientId ) //$KPONOTIFICATIONS.Utils.getEmailsOfGroup(prgCtx, ._BusinessNotificationRecipientId)
		
		/*for recipient in recipientsList
			if(isDefined(recipient.email))
				allEmails = List.SetAdd(allEmails, recipient.email)
			end
			
		end*/
		
		if ( recipientsList.OK )
			allEmails = List.SetUnion( allEmails, recipientsList.recipients )
		end
		
		if( Length(allEmails) == 0)
			String errorMessage = "CDTS Integration. Recipients for notification about not setted attributes is not found."
			._Logger.ErrorLog(errorMessage)
			return .ERR(errorMessage)
		end
		
		return .OK(allEmails)
		
	end
	
	function void _SendNotificationToSupport(Object prgCtx)
		
		Dynamic template, templateData
		Assoc res = $KPOMARKETING.NotificationUtils.GetTemplateData(prgCtx, ._NotificationTemplateId )
		
		if(!res.Ok)
			._Logger.ErrorLog( Str.Format("CdtsIntUtils SendNotificationToSupport failed: %1", res.errMsg))
		end
		template = res.Value
			
		if(!isDefined(template))
			String errorMessage = Str.Format([KPOMARKETING.CantGetNotificationTemplate], ._NotificationTemplateId)
			._Logger.ErrorLog( Str.Format("CdtsIntUtils SendNotificationToSupport failed: %1", errorMessage))
		end
		templateData = Assoc{ "messageBody": template.message, "subject":template.subject }
		
		res = $KPOMARKETING.NotificationUtils.SendNotification(prgCtx, templateData, {._SupportRecipient})
		if(!res.ok)
			._Logger.ErrorLog( Str.Format("CdtsIntUtils SendNotificationToSupport failed: %1", res.errMsg))
		end
		
	end
	
	function void CdtsNotFoundHandler(Object prgCtx, Assoc replication)
		
		Assoc ret
		String sqlQuery, sqlQueryStr, errorMessage
		
		//if has relation, isdone = true, set error about not found
		sqlQueryStr = "update [dbo].[CDTS_Integration] set [ErrorMessage] = :A1, [IsDone] = 1, [UpdateDate] = GETDATE()" +
					  " where CDTS_Id = :A2 and [Tenant] = '%1' and [Type] = '%2'"
		sqlQuery = Str.Format(sqlQueryStr, replication.Tenant, replication.Type )
		ret = $SSCommon.Utils.execSQL( prgCtx, this, sqlQuery, true, { "CDTS Document is not found", replication.CDTS_Id } )
		errorMessage = Str.Format('Update CDTS_Integration is failed: %1. Error sql query: %2', ret.errMsg, sqlQuery)
		
		if(!ret.OK)
			._Logger.ErrorLog(errorMessage)
		end
		._Logger.DebugLog( Str.Format("Processing replications (cdtsId = %1) failed.", replication.CDTS_Id))
	end
	
	function Object GetLogger(Object prgCtx, Boolean debugOn)
		
		Integer logLevel = debugOn ? Logging.LEVEL_DEBUG :Logging.LEVEL_ERROR
		
		if(!IsDefined(._Logger))
			._Logger = $KPOMARKETING.Logger.New(logLevel, ._LoggerName)
		else
			._Logger.SetLevel(logLevel)
		end
		
		return ._Logger
	end
	
	function Object GetApiWrapper(Assoc settings)
		
		if(!IsDefined(._CdtsApiWrapper))
			._CdtsApiWrapper = $KPOMARKETING.CdtsApiUtils.New( settings )
		else
			._CdtsApiWrapper.UpdateSettings(settings)
		end
		
		return ._CdtsApiWrapper
	end

end
