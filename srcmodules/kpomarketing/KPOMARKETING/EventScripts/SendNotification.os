package KPOMARKETING::EventScripts

public Object SendNotification inherits KPOMARKETING::GeneralCallback
	public		String	fKPO_SendNotification = 'KPO: Marketing: Send notification'
	
	override	Boolean	fEnabled = true
	
	string _notificationTemplateIdAttrName = 'NotificationTemplateId'
	//list group
	string _notificationRecipientGroupAttrName = 'NotificationRecipientGroup'
	string _notificationSourceFolderAttachmentsAttrName = 'NotificationSourceFolderAttaches'
	
	public script KPO_SendNotification
	
		function assoc KPO_SendResultAttachmentsExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Assoc res
			string notificationTemplateId, errorMessage
			
			//get notificationTemplateId
			res = $KPOMARKETING.WorkUtils.GetWfAttrValueByName( prgCtx, work, workID, ._notificationTemplateIdAttrName )
			
			if ( !res.ok )
				errorMessage = Str.Format([KPOMARKETING.CantGetNotificationTemplateAttr], ._notificationTemplateIdAttrName)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Send notification failed: %1 (error: %2)", errorMessage, res.errMsg))
				return $KPOMARKETING.ERR( errorMessage )
			end
			
			if(!IsDefined(res.value))
				errorMessage = Str.Format([KPOMARKETING.CantGetNotificationTemplateAttr], ._notificationTemplateIdAttrName)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Send notification failed: %1", errorMessage))
				return $KPOMARKETING.ERR(errorMessage)
			end
			
			notificationTemplateId  = Str.String( res.value )
			Dynamic template, templateData
			res = $KPOMARKETING.NotificationUtils.GetTemplateData(prgCtx, notificationTemplateId)
			
			if(!res.Ok)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Send notification failed: %1", res.errMsg))
				return res
			end
			
			template = res.Value
			
			if(!isDefined(template))
				errorMessage = Str.Format([KPOMARKETING.CantGetNotificationTemplate], notificationTemplateId)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Send notification failed: %1", errorMessage ) )
				return $KPOMARKETING.ERR(errorMessage)
			end
			
			res = $KPOMARKETING.NotificationUtils.TagNotification(prgCtx, template.message, template.subject, WorkID, SubWorkID, TaskID)
			if(!res.Ok)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Send notification failed: %1", res.errMsg))
				return res
			end
			templateData = res.value
			
			if(!isDefined(templateData))
				errorMessage = Str.Format([KPOMARKETING.ErrorTagNotification], notificationTemplateId)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Send notification failed: %1", errorMessage))
				return $KPOMARKETING.ERR(errorMessage)
			end
			
			//get attachments
			RecArray attachments
			res = $KPOMARKETING.WorkUtils.GetWfAttrValueByName( prgCtx, work, workID, ._notificationSourceFolderAttachmentsAttrName )			
						
			if(res.OK && IsDefined(res.value))
				string folderName
				folderName  = res.value
				res = $KPOMARKETING.NotificationUtils.GetRecArrayAttachments( prgCtx, work, workID, folderName)
				if ( !res.ok )
					$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Send notification failed: %1", res.errMsg))
					return res
				end	
				attachments = res.value
			end
			
			//get recipients
			res = $KPOMARKETING.WorkUtils.GetWfAttrAllValueByName( prgCtx, work, workID, ._notificationRecipientGroupAttrName )
			
			List recipientGroupList
			Integer	recipientGroupId
			
			if(res.OK)
				recipientGroupList  = res.value
			else
				errorMessage = Str.Format([KPOMARKETING.CantGetWorkAttributes], ._notificationRecipientGroupAttrName)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Send notification failed: %1", errorMessage))
				return $KPOMARKETING.ERR(errorMessage)
			end
			
			if(!isDefined(recipientGroupList))
				errorMessage = Str.Format([KPOMARKETING.WfAttributeValueIsNotSet], ._notificationRecipientGroupAttrName)
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Send notification failed: %1", errorMessage))
				return $KPOMARKETING.ERR(errorMessage)
			end
			
			/*Dynamic allEmails = {}
			for recipientGroupId in recipientGroupList
				Dynamic recipient, recipientsList = $KPONOTIFICATIONS.Utils.getEmailsOfGroup(prgCtx, recipientGroupId) 
				if Length(recipientsList) > 0
					for recipient in recipientsList
						if(isDefined(recipient.email))
							allEmails = List.SetAdd(allEmails, recipient.email)
						end
					end
				end
			end	*/
			
			Dynamic allEmails = {}
			Dynamic status
			for recipientGroupId in recipientGroupList
				
				status = $Collections.CollectionsUtils.GetEmailAddress( prgCtx, recipientGroupId )
				if ( status.OK )
					
					allEmails = List.SetUnion( allEmails, status.recipients )
				end
			end
			
			if (Length(allEmails) == 0)
				errorMessage = Str.Format([KPOMARKETING.CantFindRecipients])
				$KPOMARKETING.LOG( Str.Format("KPO: Marketing: Send notification failed: %1", errorMessage))
				return $KPOMARKETING.ERR(errorMessage)
			end
			//end get recipients
			return $KPOMARKETING.NotificationUtils.SendNotification(prgCtx, templateData, allEmails, attachments)
		end
	endscript
end