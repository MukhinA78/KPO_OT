package DIGITALCATALOG::WFEventScripts::Notifications

public Object SendAssignNotificationDC inherits DIGITALCATALOG::WFEventScripts::EventScripts
	
	public		String	fKPO_DC_Send_AssignNotification = 'KPO : DC : Send Assign Notification'
	
	override	Boolean	fEnabled = true
	
	public script KPO_DC_Send_AssignNotification
		
		function assoc KPO_DC_Send_AssignNotificationExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			dynamic cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
			if( !isDefined( cs ) )
				return assoc{ "ok" : false, "errMsg" : "Module KPODOCEXTENSION in DIGITALCATALOG part is't configured." }
			end
			String	notificationTemplateId,	wfAttrName = cs.AssignNotificationTemplateID
			Assoc res
			string errorMessage
			
			//get notificationTemplateId
			res = $DIGITALCATALOG.WFUtils.GetWfAttrValueByName( prgCtx, work, workID, wfAttrName )
			
			if ( !res.ok )
				$DIGITALCATALOG.log( Str.Format("SendAssignNotification failed: %1", res.errMsg))
				return res
			end
			
			if( !IsDefined(res.data ) )
				errorMessage = Str.Format( "Can't get assign notification template attribute: %1", wfAttrName )
				$DIGITALCATALOG.log( Str.Format("SendAssignNotification failed: %1", errorMessage))
				return $DIGITALCATALOG.err( errorMessage )
			end
			
			notificationTemplateId  = Str.String( res.data )
			Dynamic template, templateData
			res = $PAWDPERMTEMPLATES.Utils.GetTemplateData( prgCtx, notificationTemplateId )
			
			if( !res.ok )
				( Str.Format("SendAssignNotification failed: %1", res.errMsg ) )
				return res
			end
			
			template = res.data
			
			if(!isDefined(template))
				errorMessage = Str.Format( " Can't get notification template: %1", notificationTemplateId )
				( Str.Format( "SendAssignNotification failed: %1", errorMessage ) )
				return $DIGITALCATALOG.err(errorMessage)
			end
			
			//get performers
			Object		wapiCtx = prgCtx.WSession()
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
										workID, \
										subWorkID, \
										taskID )
			Integer performerID = taskInfo[1].SubWorkTask_PerformerID
			
			if( !performerID )
				return $DIGITALCATALOG.ok() 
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
			Dynamic recipientsList = {}
			Dynamic status
			status = $Collections.CollectionsUtils.GetEmailAddress( prgCtx, performerID )
			
			if ( status.OK )
				
				recipientsList = List.SetUnion( recipientsList, status.recipients )
			end
			
			res = $DIGITALCATALOG.NotificationUtils.Taging( prgCtx, template.message, template.subject, WorkID, SubWorkID, TaskID )
			if( !res.ok )
				( Str.Format("SendAssignNotification failed: %1", res.errMsg))
				return res
			end
			
			templateData = res.data
			
			if(!isDefined(templateData))
				errorMessage = Str.Format( "Error tagging notification (notification id = '%1')", notificationTemplateId )
				( Str.Format("SendAssignNotification failed: %1", errorMessage ) )
				return $DIGITALCATALOG.err(errorMessage)
			end
			
			if Length(recipientsList) > 0
				return $DIGITALCATALOG.NotificationUtils.SendNotification(prgCtx, templateData, recipientsList, undefined, rejectedUserID )
			else
				errorMessage = "Performers not found."
				( Str.Format("SendAssignNotification failed: %1", errorMessage))
				return $DIGITALCATALOG.err(errorMessage)
			end
		end
	endscript
end
