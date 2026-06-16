package WAREHOUSEDOCS::WFEventScripts

public Object MRRNotifByAttribute inherits WAREHOUSEDOCS::WFEventScripts::EventScripts
	public		String	fKPO_MRRNotifByAttribute = 'KPO : WAREHOUSE : MRR : Notification by attribute'
	override	Boolean	fEnabled = true
	
	public Script KPO_MRRNotifByAttribute
		
		function assoc KPO_MRRNotifByAttribute( \ 
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object		wapiCtx = prgCtx.WSession()
			Dynamic		rec, user
			Integer		Group
			List		emails_List
			Assoc		emailresult = Assoc.CreateAssoc()
			CAPICONNECT	capiConn	= prgCtx.fDBConnect.fConnection	// capi connection variable
			Assoc		config		= $LLAgent.Utils.ConfigLoad( capiConn, 100 )
			String		query, subject, url, body
			String		sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
			Record 		attrs
			RecArray 	wfData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
				
			for rec in wfData
				if rec.Subtype == 3
					attrs = rec
					break
				end
			end
			
			url = config.URL
			
			// get task info
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
			
			if IsError(currentTaskInfo)
				$WAREHOUSEDOCS.Utils.emailLog( Str.Format( 'Error getting task info: %1, workID = %2, subWorkID = %3, taskID = %4', Str.String(currentTaskInfo), Str.ValueToString(workID), Str.ValueToString(subWorkID), Str.ValueToString(taskID) ) )
				return assoc{"ok":false, "errMsg":Str.String(currentTaskInfo)}
			end
			
			if IsDefined(currentTaskInfo[1].SubWorkTask_PerformerID)
				Group = currentTaskInfo[1].SubWorkTask_PerformerID //id group
			else
				$WAREHOUSEDOCS.Utils.emailLog( Str.Format( 'Cannot get task performer: workID = %1, subWorkID = %2, taskID = %3', Str.ValueToString(workID), Str.ValueToString(subWorkID), Str.ValueToString(taskID) ) )
			end
			
			//get name and recipients in group
			query = Str.Format(
					"select groups.Name, userName.MailAddress, userName.Name as userName from KUAF groups " + \ 
					"Inner join KUAFChildren kch ON kch.ID = %1 " + \ 
					"inner JOIN KUAF userName ON userName.ID = kch.ChildID " + \ 
					"where groups.ID = %2 ", Group, Group)
			rec = CAPI.Exec(prgCtx.fDBConnect.fConnection,query);
			
			if IsError( rec )
				$WAREHOUSEDOCS.Utils.emailLog( Str.Format( 'Error SQL query: %1, workID = %2, subWorkID = %3, taskID = %4', Str.String(rec), Str.ValueToString(workID), Str.ValueToString(subWorkID), Str.ValueToString(taskID) ) )
				return assoc{"ok":false, "errMsg":Str.String(rec)}
			end
			
			if Length(rec)>0
				subject = "Task has been assigned to group: " + rec[1].Name
				
				Dynamic emailAttr = $kpowfextention.WFUtils.GetWFAttrValue( attrs.userdata, "Send Notification" )
				if IsDefined( emailAttr ) && Length( emailAttr[1] ) > 0
					emails_List = List.SetAdd(emails_List, emailAttr[1])
				else
					for user in rec
						emails_List = List.SetAdd(emails_List, user.MailAddress)
					end
				end 	
				
			else
				$WAREHOUSEDOCS.Utils.emailLog( Str.Format( 'SQL result is empty: workID = %1, subWorkID = %2, taskID = %3', Str.ValueToString(workID), Str.ValueToString(subWorkID), Str.ValueToString(taskID) ) )
				return assoc{"ok":false, "errMsg":"SQL result is empty"}
			end
			
			//Assoc sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, config.SMTPSERVER, config.SMTPPORT)
			Assoc sessionSMTP = KERNEL::MailUtils.GetSMTPSession( prgCtx, 
													config.smtpServer, 
													config.smtpPort, 
													config.smtpssl, 
													config.smtpauth, 
													config.smtpUsername, 
													config.smtpPassword,
													config.smtpTimeout,
													config.SMTPHELOHostName )
			
			if( !sessionSMTP.ok )
				$WAREHOUSEDOCS.Utils.emailLog( Str.Format( 'SMTP session error: %1, workID = %2, subWorkID = %3, taskID = %4', Str.String(sessionSMTP), Str.ValueToString(workID), Str.ValueToString(subWorkID), Str.ValueToString(taskID) ) )
				return assoc{"ok":false, "errMsg":Str.String(sessionSMTP)}
			end
			
			String taskLink = 
			"<a href=""" + url + Str.Format("?func=work.EditTaskHeader&workid=%1&subworkid=%2&taskid=%3", workID, subWorkID, taskID) + "&nexturl=%2Fotcs%2Fcs%2Eexe%3Ffunc%3DPersonal%2EAssignments" + """>" + currentTaskInfo[1].SubWork_Title + "</a>"
/*			Str.Format("<a href='" + url + "?func=work.EditTaskHeader&workid=%1&subworkid=%2&taskid=%3&nexturl=%2Fotcs%2Fcs%2Eexe%3Ffunc%3DPersonal%2EAssignments'>%4</a>"
								, workID
								, subWorkID
								, taskID
								, currentTaskInfo[1].SubWork_Title)
*/
								
			Body = Str.Format("Dear Users,<div><br></div><div> " + \
					"Task %1 has been assigned to your group.</div><div><br></div> " + \
					"<div>Link to  task: %2 " + \
					"<br></div><div><br></div><div> <div>This e-mail is generated automatically. No reply is required.<br></div><div><br></div><div> "
					, currentTaskInfo[1].SubWork_Title
					, taskLink)
			
			//if Length( emails_List ) > 0 //TEM checks in -> if Length(rec)>0
				emailresult = KERNEL::MailUtils.SendMail(
					prgCtx, \
					sessionSMTP.mailSession,\
					emails_List,\
					sender,\
					subject,\
					Body,\
					undefined,\
					'text/html',\
					undefined,\
					undefined,\
					undefined,\
					undefined )
			//end
			
			if !( IsFeature(emailresult, 'OK') && emailresult.OK )
				$WAREHOUSEDOCS.Utils.emailLog( Str.Format( 'Error sending email: %1, workID = %2, subWorkID = %3, taskID = %4', emailresult.errmsg, Str.ValueToString(workID), Str.ValueToString(subWorkID), Str.ValueToString(taskID) ) )
				return assoc{"ok":false, "errMsg":Str.String(emailresult)}
			end
			
			$WAREHOUSEDOCS.Utils.emailLog( Str.Format( 'Notifications for users (%1) were successfully sent: workID = %2, subWorkID = %3, taskID = %4', Str.ValueToString(emails_List), Str.ValueToString(workID), Str.ValueToString(subWorkID), Str.ValueToString(taskID) ) )
			return assoc{"ok":true}
			
		end
		
	endscript
end
