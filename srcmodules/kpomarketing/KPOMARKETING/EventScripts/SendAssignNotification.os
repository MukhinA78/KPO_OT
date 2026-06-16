package KPOMARKETING::EventScripts

public Object SendAssignNotification inherits KPOMARKETING::GeneralCallback
	
	public		String	fKPO_SendAssignNotification = 'KPO: Marketing: Send Assign Notification'
	
	override	Boolean	fEnabled = true
	
	public script KPO_SendAssignNotification
	
		function assoc KPO_SendAssignNotificationExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			String	notificationTemplateId,	wfAttrName = 'AssignNotificationTemplateId'
			Assoc res
			string errorMessage
			
			//get notificationTemplateId
			res = $KPOMARKETING.WorkUtils.GetWfAttrValueByName( prgCtx, work, workID, wfAttrName )
			
			if ( !res.ok )
				$KPOMARKETING.LOG( Str.Format("SendAssignNotification failed: %1", res.errMsg))
				return res
			end
			
			if(!IsDefined(res.value))
				errorMessage = Str.Format([KPOMARKETING.CantGetNotificationTemplateAttr], wfAttrName)
				$KPOMARKETING.LOG( Str.Format("SendAssignNotification failed: %1", errorMessage))
				return $KPOMARKETING.ERR(errorMessage)	
			end
			
			notificationTemplateId  = Str.String( res.value )
			Dynamic template, templateData
			res = $KPOMARKETING.NotificationUtils.GetTemplateData( prgCtx, notificationTemplateId )

			if(!res.Ok)
				$KPOMARKETING.LOG( Str.Format("SendAssignNotification failed: %1", res.errMsg))
				return res
			end
			
			template = res.Value
			
			if(!isDefined(template))
				errorMessage = Str.Format([KPOMARKETING.CantGetNotificationTemplate], notificationTemplateId)
				$KPOMARKETING.LOG( Str.Format("SendAssignNotification failed: %1", errorMessage))
				return $KPOMARKETING.ERR(errorMessage)
			end
			
			res = $KPOMARKETING.NotificationUtils.TagNotification(prgCtx, template.message, template.subject, WorkID, SubWorkID, TaskID)
			if(!res.Ok)
				$KPOMARKETING.LOG( Str.Format("SendAssignNotification failed: %1", res.errMsg))
				return res
			end
			templateData = res.value
			
			if(!isDefined(templateData))
				errorMessage = Str.Format([KPOMARKETING.ErrorTagNotification], notificationTemplateId)
				$KPOMARKETING.LOG( Str.Format("SendAssignNotification failed: %1", errorMessage))
				return $KPOMARKETING.ERR(errorMessage)
			end
			
			//get performers
			//Dynamic performer, performers = $KPONOTIFICATIONS.Utils.getEmailsOfWFStep(prgCtx, workID, taskID, subWorkID)
			
			Object		wapiCtx = prgCtx.WSession()
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
										workID, \
										subWorkID, \
										taskID )
			Integer performerID = taskInfo[1].SubWorkTask_PerformerID
			
			Dynamic recipientsList = {}
			Dynamic status
			status = $Collections.CollectionsUtils.GetEmailAddress( prgCtx, performerID )
			
			if ( status.OK )
				
				recipientsList = List.SetUnion( recipientsList, status.recipients )
			end
			
			//if Length(performers) > 0
			if Length(recipientsList) > 0
				/*List recipientsList = {}
				for performer in performers
					if(isDefined(performer.email))
						recipientsList = List.SetAdd(recipientsList, performer.email)
					end
				end*/
				//send notification
				return $KPOMARKETING.NotificationUtils.SendNotification(prgCtx, templateData, recipientsList)
			else
				errorMessage = Str.Format([KPOMARKETING.CantFindPerformers])
				$KPOMARKETING.LOG( Str.Format("SendAssignNotification failed: %1", errorMessage))
				return $KPOMARKETING.ERR(errorMessage)
			end
		end
	endscript
end
