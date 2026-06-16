package KPOPOSTPREAWARD::WFEventScripts::Notifications

public Object SendAssignNotificationPAWDFBR inherits KPOPOSTPREAWARD::WFEventScripts::EventScript
	
	public		String	fKPO_Send_AssignNotificationPAWDFBR = 'KPO : MIVQ : Send Assign Notification Feedback(Rejected)'
	
	override	Boolean	fEnabled = true
	
	public script KPO_Send_AssignNotificationPAWDFBR
		
		function assoc KPO_Send_AssignNotificationPAWDFBERxecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
			if( !isDefined( cs ) )
				return assoc{ "ok" : false, "errMsg" : "Module KPOPostPreAward is't configured." }
			end
			String	notificationTemplateId,	wfAttrName = 'AssignNotificationTemplateId'
			Assoc res
			string errorMessage
			
			//get notificationTemplateId
			res = $KPOPOSTPREAWARD.WFUtils.GetWfAttrValueByName( prgCtx, work, workID, wfAttrName )
			
			if ( !res.ok )
				$KPOPOSTPREAWARD.log( Str.Format("SendAssignNotification failed: %1", res.errMsg))
				return res
			end
			
			if( !IsDefined(res.data ) )
				errorMessage = Str.Format( "Can't get assign notification template attribute: %1", wfAttrName )
				$KPOPOSTPREAWARD.log( Str.Format("SendAssignNotification failed: %1", errorMessage))
				return $KPOPOSTPREAWARD.ERR( errorMessage )
			end
			
			notificationTemplateId  = Str.String( res.data )
			Dynamic template, templateData
			res = $PAWDPERMTEMPLATES.Utils.GetTemplateData( prgCtx, notificationTemplateId )
			
			if( !res.ok )
				$KPOPOSTPREAWARD.log( Str.Format("SendAssignNotification failed: %1", res.errMsg ) )
				return res
			end
			
			template = res.data
			
			if(!isDefined(template))
				errorMessage = Str.Format( " Can't get notification template: %1", notificationTemplateId )
				$KPOPOSTPREAWARD.log( Str.Format( "SendAssignNotification failed: %1", errorMessage ) )
				return $KPOPOSTPREAWARD.ERR(errorMessage)
			end
			
			//get performers
			Object		wapiCtx = prgCtx.WSession()
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
										workID, \
										subWorkID, \
										taskID )
			Integer performerID = taskInfo[1].SubWorkTask_PerformerID
			
			if( !performerID )
				return $KPOPOSTPREAWARD.Ok() 
			end
			
			assoc attrVals, data
			data.Id = workID
			list attrDefs
			dynamic attrPack = undefined
			recarray	workPackages = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			if !isError( workPackages ) && isDefined( workPackages ) && Length( workPackages ) > 0
				dynamic pack
				for pack in workPackages
					//Object dataType = $WFMain.WFPackageSubsystem.GetItem( { pack.TYPE, pack.SUBTYPE } )
					if( pack.Type == 1 and pack.SubType == 3 ) //attributes
						data.content = pack.USERDATA.Content
						attrDefs = data.content.RootSet.Children
						attrVals = data.content.RootSet.ValueTemplate.Values[ 1 ]
						attrPack = pack
						break
					end
				end
			end
			
			integer rejectedUserID
			if( isDefined( attrPack) && length( attrDefs ) > 0 )
				dynamic r
				for r in attrDefs
					string rejectedUserAttributeName = Str.Trim( cs.RejectedUserAttributeName )
					rejectedUserAttributeName = Str.ReplaceAll( rejectedUserAttributeName, ' ', '_' )
					
					if( r.Name == rejectedUserAttributeName )
						rejectedUserID = attrVals.( r.ID ).Values[ 1 ]
					end
				end
			end
			
			if!( rejectedUserID > 0 )
				return $KPOPOSTPREAWARD.ok()
			end
			
			Dynamic recipientsList = {}
			Dynamic status
			status = $Collections.CollectionsUtils.GetEmailAddress( prgCtx, performerID )
			
			if ( status.OK )
				
				recipientsList = List.SetUnion( recipientsList, status.recipients )
			end
			
			res = $KPOPOSTPREAWARD.NotificationUtils.Taging( prgCtx, template.message, template.subject, WorkID, SubWorkID, TaskID )
			if( !res.ok )
				$KPOPOSTPREAWARD.log( Str.Format("SendAssignNotification failed: %1", res.errMsg))
				return res
			end
			
			templateData = res.data
			
			if(!isDefined(templateData))
				errorMessage = Str.Format( "Error tagging notification (notification id = '%1')", notificationTemplateId )
				$KPOPOSTPREAWARD.log( Str.Format("SendAssignNotification failed: %1", errorMessage ) )
				return $KPOPOSTPREAWARD.ERR(errorMessage)
			end
			
			if Length(recipientsList) > 0
				return $KPOPOSTPREAWARD.NotificationUtils.SendNotification(prgCtx, templateData, recipientsList, undefined, rejectedUserID )
			else
				errorMessage = "Performers not found."
				$KPOPOSTPREAWARD.log( Str.Format("SendAssignNotification failed: %1", errorMessage))
				return $KPOPOSTPREAWARD.ERR(errorMessage)
			end
		end
	endscript
end
