package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public object #'DeliveryMethod-Task'# inherits TRANSMITTAL::DeliveryMethod::Task

	override function Assoc Send(\
			DAPINODE	transmittal,\
			Dynamic 	transData,\
			Dynamic 	nodeRights,\
			DAPINODE	transmittalListNode,\
			Dynamic		transListData,\
			List		recipientFilter = UNDEFINED,\
			Integer cacheId = 0 )

		Assoc		rtnval
		String		errMsg
		Dynamic		status
		Object		prgCtx
		Object		dbConnect
		Object		dapiCtx
		RecArray	recipients
		DAPINODE	tasklist
		DAPINODE	tasklistvol
		DAPINODE	task
		List		taskChangeList
		RecArray	userInfo
		Record		recip
		Assoc		createInfo
		Integer		tasklistID
		List		rightsList
		Assoc		right
		Assoc		change
		List		transChangeList
		Boolean		found
		Assoc		names
		Record		currentName
		Dynamic		tasklistRights
		Boolean		ok = TRUE
		Object		lltasklist = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTaskList )
		Object		lltranstask = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittalTask ) //$TypeTransmittalTask
		Object		lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType )
		status = $LLIAPI.NodeUtil.FindDapiCtx( transmittal )

		if ( status.OK )

			dapiCtx = status.DapiCtx
			prgCtx = dapiCtx.fPrgCtx
			dbConnect = dapiCtx.fDbConnect

		else

			ok = FALSE
			rtnval = status

		end

		Assoc events
		Dynamic cacheResult = $LLIAPI.CacheUtil.Load( prgCtx, cacheId )

		if cacheResult.ok and IsDefined( cacheResult.ObjectValue ) AND IsFeature( cacheResult.ObjectValue, 'Events' )

			events = cacheResult.ObjectValue.Events

		end

		if ( IsUnDefined( events ) )

			events = Assoc.CreateAssoc()

		end

		if ( !IsFeature( events, 'Task' ) || IsUndefined( events.Task ) )

			RecArray taskRecArray = RecArray.Create( { 'DeliveryMethod', 'TimeStamp', 'Message' } )
			events.Task = taskRecArray

		end

		RecArray.AddRecord( events.Task, { .fKey, Date.Now(), [TRANSMITTAL_HTMLLABEL.FetchingRecipientEmailid] } )
		/////////////////////////////////////////////////////////////////
		// Get the list of task recipients from the transmittalNode
		/////////////////////////////////////////////////////////////////

		if ( ok )

			status = lltransmittal.GetRecipients( transmittal, .fKey, recipientFilter )

			if ( status.OK )

				recipients = status.recipients

			else

				ok = FALSE
				rtnval = status

			end

		end

		/////////////////////////////////////////////////////////////////
		// Create transmittal task list in transmittal, or load
		// an existing one.
		/////////////////////////////////////////////////////////////////

		if ( ok )

			for currentName in transmittal.pMultilingual

				names.( currentName.LanguageCode ) = Str.Format( [TRANSMITTAL_HTMLLABEL._TaskList], currentName.Name )

			end

			status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND SubType=:A2", { transmittal.pID, $TypeTaskList } )

			if ( !status.OK )

				._MajorSendFailure( prgCtx, transmittal, status.ErrMsg )
				ok = FALSE
				rtnval = status

			elseif ( Length( status.Contents ) > 0 )

				tasklistID = status.Contents[ 1 ].DataID
				status = DAPI.GetNodeByID( dapiCtx.fSession, tasklistID )

				if ( IsError( status ) )

					._MajorSendFailure( prgCtx, transmittal, [TRANSMITTAL_ERRMSG.CouldNotLoadTransmittalTaskList] )
					RecArray.AddRecord( events.Task, { .fKey, Date.Now(), [TRANSMITTAL_HTMLLABEL.CouldNotLoadTransmittalTaskList] } )
					ok = FALSE

				else

					tasklist = status
					//TL Bug occures if first time tasklist creates without tasks
					tasklistRights = lltasklist.NodeRightsGet( tasklist )

				end

			else

				status = lltasklist.NodeAlloc( transmittal, names )

				if ( status.OK )

					tasklist = status.node
					status = lltasklist.NodeCreate( tasklist, transmittal )
					tasklistRights = lltasklist.NodeRightsGet( tasklist )

					if ( !status.OK )

						._MajorSendFailure( prgCtx, transmittal, status.ErrMsg )
						ok = FALSE
						rtnval = status

					end

				else

					._MajorSendFailure( prgCtx, transmittal, status.ErrMsg )
					ok = FALSE
					rtnval = status

				end

			end

		end

		RecArray.AddRecord( events.Task, { .fKey, Date.Now(), [TRANSMITTAL_HTMLLABEL.TransmittalTaskListLoaded] } )
		/////////////////////////////////////////////////////////////////
		// Get the task list volume node
		/////////////////////////////////////////////////////////////////

		if ( ok )

			status = lltasklist.NodeAssociatedVolumeGet( tasklist )

			if ( status.OK )

				tasklistvol = status.Volume

			else

				ok = FALSE
				rtnval = status
				._MajorSendFailure( prgCtx, transmittal, status.ErrMsg )

			end

		end

		RecArray.AddRecord( events.Task, { .fKey, Date.Now(), [TRANSMITTAL_HTMLLABEL.AddingTaskforRecipients] } )
		/////////////////////////////////////////////////////////////////
		// For each recipient add a task
		/////////////////////////////////////////////////////////////////

		if ( ok )

			createInfo.request = Assoc.CreateAssoc()
			createInfo.request.Priority = transListData.task_priority
			createInfo.request.DateDue = transData.due_date
			createInfo.request.Status = $Inbox.InboxUtil.fStatusPending
			createInfo.request.TransmittalID = transmittal.pID // link the task to a transmittal
			createInfo.request.FolderID = transData.doc_folder_id // link the task to the folder with generations
			//TL Change filling Comments instead Instructions
			createInfo.request.Comments = transData.comments

			//TL get disciplines from dictionary
			List Disciplines
			Record discipline 
			String query, PrName
			Assoc discip
			List logins
			RecArray user
			Integer i, PrID, prAttrID
			Dynamic res
			Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittal, transData, transListData)	
			
			for i = 1 to Length(headerData.headerData.FormData.Content.RootSet.Children)
				if headerData.headerData.FormData.Content.RootSet.Children[i].Name == 'Project_Name'
					prAttrID = headerData.headerData.FormData.Content.RootSet.Children[i].ID
				end
			end
			if prAttrID != 0
				PrName = headerData.headerData.FormData.DataAssoc.Values[1].(prAttrID).Values[1]
			end
			query = Str.Format("select p.Attr_RecordID from KPO_EDPM_ProjectNames p where p.Attr_Description = '%1'", PrName)
			res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
			
			if Length(res) >0
				PrID = res[1].Attr_RecordID
			end
			
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, 'select Attr_RecordID, Attr_Discipline as Discipline, Attr_SharedMail as SharedMail from KPO_EDPM_DisciplineEngineers')
			if IsError(status) || Length(status) < 1
				ok = FALSE
				rtnval.ok = ok
				rtnval.errMsg = 'No Disciplines Data in Dictionary'
			else
				for discipline in status
					discip = Assoc.FromRecord(discipline)
					discip.llusers = {}
					query = Str.Format("Select * from KPO_EDPM_DisciplinesForProjects dp where dp.disciplineID = '%1' and dp.projectID = %2",
																			discip.Attr_RecordID, PrID)
					res =  CAPI.Exec(prgCtx.fDBConnect.fConnection,query);
					//logins = Str.Elements(discip.EngineerLogins, ';')
					if Length(res)>0
						for i = 1 to Length(res)
							//need clarify if only users participate in DDM 
							user = UAPI.GetUser(prgCtx.USession().fSession, res[i].userLogin)
							if IsNotError(user)
								discip.llusers = List.SetAdd(discip.llusers, Assoc.FromRecord(user[1]))
							end										
						end
					end
					if (!ok)
						break 
					end
					status = $RECIPIENTS.Utils.GetContactIDFromName(prgCtx, discip.Discipline) // get task recipient id
					if status.ok
						discip.recipientID = status.dataID 
					end
					Disciplines = List.SetAdd(Disciplines, discip)
				end
			end
			//TL End
			
			
			Boolean isFound, isDiscipline
			List lUsers
			Integer j
			Assoc foundDiscipline, userDiscipline
			for recip in recipients
			
				//TL Try to recognise if contact is Discipline or contact user is in discipline
				isFound = false
				lUsers = {}
				isDiscipline = false
				userDiscipline = Assoc.CreateAssoc()
				foundDiscipline = Assoc.CreateAssoc()
				
				for i = 1 to Length(Disciplines)
					for j = 1 to  Length(Disciplines[i].llusers)
						if Disciplines[i].llusers[j].ID == recip.lluserid
							isFound = true
							break
						end
					end
					if isFound
						break
					end
				end
				
				if isFound
					for j = 1 to Length(Disciplines[i].llusers)
						lUsers = List.SetAdd(lUsers, Disciplines[i].llusers[j].ID)
					end
					userDiscipline = Disciplines[i]
				end
				for i = 1 to  Length(Disciplines)
					if Disciplines[i].Discipline == recip.last_name
						isDiscipline = true
						foundDiscipline = Disciplines[i]
						break
					end
				end 
				//TL End

				// first make sure the recipient lluserid exists

				if ( IsDefined( recip.lluserid ) || (isDiscipline && Length(foundDiscipline.llusers) > 0))//TL additional condition if discipline

					rightsList = nodeRights
					found = FALSE

					for right in rightsList

						if ( right.RightID == recip.lluserid )

							change = Assoc.CreateAssoc()
							change.Type = $LLIAPI.UpdateRightReplace
							change.PermType = right.PermType
							change.RightID = recip.lluserid
							change.Permissions = right.Permissions | $PSee | $PSeeContents
							transChangeList = { @transChangeList, change }
							found = TRUE

							break

						end

					end

					if ( !found && !isDiscipline) //TL additional condition "&& !isDiscipline"

						change = Assoc.CreateAssoc()
						change.Type = $LLIAPI.UpdateRightAdd
						change.PermType = DAPI.PERMTYPE_ACL
						change.RightID = recip.lluserid
						change.Permissions = $PSee | $PSeeContents
						transChangeList = { @transChangeList, change }
	
					end
					
					if isDiscipline
						
						for j = 1 to Length(foundDiscipline.llusers)
							found = FALSE
							for right in rightsList
								if ( right.RightID == foundDiscipline.llusers[j].ID )
									change = Assoc.CreateAssoc()
									change.Type = $LLIAPI.UpdateRightReplace
									change.PermType = right.PermType
									change.RightID = foundDiscipline.llusers[j].ID
									change.Permissions = right.Permissions | $PSee | $PSeeContents
									transChangeList = { @transChangeList, change }
									found = TRUE
									break
								end
							end
			
							if ( !found )
								change = Assoc.CreateAssoc()
								change.Type = $LLIAPI.UpdateRightAdd
								change.PermType = DAPI.PERMTYPE_ACL
								change.RightID = foundDiscipline.llusers[j].ID
								change.Permissions = $PSee | $PSeeContents
								transChangeList = { @transChangeList, change }
							end
						end 
						
					end


					if ( tasklistRights.OK )

						rightsList = tasklistRights.Rights
						found = FALSE

						if IsDefined( recip.lluserid )
						for right in rightsList

							if ( right.RightID == recip.lluserid )

								change = Assoc.CreateAssoc()
								change.Type = $LLIAPI.UpdateRightReplace
								change.PermType = right.PermType
								change.RightID = recip.lluserid
								change.Permissions = right.Permissions |
									 $PSee |
									 $PSeeContents |
									 $PModify |
									 $PEditAtts |
									 $PCreateNode |
									 $PRemoveNode |
									 $PDeleteVersions |
									 $PCheckout |
									 $PDelete
								taskChangeList = { @taskChangeList, change }
								found = TRUE

								break

							end

						end

						if ( !found && !isDiscipline) //TL additional condition "&& !isDiscipline"

							change = Assoc.CreateAssoc()
							change.Type = $LLIAPI.UpdateRightAdd
							change.PermType = DAPI.PERMTYPE_ACL
							change.RightID = recip.lluserid
							change.Permissions = $PSee |
								 $PSeeContents |
								 $PModify |
								 $PEditAtts |
								 $PCreateNode |
								 $PRemoveNode |
								 $PDeleteVersions |
								 $PCheckout |
								 $PDelete
							taskChangeList = { @taskChangeList, change }
	
							end
						end
						
						if isDiscipline
							for j = 1 to Length(foundDiscipline.llusers)
								found = False
								for right in rightsList
									if ( right.RightID == foundDiscipline.llusers[j].ID )
										change = Assoc.CreateAssoc()
										change.Type = $LLIAPI.UpdateRightReplace
										change.PermType = right.PermType
										change.RightID = foundDiscipline.llusers[j].ID
										change.Permissions = right.Permissions | $PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PDeleteVersions | $PCheckout | $PDelete
										taskChangeList = { @taskChangeList, change }
										found = TRUE
										break
									end
								end
			
								if ( !found )
									change = Assoc.CreateAssoc()
									change.Type = $LLIAPI.UpdateRightAdd
									change.PermType = DAPI.PERMTYPE_ACL
									change.RightID = foundDiscipline.llusers[j].ID
									change.Permissions = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PDeleteVersions | $PCheckout | $PDelete
									taskChangeList = { @taskChangeList, change }
								end
							end
						end

						// set up the task specific data
						if IsDefined( recip.lluserid )
							createInfo.request.Discipline = userDiscipline
							if Length(lUsers) > 0
								createInfo.request.AssignedTo = lUsers
							else
								createInfo.request.AssignedTo = { recip.lluserid }
							end
						end
						if isDiscipline
							createInfo.request.Discipline = foundDiscipline
							lUsers = {}
							for j = 1 to Length(foundDiscipline.llusers)
								lUsers = List.SetAdd(lUsers, foundDiscipline.llusers[j].ID)
							end
							createInfo.request.AssignedTo = lUsers
						end
						
						
						createInfo.request.RecipientID = recip.recipient_id // link to original contact
						createInfo.request.RoleKey = recip.role_key //TL add role key
						//TL Add Instructions field filling. Add additional info 
						String query = "SELECT " + \
								"trans_recipients.form_id " + \
								"FROM trans_recipients " + \
								"WHERE trans_id = :A1 " + \
								"AND trans_recipients.recipient_id = :A2"								
						status = CAPI.Exec( dbConnect.fConnection, query, transmittal.pID, recip.recipient_id)
						Dynamic formData
						Dynamic form
						Integer formID
						if ( IsNotError( status ) && Length( status ) > 0 )
							formID = status[1].form_id
							status = DAPI.GetNodeByID( dapiCtx.fSession, formID )
							if ( IsNotError( status ))
								form = status
								status = $Transmittal.Utils.GetFormData( form )								
								if ( IsNotError( status ) )
									formData = status.FormData
								end // if
							end // if
						end // if
						Integer instructionsID = 0
						String instructions
						for i = 1 to Length(formData.Content.RootSet.Children)
							if formData.Content.RootSet.Children[i].Name == 'Instructions'
								instructionsID = formData.Content.RootSet.Children[i].ID
								break
							end
						end
						DAPINODE docOriginal
						List docs ={}
						Assoc doc
						List l = {}
						if instructionsID != 0	
							instructions = formData.DataAssoc.Values[1].(instructionsID).Values[1] 					
							status = lltransmittal.GetDocuments(transmittal) 
							if status.ok
								for i = 1 to Length(status.Documents)
									docOriginal = DAPI.GetNodeByID(dapiCtx.fSession, status.Documents[i].pORIGINALID)
									if isError(docOriginal)
										ok = FALSE
										status = prgCtx.DSession().checkError(docOriginal)
										status.errMsg = .getErrorAsString(status)
										status.ok = ok
										rtnval = status
										break
									end
									doc = Assoc.CreateAssoc() 
									doc.Name = docOriginal.pName
									doc.Node = docOriginal
									if (Str.LocateI(instructions, doc.Name))
										docs = List.SetAdd(docs, doc)
										l = List.SetAdd(l, doc.Name)
									end					
								end
								if Length(l) == 0
									ok = FALSE
									rtnval.ok = ok
									rtnval.errMsg = 'Documents have not specified in Istructions or speciffied incorrectly'
								end
							end
							if (recip.role_key == 'R')
								createInfo.request.Instructions = Str.Format('List of documents pending your review:%1%2', Str.CRLF, Str.Join(l, Str.CRLF))
							end
							if (recip.role_key == 'A')
								createInfo.request.Instructions = Str.Format('List of documents pending your approval:%1%2', Str.CRLF, Str.Join(l, Str.CRLF))
							end
							if (recip.role_key == 'F')
								createInfo.request.Instructions = Str.Format('List of documents pending your comments consolidations:%1%2', Str.CRLF, Str.Join(l, Str.CRLF))
							end
							createInfo.request.reviewDocs = docs //add list of docs for review
						end 
						//TL End

						// we use the username to give each task a unique name
						//TL due to changes in task name userInfo not required 
						//userinfo = UAPI.GetByID( prgCtx.USession().fSession, recip.lluserid )

						// attempt to allocate the transmittal task														

						for currentName in transmittal.pMultilingual

							names.( currentName.LanguageCode ) = 
								//TL change name format
								//Str.Format( "%1 (%2)", currentName.Name, userInfo[ 1 ].name )
								Str.Format( "%1 (%2 %3-%4-Task)", currentName.Name, recip.first_name, recip.last_name, recip.role_key )

						end

						status = lltranstask.NodeAlloc( tasklist, names )

						// attempt to create the transmittal task

						if ( status.OK )

							task = status.node

							// Reset the sender if this is running within an agent.

							if ( transData.sender_id != dapiCtx.fUserID )

								task.pUserID = transData.sender_id
								task.pCreatedBy = transData.sender_id

							end

							status = lltranstask.NodeCreate( task, tasklistvol, createInfo )

							if ( status.OK ) // give this user permissions on the task and generations

								// Task successfully created. Add acknowledgement if needed.

								if ( IsDefined( recip.ack_type ) ) // in V1 we only support ack'ing on the whole transmittal

									status = ._AddAckRequired( dbConnect.fConnection, transmittal.pid, recip.recipient_id )

									if ( !status.OK )

										._MinorSendFailure( prgCtx, transmittal, recip.recipient_id, status.ErrMsg )

									end

								end
								
								//TL Task Notification
								Assoc		sessionSMTP 
								CAPICONNECT	capiConn	= prgCtx.fDBConnect.fConnection	// capi connection variable
								Assoc 		config		= $LLAgent.Utils.ConfigLoad( capiConn, 100 )
								String		sender
								Assoc		templateReview
								Assoc		templateApprove
								Assoc		templateConsolidate
								String		subjectReview
								String		subjectApprove
								String		subjectConsolidate
								String		bodyReview
								String		bodyApprove
								String		bodyConsolidate
								Assoc		emailresult
								List		emails_list
								String		message
								String		subject
								Assoc		documentsFormData
								String		docName, docRevision, docTitle
								Record		r
								Integer		descriptionID
								String		docsHTML
								
								//sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, config.SMTPSERVER, config.SMTPPORT)
								
								sessionSMTP = KERNEL::MailUtils.GetSMTPSession( prgCtx, 
													config.smtpServer, 
													config.smtpPort, 
													config.smtpssl, 
													config.smtpauth, 
													config.smtpUsername, 
													config.smtpPassword,
													config.smtpTimeout,
													config.SMTPHELOHostName )
								
								if( sessionSMTP.ok )
								
									//////////////////////////////////////////////////////////////
									// Get the Sender's email (who clicked "Send Transmittal")
									//////////////////////////////////////////////////////////////
									/*if ( transListData.use_sender == 1 )
										sender = transListData.sender_address
									else		
										rtnval = TRANSMITTAL::DeliveryMethod::EmailMethods._GetSender(prgCtx, transmittal)
										if rtnval.OK
											sender = rtnval.email
										else
											errMsg = [TRANSMITTAL_ERRMSG.CouldNotRetrieveSender]
											._MinorSendFailure(prgCtx, transmittal, recip.recipient_id, errMsg)
											return rtnval
										end
									end*/
									sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
									
									status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMReviewTask'")
									if IsNotError(status) && Length (status) > 0
										templateReview = Assoc.FromRecord(status[1])
									else
										errMsg = 'Could not get Notification Template'
										._MinorSendFailure(prgCtx, transmittal, recip.recipient_id, errMsg)
									end	
									
									status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMApprovalTask'")
									if IsNotError(status) && Length (status) > 0
										templateApprove = Assoc.FromRecord(status[1])
									else
										errMsg = 'Could not get Notification Template'
										._MinorSendFailure(prgCtx, transmittal, recip.recipient_id, errMsg)
									end
									
									status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMConsolidateTask'")
									if IsNotError(status) && Length (status) > 0
										templateConsolidate = Assoc.FromRecord(status[1])
									else
										errMsg = 'Could not get Notification Template'
										._MinorSendFailure(prgCtx, transmittal, recip.recipient_id, errMsg)
									end
									
									//////////////////////////////////////////////////////////////			
									// Set the Subject to the name of the transmittal
									//////////////////////////////////////////////////////////////			
									subjectReview = Str.Replace(templateReview.Subject, '%transmittalNumber%', transmittal.pName)
									subjectApprove = Str.Replace(templateApprove.Subject, '%transmittalNumber%', transmittal.pName)
									subjectConsolidate = Str.Replace(templateConsolidate.Subject, '%transmittalNumber%', transmittal.pName)
									
									//////////////////////////////////////////////////////////////////////////////////////
									//SEND EMAIL TO ALL THE RECIPIENTS
									/////////////////////////////////////////////////////////////////////////////////////
									emailresult = Assoc.CreateAssoc()
									
									//Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittal, transData, transListData)	
									String PO, PON, ProjectN, IssueReason 		
									Integer POID = 0, IssuedID = 0, ProjectNameID = 0
									
									Integer CatID
									DAPINODE document
									Object attrData
									String SupplierDocumentNumber
									Integer projectNameAttrId
									String projectName
									Integer supplierNameAttrId
									String supplierName
									Integer PONumberAttrId
									String PONumber
									Integer CONAttrId
									String CON
									String currentPrimaryKey
									Integer dictionaryValue
									String dictionaryTableName
									List cat
									Dynamic values
									
									for i = 1 to Length(headerData.headerData.FormData.Content.RootSet.Children)
										if headerData.headerData.FormData.Content.RootSet.Children[i].Name == 'PO'
											POID = headerData.headerData.FormData.Content.RootSet.Children[i].ID
										end
										if headerData.headerData.FormData.Content.RootSet.Children[i].Name == 'Issue_Reason'
											IssuedID = headerData.headerData.FormData.Content.RootSet.Children[i].ID
										end
										if headerData.headerData.FormData.Content.RootSet.Children[i].Name == 'Project_Name'
											ProjectNameID = headerData.headerData.FormData.Content.RootSet.Children[i].ID
										end
									end
									if POID != 0
										PO = headerData.headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
										PON = headerData.headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
									else
										ok = FALSE
										rtnval.ok = ok
										rtnval.errMsg = 'Could not find PO atribute in Transmittal Data'
									end
									if ProjectNameID != 0
										ProjectN = headerData.headerData.FormData.DataAssoc.Values[1].(ProjectNameID).Values[1]
									else
										ok = FALSE
										rtnval.ok = ok
										rtnval.errMsg = 'Could not find Project Name atribute in Transmittal Data'
									end
									if IssuedID != 0
										IssueReason = headerData.headerData.FormData.DataAssoc.Values[1].(IssuedID).Values[1]
									end
									
									docsHTML = \
										'<table style="border-collapse:collapse" border=0 cellspacing=0 cellpadding=0>' + Str.CRLF + \
											'<tr>' + Str.CRLF + \
												'<td style="font-weight:bold;border:solid black 1.0pt;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Document Number</td>' + Str.CRLF + \
												'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Document Description</td>' + Str.CRLF + \
												'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">CON / PO Number</td>' + Str.CRLF + \
												'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Project</td>' + Str.CRLF + \
												'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Contractor / Vendor / Supplier</td>' + Str.CRLF + \
												'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Revision Number</td>' + Str.CRLF + \
											'</tr>' + Str.CRLF
									
									documentsFormData = $TRANSMITTAL.TransmittalManager.GetDocumentsFormData(prgCtx, transData, transListData)								
									for r in documentsFormData.documentsData.Documents 
										docName = r.Name
										docRevision = r.DisplayVersion
										for i = 1 to Length(r.FormData.Content.RootSet.Children)
											if r.FormData.Content.RootSet.Children[i].Name == 'Description'
												descriptionID = r.FormData.Content.RootSet.Children[i].ID
											end
										end
										docTitle = r.FormData.DataAssoc.Values[1].(descriptionID).Values[1] 
										for i = 1 to Length(createInfo.request.reviewDocs)
											if createInfo.request.reviewDocs[i].Name == docName
												SupplierDocumentNumber = ''
												projectName = ''
												supplierName = ''
												PONumber = ''
												CON = ''
												document = createInfo.request.reviewDocs[i].Node 
												CatID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID(prgCtx, document.pID);
												if IsDefined(CatID)
													attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( prgCtx, document.pID, document.pVersionNum )
													attrData.DBGet()	 
													values = attrData.ValueGetByAttrName(CatID, [TRANSMITTALEXTENSION_ATTRNAME.SupplierDocumentNumber])
													if IsDefined(values) && Length(values) > 0
														SupplierDocumentNumber = values[1]
													end
												end
												for cat in Assoc.Keys( attrData.fDefinitions )
													for j = 1 to Length( attrData.fDefinitions.( cat ).Children )
														if attrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.ProjectName]
															projectNameAttrId = attrData.fDefinitions.( cat ).Children[j].ID
															dictionaryTableName = attrData.fDefinitions.( cat ).Children[j].DictionaryTableName	
															currentPrimaryKey = attrData.fDefinitions.( cat ).Children[j].CurrentPrimaryKey	
															dictionaryValue = attrData.fData.( cat ).Values[1].( projectNameAttrId ).Values[1]
															status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(prgCtx, [TRANSMITTALEXTENSION_ATTRDICT.ProjectAtrDescription], dictionaryTableName, currentPrimaryKey, dictionaryValue)
															if status.ok
																projectName = status.value
															end
														end				
														if attrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.SupplierName]
															supplierNameAttrId = attrData.fDefinitions.( cat ).Children[j].ID
															dictionaryTableName = attrData.fDefinitions.( cat ).Children[j].DictionaryTableName	
															currentPrimaryKey = attrData.fDefinitions.( cat ).Children[j].CurrentPrimaryKey	
															dictionaryValue = attrData.fData.( cat ).Values[1].( supplierNameAttrId ).Values[1]
															status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(prgCtx, [TRANSMITTALEXTENSION_ATTRDICT.SupplierAtrDescription], dictionaryTableName, currentPrimaryKey, dictionaryValue)
															if status.ok
																supplierName = status.value
															end
														end
														if attrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.PONumber]
															PONumberAttrId = attrData.fDefinitions.( cat ).Children[j].ID
															dictionaryTableName = attrData.fDefinitions.( cat ).Children[j].DictionaryTableName	
															currentPrimaryKey = attrData.fDefinitions.( cat ).Children[j].CurrentPrimaryKey	
															dictionaryValue = attrData.fData.( cat ).Values[1].( PONumberAttrId ).Values[1]
															status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(prgCtx, [TRANSMITTALEXTENSION_ATTRDICT.PONumberAttrCode], dictionaryTableName, currentPrimaryKey, dictionaryValue)
															if status.ok
																PONumber = status.value
															end
														end	
														if attrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.CON]
															CONAttrId = attrData.fDefinitions.( cat ).Children[j].ID
															CON = attrData.fData.( cat ).Values[1].( CONAttrId ).Values[1]
														end			
													end
												end
												docsHTML += \
													'<tr>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + docName + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + docTitle + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(CON) && CON != '' ? (CON + ' / ') : '') + PONumber + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + projectName + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + supplierName + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + docRevision + '</td>' + Str.CRLF + \
													'</tr>' + Str.CRLF
												break
											end
										end
									end
									
									docsHTML += '</table>'
									
									bodyReview = Str.Replace(templateReview.Message, '%transmittalNumber%', transmittal.pName)
									bodyApprove = Str.Replace(templateApprove.Message, '%transmittalNumber%', transmittal.pName)
									bodyConsolidate = Str.Replace(templateConsolidate.Message, '%transmittalNumber%', transmittal.pName)
									
									bodyReview = Str.Replace(bodyReview, '%taskLink%', Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTask">%3</a>', config.URL, task.pID, task.pName))
									bodyApprove = Str.Replace(bodyApprove, '%taskLink%', Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTask">%3</a>', config.URL, task.pID, task.pName))
									bodyConsolidate = Str.Replace(bodyConsolidate, '%taskLink%', Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTask">%3</a>', config.URL, task.pID, task.pName))
									
									bodyReview = Str.Replace(bodyReview, '%documents%', docsHTML)
									bodyApprove = Str.Replace(bodyApprove, '%documents%', docsHTML)
									bodyConsolidate = Str.Replace(bodyConsolidate, '%documents%', docsHTML)
									
									emails_List = {recip.email}
									
									if (recip.role_key == 'R')
										subject = subjectReview
										message = bodyReview
									end
									if (recip.role_key == 'A')
										subject = subjectApprove
										message = bodyApprove
									end
									if (recip.role_key == 'F')
										subject = subjectConsolidate
										message = bodyConsolidate
									end
									
									subject += ' (' + PON + ', ' + ProjectN + ', ' + IssueReason + ')'  
									assoc transAuditRec = assoc{ \
										"NodeID" : transmittal.pID, \
										"NodeName" : transmittal.pName, \
										"Discipline": "", \ 
										"To" : ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.', \ 
										"From" : sender, \
										"Performer" : prgCtx.fUSession.fUserName, \
										"Status": "successfully sent" \
									}
									if Length( emails_List ) > 0
										emailresult = KERNEL::MailUtils.SendMail(
											prgCtx,
											sessionSMTP.mailSession,\
											emails_List,\
											sender,\
											subject,\
											message,\
											undefined,\
											'text/html',\
											undefined,\
											undefined,\
											undefined,\
											undefined )
									end
									
									if !(IsFeature(emailresult, 'OK') && emailresult.OK)
										errMsg = emailresult.errmsg
										transAuditRec.Status = errMsg
										._MinorSendFailure(prgCtx, transmittal, recip.recipient_id, errMsg)
									end
									$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
								end
								//TL End Task Notification
								
								._SendSuccess( prgCtx, transmittal, recip.recipient_id )
								
							else // task could not be created
								
								ok = FALSE
								rtnval = status
								._MinorSendFailure( prgCtx, transmittal, recip.recipient_id, rtnval.ErrMsg )
								
							end // if task created
							
						else
							
							ok = FALSE
							rtnval = status
							._MinorSendFailure( prgCtx, transmittal, recip.recipient_id, rtnval.ErrMsg )
							
						end
						
					else // task could not be allocated
						
						ok = FALSE
						rtnval = status
						._MinorSendFailure( prgCtx, transmittal, recip.recipient_id, status.ErrMsg )
						
					end // if task allocated
					
				else // lluserid does not exist. Error!
					
					ok = FALSE
					errMsg = Str.Format( [TRANSMITTAL_ERRMSG.Contact1DoesntHaveLLID], recip.contact_id )
					._MinorSendFailure( prgCtx, transmittal, recip.recipient_id, errMsg )
					
				end // if userid is defined
				
			end // for recipients
			
			/////////////////////////////////////////////////////////////////
			// Apply permissions on the task for each recipient
			/////////////////////////////////////////////////////////////////
			status = lltasklist.NodeRightsUpdate( tasklist, taskChangeList )
			
			if ( !status.OK )
				
				ok = FALSE
				errMsg = [TRANSMITTAL_ERRMSG.CouldNotApplyPermissionsToTaskList]
				._MajorSendFailure( prgCtx, transmittal, errMsg )
				
			end
			
			/////////////////////////////////////////////////////////////////
			// Apply permissions on the transmittal for each recipient
			/////////////////////////////////////////////////////////////////
			status = lltransmittal.NodeRightsUpdate( transmittal, transChangeList )
			
			if ( !status.OK )
			
				ok = FALSE
				errMsg = "Could not apply permissions to transmittal."
				._MajorSendFailure( prgCtx, transmittal, errMsg )
			
			end
			
		end
		
		if ( IsUndefined( rtnval.OK ) )
			
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			
		end
		
		if( rtnval.ErrMsg == '' )
			
			RecArray.AddRecord( events.Task, { .fKey, Date.Now(), [TRANSMITTAL_HTMLLABEL.TaskSendfinish] } )
			
		else
			
			RecArray.AddRecord( events.Task, { .fKey, Date.Now(), rtnval.ErrMsg } )
			
		end
		
		if cacheResult.ok and IsDefined( cacheResult.ObjectValue ) AND IsFeature( cacheResult.ObjectValue, 'Events' )
			
			cacheResult.ObjectValue.Events = events
			$LLIApi.CacheUtil.Update( prgCtx, cacheId, cacheResult.ObjectValue )
			
		end
		
		return rtnval
		
	end
	
	function string getErrorAsString(assoc err)
		
		string res = ''
		dynamic e
		for e in err.errorList
			res += Str.format("%1;", e.errMsg)
		end
		
		return res
	end

end
