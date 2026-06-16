package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public object #'TransmittalTask WebNode'# inherits TRANSMITTAL::#'TransmittalTask WebNode'#
		
	override script Action-BrowseTask2_PartialEdit
	
			
				/*
				 * Save a subset of task data.  This is a "partial" edit.  A "full" edit is only performed if
				 * the user has $PEditPerms
				 * 
				 * @param {Assoc} parm	Request parameters
				 * 
				 */
				function void BrowseTask2_PartialEdit( \
					Assoc		parm )
					
					Assoc		names
					Assoc		updateInfo
					Dynamic		result = assoc{"ok": true}
					
					Assoc		response	= parm.response
					Object		prgCtx		= parm.prgCtx
					Record		request		= parm.request
					Assoc		err			= response.error
					DAPINODE	node		= request.node
					Object		dbConnect	= prgCtx.fDBConnect
					Object		llnode		= .LLNode()
					Object		prgCtxAdm	 = $sscommon.Utils.GetAdminPrgCtx()
					assoc 		transAuditRec
					
					Dynamic 	dbRes, status, oldUser
					RecArray	user
					Assoc		userAss
					Assoc		newUser
					Assoc		extData
					DAPINODE	transmittal
					Object		lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem($TypeTransmittal)
					CAPICONNECT	capiConn	= prgCtx.fDBConnect.fConnection
					Assoc		config		= $LLAgent.Utils.ConfigLoad( capiConn, 100 )
					
				//TL add newUser to extendedData
			if parm.request.TLbrowsetask == '1'
				if isFeature(request, "AssignedTo") && isDefined(request.AssignedTo) && request.AssignedTo != 0
					String query = "select * from KUAF k where k.ID = %1"
					query = Str.Format(query, request.AssignedTo)
					dbRes = CAPI.Exec(dbConnect.fConnection, query)
					if Length(dbRes)>0
						user = UAPI.GetUser(prgCtx.USession().fSession, dbRes[1].Name )
						if (user)
							extData = node.pExtendedData
							dynamic attr
							userAss = Assoc.FromRecord( user[ 1 ] )
							for attr in Assoc.keys(extData.Discipline.llusers[1])
								if isFeature(userAss, attr)
									newUser.(attr) = userAss.(attr)
								end
							end
							
							
							//clean old users from extData 
							for oldUser in extData.Discipline.llusers
								extData.Discipline.llusers = List.SetRemove(extData.Discipline.llusers, oldUser )	
							end
							
							extData.Discipline.llusers = List.SetAdd(extData.Discipline.llusers, newUser )
							node.pExtendedData = extData
						
						
							dbRes = llnode.NodeUpdate(node)
							if dbRes.ok
								updateInfo.editPerformer = TRUE	
							end	
						end
					end
				end
	
			end
			
				//TL
			/*String taskLink = Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTask">link</a>', Str.Elements(request.HTTP_REFERER, '?')[1], request.objId)
			String taskListLink = Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTaskList">link</a>', Str.Elements(request.HTTP_REFERER, '?')[1], -request.node.pPARENTID) */
			String taskLink = Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTask">link</a>', config.URL, request.objId)
			String taskListLink = Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTaskList">link</a>', config.URL, -request.node.pPARENTID)
			Boolean isApprovalTask = Str.StringToValue(request.isApprovalTask) 
			Boolean isConsolidateTask = Str.StringToValue(request.isConsolidateTask)
			Integer i, j, k, x, count, completed, roleFCount
			DAPINODE taskListNode
			List tasks
			Assoc iExtData, createRes
			Object admPrgCtx = $CMBASE.Utils.GetAdminPrgCtx()
			List approverMailList, OrigDocsAss
			List consolidatorMailList

			if ( ( request.Status == -1 ) && !( request.status == request.node.pStatus ) )
				if !isApprovalTask && !isConsolidateTask
					extData = node.pExtendedData
					for k = 1 to Length(extData.reviewDocs)				
						node.pExtendedData = extData
						taskListNode = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, node.pParentID) 
						tasks = DAPI.ListSubNodes(taskListNode, '', '', '', false, 0)
						
						count = 0
						completed = 0
						roleFCount = 0	
						for i = 1 to Length(tasks)
							iExtData = tasks[i].pExtendedData
							if iExtData.RoleKey == 'F'
								for j = 1 to Length(iExtData.reviewDocs)
									if iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name 
										for x = 1 to Length(iExtData.Discipline.llusers)
											consolidatorMailList = List.SetAdd(consolidatorMailList, iExtData.Discipline.llusers[x].MailAddress) 
										end
										if IsDefined(iExtData.Discipline.SharedMail) && iExtData.Discipline.SharedMail != '' && IsDefined(Str.Locate(iExtData.Discipline.SharedMail, '@'))
											consolidatorMailList = List.SetAdd(consolidatorMailList, iExtData.Discipline.SharedMail)
										end
										roleFCount += 1
										break
									end	
								end
							end
							if iExtData.RoleKey == 'R'
								for j = 1 to Length(iExtData.reviewDocs)
									if iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name 
										count +=1
										if ( tasks[i].pStatus == -1 ) || ( tasks[i].pStatus == -2 )
											completed += 1
										end
										break
									end	
								end
							end
						end
						if roleFCount == 0
							for i = 1 to Length(tasks)
								iExtData = tasks[i].pExtendedData
								if iExtData.RoleKey == 'A'
									for j = 1 to Length(iExtData.reviewDocs)
										if iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name 
											for x = 1 to Length(iExtData.Discipline.llusers)
												consolidatorMailList = List.SetAdd(consolidatorMailList, iExtData.Discipline.llusers[x].MailAddress) 
											end
											if IsDefined(iExtData.Discipline.SharedMail) && iExtData.Discipline.SharedMail != '' && IsDefined(Str.Locate(iExtData.Discipline.SharedMail, '@'))
												consolidatorMailList = List.SetAdd(consolidatorMailList, iExtData.Discipline.SharedMail)
											end
											break
										end	
									end
								end
							end
						end
						extData.reviewDocs[k].isReviewed = true 
					end
					node.pExtendedData = extData
					
					if ( ._IsNotError( dbConnect, result, err ) ) && completed + 1 >= count  && Length(consolidatorMailList) > 0
						//Send notification to Approver
						Assoc sessionSMTP
						CAPICONNECT capiConn = prgCtx.fDBConnect.fConnection
						Assoc config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )
						String sender	
						Dynamic status
						Assoc template
						String subject	
						String docsHTML, docHTML
						String body	
						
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
							sender = config.DftMsgFromAddress
													
							status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMDocumentsReviewed'")
							if IsNotError(status) && Length (status) > 0
								template = Assoc.FromRecord(status[1])
							else
								result.ok = false
								result.errMsg = 'Could not get Notification template'
							end	
							
							if ( ._IsNotError( dbConnect, result, err ) )
								status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, extData.TransmittalID)
								if IsNotError(status)
									transmittal = status
								else
									result.ok = false
									result.errMsg = 'Could not get Transmittal Node'
								end
							end
							
							
							DAPINODE translistNode = DAPI.GetNodeById(prgCtxAdm.fDSession.fSession, transmittal.pParentID)
							Dynamic transListData = $LLIAPI.LLNodeSubsystem.GetItem(translistNode.pSubType).GetMetadata(translistNode).Metadata
							Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittal, lltransmittal.GetMetadata(transmittal).Metadata, transListData)	
							String PON, ProjectN, IssueReason 		
							Integer POID = 0, IssuedID = 0, ProjectNameID = 0  
							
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
								PON = headerData.headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
							else
								result.ok = False
								result.errMsg = 'Could not find PO atribute in Transmittal Data'
							end
							if ProjectNameID != 0
								ProjectN = headerData.headerData.FormData.DataAssoc.Values[1].(ProjectNameID).Values[1]
							else
								result.ok = False
								result.errMsg = 'Could not find Project Name atribute in Transmittal Data'
							end
							if IssuedID != 0
								IssueReason = headerData.headerData.FormData.DataAssoc.Values[1].(IssuedID).Values[1]
							end	
							
							
							if ( ._IsNotError( dbConnect, result, err ) )
								subject = Str.Replace(template.Subject, '%transmittal%', transmittal.pName)	
								subject += ' (' + PON + ', ' + ProjectN + ', ' + IssueReason + ')' 												
								body = Str.Replace(template.Message, '%transmittal%', transmittal.pName)
							  	body = Str.Replace(body, '%tasklist%', taskListLink)
								body = Str.Replace(body, '%task%', taskLink)
							  	result = KERNEL::MailUtils.SendMail(
							  		prgCtx,
							  		sessionSMTP.mailSession,\
									consolidatorMailList,\
									sender,\
									subject,\
									body,\
									undefined,\
									'text/html',\ 
									undefined,\
									undefined,\
									undefined,\
									undefined )
								
								list emails_list = consolidatorMailList
								transAuditRec = assoc{ \
									"NodeID" : transmittal.pID, \
									"NodeName" : transmittal.pName, \
									"Discipline": iExtData.Discipline.Discipline, \
									"To" : ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.', \ 
									"From" : sender, \
									"Performer" : prgCtx.fUSession.fUserName, \
									"Status": "successfully sent" \
								}
								string errMsg
								transAuditRec.Status = "successfully sent"
								if (!result.ok)
									errMsg = result.errmsg
									transAuditRec.Status = errMsg
								end
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
							
							end															
						end
					end
				end
				if isConsolidateTask
					extData = node.pExtendedData
					for k = 1 to Length(extData.reviewDocs)
						taskListNode = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, node.pParentID) 
						tasks = DAPI.ListSubNodes(taskListNode, '', '', '', false, 0)
						for i = 1 to Length(tasks)
							iExtData = tasks[i].pExtendedData
							if iExtData.RoleKey == 'R'
								for j = 1 to Length(iExtData.reviewDocs)
									if iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name 
										iExtData.reviewDocs[j].isReviewed = true 
										break
									end	
								end
								tasks[i].pExtendedData = iExtData 
								count = 0
								for j = 1 to Length(iExtData.reviewDocs)
									if IsFeature(iExtData.reviewDocs[j], 'isReviewed')
										count += 1
									end
								end
								if count == Length(iExtData.reviewDocs)
									tasks[i].pStatus = -1
								end
								result = llnode.NodeUpdate(tasks[i])
							end
							if iExtData.RoleKey == 'A'
								for j = 1 to Length(iExtData.reviewDocs)
									if iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name 
										for x = 1 to Length(iExtData.Discipline.llusers)
											approverMailList = List.SetAdd(approverMailList, iExtData.Discipline.llusers[x].MailAddress) 
										end
										if IsDefined(iExtData.Discipline.SharedMail) && iExtData.Discipline.SharedMail != '' && IsDefined(Str.Locate(iExtData.Discipline.SharedMail, '@'))
											approverMailList = List.SetAdd(approverMailList, iExtData.Discipline.SharedMail)
										end 
										break
									end	
								end
							end
						end
						extData.reviewDocs[k].isConsolidated = true 
					end
					node.pExtendedData = extData
					
					/*if ( ._IsNotError( dbConnect, result, err ) )  && Length(approverMailList) > 0
						//Send notification to Approver
						Assoc sessionSMTP	
						CAPICONNECT capiConn = prgCtx.fDBConnect.fConnection
						Assoc config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )	
						String sender	
						Dynamic status
						Assoc template
						String subject	
						DAPINODE transmittal
						String docsHTML, docHTML
						String body
						Object lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem($TypeTransmittal)	
						
						sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, config.SMTPSERVER, config.SMTPPORT)							
						if( sessionSMTP.ok )					
							sender = config.DftMsgFromAddress
							
							
							status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMDocumentsConsolidated'")
							if IsNotError(status) && Length (status) > 0
								template = Assoc.FromRecord(status[1])
							else
								result.ok = false
								result.errMsg = 'Could not get Notification template'
							end	
							
							if ( ._IsNotError( dbConnect, result, err ) )
								status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, extData.TransmittalID)
								if IsNotError(status)
									transmittal = status
								else
									result.ok = false
									result.errMsg = 'Could not get Transmittal Node'
								end
							end
							
							
							DAPINODE translistNode = DAPI.GetNodeById(prgCtx.fDSession.fSession, transmittal.pParentID)
							Dynamic transListData = $LLIAPI.LLNodeSubsystem.GetItem(translistNode.pSubType).GetMetadata(translistNode).Metadata 
							Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittal, lltransmittal.GetMetadata(transmittal).Metadata, transListData)	
							String PON, ProjectN, IssueReason 		
							Integer POID = 0, IssuedID = 0, ProjectNameID = 0  
					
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
								PON = headerData.headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
							else
								result.ok = False
								result.errMsg = 'Could not find PO atribute in Transmittal Data'
							end
							if ProjectNameID != 0
								ProjectN = headerData.headerData.FormData.DataAssoc.Values[1].(ProjectNameID).Values[1]
							else
								result.ok = False
								result.errMsg = 'Could not find Project Name atribute in Transmittal Data'
							end
							if IssuedID != 0
								IssueReason = headerData.headerData.FormData.DataAssoc.Values[1].(IssuedID).Values[1]
							end
							
							
							if ( ._IsNotError( dbConnect, result, err ) )
								subject = Str.Replace(template.Subject, '%transmittal%', transmittal.pName)
								subject += ' (' + PON + ', ' + ProjectN + ', ' + IssueReason + ')'													
								body = Str.Replace(template.Message, '%transmittal%', transmittal.pName)
							  	body = Str.Replace(body, '%tasklist%', taskListLink)
								body = Str.Replace(body, '%task%', taskLink)
							  	result = KERNEL::MailUtils.SendMail(
							  		  prgCtx,
							  		  sessionSMTP.mailSession,\
									  approverMailList,\
									  sender,\
									  subject,\
									  body,\
									  undefined,\
									  'text/html',\ 
									  undefined,\
									  undefined,\
									  undefined,\
									  undefined )
								
								list emails_list = approverMailList
					 			transAuditRec = assoc{ \
									"NodeID" : transmittal.pID, \
									"NodeName" : transmittal.pName, \
									"Discipline": iExtData.Discipline.Discipline, \
									"To" : ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.', \ 
									"From" : sender, \
									"Performer" : prgCtx.fUSession.fUserName, \
									"Status": "successfully sent" \
								}
								string errMsg
								transAuditRec.Status = "successfully sent"
								if (!result.ok)
									errMsg = result.errmsg
									transAuditRec.Status = errMsg
								end
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
								
							end															
						end
					end*/
				end
				if isApprovalTask	
					List docNamesA = {}	
					List TasksA = {}
					result.ok = true
					extData = node.pExtendedData
					for k = 1 to Length(extData.reviewDocs)
						docNamesA = List.SetAdd(docNamesA, extData.reviewDocs[k].Name)
						taskListNode = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, node.pParentID) 
						tasks = DAPI.ListSubNodes(taskListNode, '', '', '', false, 0)
						for i = 1 to Length(tasks)
							iExtData = tasks[i].pExtendedData
							if iExtData.RoleKey == 'F' 
								for j = 1 to Length(iExtData.reviewDocs)
									if !IsFeature(iExtData.reviewDocs[j], 'isConsolidated') && iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name
										result.errMsg = [TRANSMITTALEXTENSION_MESSAGE.NotAllConsolidated]
										result.ok = false 
										break
									end
									if !result.ok
										break
									end
								end
							end
						end
						if !result.ok
							break
						end
						result = $KPOTRANSMITTALEXTENSION.Utils.setApproveMark(node.pID, ExtData.reviewDocs[k].Name, prgCtx.fUserID)
						extData.reviewDocs[k].isApproved = true 
						extData.reviewDocs[k].approvedBy = prgCtx.fUserID
					end
					node.pExtendedData = extData
					
					//Check if need DCC notification (do not notify each approval in case of Books, 
					//but only once after all tasks finished)
					Boolean needToNotify = false
					Integer x, c = 0
					String sqlStr
					Dynamic sqlRes
					
					for i = 1 to Length(tasks)
						iExtData = tasks[i].pExtendedData
						if iExtData.RoleKey == 'A'
							TasksA =  List.SetAdd(TasksA, tasks[i])
						end
					end

					for x = 1 to Length(TasksA)
						//if TasksA[x].pStatus == -1
						if ( TasksA[x].pStatus == -1 ) || ( TasksA[x].pStatus == -2 )
							c += 1
						end
					end
					
					sqlStr = "select distinct N.Nickname, DT.Name, D.Name from DTreeCore D " + \
							"inner join DTreeCore DT on DT.OriginDataID = D.DataID " + \
							"inner join DTreeAncestors DA on DT.DataID = DA.DataID " + \
							"inner join DTreeAncestors DTA on DTA.DataID = DT.DataID " + \
							"inner join Nickname N on N.ID = DTA.AncestorID " + \
							"where D.Name in (%1) and DT.Deleted = 0 and DT.OriginDataID <> 0 and N.Nickname = 'WORKPACKS_FOLDER'"
					sqlStr = Str.Format(sqlStr, "'" + Str.Join(docNamesA, "', '") + "'")
					sqlRes = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
							
					if !IsError(sqlRes) && Length(sqlRes) > 0
						needToNotify = false
					end
					
					if (c == Length(TasksA) - 1) 
						needToNotify = true
					end
					
					if ( ._IsNotError( dbConnect, result, err ) ) && needToNotify
						//Send notification to DCC
						Assoc sessionSMTP	
						CAPICONNECT capiConn = prgCtx.fDBConnect.fConnection
						Assoc config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )	
						String sender	
						Dynamic status
						Assoc template
						String subject	
						//String docsHTML, docHTML
						String body
						Assoc settings
						
						status = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
						if ( isNotError( status ) && isDefined( status ) ) 
							settings = status
						else
							result.ok = false
							result.errMsg = 'Could not get settings from Administration Panel'
						end	
						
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
							sender = config.DftMsgFromAddress
							
							status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMDocumentsApproved'")
							if IsNotError(status) && Length (status) > 0
								template = Assoc.FromRecord(status[1])
							else
								result.ok = false
								result.errMsg = 'Could not get Notification template'
							end	
							
							if ( ._IsNotError( dbConnect, result, err ) )
								status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, extData.TransmittalID)
								if IsNotError(status)
									transmittal = status
								else
									result.ok = false
									result.errMsg = 'Could not get Transmittal Node'
								end
							end
							
							String Revision
							String ReturnCode
							String TitleEn
							String TitleRu
							String Title
							String separator
							DAPINODE document
							Integer CatID
							Object attrData
							List values
							Dynamic cat
							String currentPrimaryKey
							Integer dictionaryValue
							String dictionaryTableName
							Integer returnCodeAttrId
							String docLink 
							String PON, ProjectN, IssueReason 		
							Integer POID = 0, IssuedID = 0, ProjectNameID = 0 
				
							if ( ._IsNotError( dbConnect, result, err ) )
							
								DAPINODE translistNode = DAPI.GetNodeById(prgCtx.fDSession.fSession, transmittal.pParentID)
								Dynamic transListData = $LLIAPI.LLNodeSubsystem.GetItem(translistNode.pSubType).GetMetadata(translistNode).Metadata 
								Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittal, lltransmittal.GetMetadata(transmittal).Metadata, transListData)	
								//String PON, ProjectN, IssueReason 		
								//Integer POID = 0, IssuedID = 0, ProjectNameID = 0  
								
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
									PON = headerData.headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
								else
									result.ok = False
									result.errMsg = 'Could not find PO atribute in Transmittal Data'
								end
								if ProjectNameID != 0
									ProjectN = headerData.headerData.FormData.DataAssoc.Values[1].(ProjectNameID).Values[1]
								else
									result.ok = False
									result.errMsg = 'Could not find Project Name atribute in Transmittal Data'
								end
								if IssuedID != 0
									IssueReason = headerData.headerData.FormData.DataAssoc.Values[1].(IssuedID).Values[1]
								end
								
								subject = Str.Replace(template.Subject, '%transmittal%', transmittal.pName)
								subject += ' (' + PON + ', ' + ProjectN + ', ' + IssueReason + ')'													
								
								String docsHTML = \
								'<table style="border-collapse:collapse" border=0 cellspacing=0 cellpadding=0>' + Str.CRLF + \
									'<tr>' + Str.CRLF + \
										'<td style="font-weight:bold;border:solid black 1.0pt;background:#BFBFBF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Document No.</td>' + Str.CRLF + \
										'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#BFBFBF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Rev.</td>' + Str.CRLF + \
										'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#BFBFBF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Code</td>' + Str.CRLF + \
										'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#BFBFBF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Document Description</td>' + Str.CRLF + \
									'</tr>' + Str.CRLF
								
								result = lltransmittal.GetDocuments(transmittal)
								
								if ( ._IsNotError( dbConnect, result, err ) )
									for i = 1 to Length(result.Documents)
										//for j = 1 to Length(extData.reviewDocs)
											status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, result.Documents[i].pOriginalID) 
											if IsNotError(status) //&& status.pName == extData.reviewDocs[j].Name
												
												Revision = ''
												ReturnCode = ''
												TitleEn = ''
												TitleRu = ''
												Title = ''
												separator = ''
												document = status
												docLink = ''
												OrigDocsAss = List.SetAdd(OrigDocsAss, document)
												CatID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID(prgCtx, document.pID);
												if IsDefined(CatID)
													attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( prgCtx, document.pID, document.pVersionNum )
													attrData.DBGet()	 
													values = attrData.ValueGetByAttrName(CatID, [TRANSMITTALEXTENSION_ATTRNAME.TitleEnglish])
													if IsDefined(values) && Length(values) > 0
														TitleEn = values[1]
													end
													values = attrData.ValueGetByAttrName(CatID, [TRANSMITTALEXTENSION_ATTRNAME.TitleRussian])
													if IsDefined(values) && Length(values) > 0
														TitleRu = values[1]
													end
													if (IsDefined(TitleEn) && IsDefined(TitleRu))
														separator = ' / '
													else
														separator = ''
													end
													Title = (IsDefined(TitleEn) ? TitleEn : '') + separator + (IsDefined(TitleRu) ? TitleRu : '')
												
													for cat in Assoc.Keys( attrData.fDefinitions )
														for j = 1 to Length( attrData.fDefinitions.( cat ).Children )
															if attrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.ReturnCode]
																returnCodeAttrId = attrData.fDefinitions.( cat ).Children[j].ID
																dictionaryTableName = attrData.fDefinitions.( cat ).Children[j].DictionaryTableName	
																currentPrimaryKey = attrData.fDefinitions.( cat ).Children[j].CurrentPrimaryKey	
																dictionaryValue = attrData.fData.( cat ).Values[1].( returnCodeAttrId ).Values[1]
																status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(prgCtx, [TRANSMITTALEXTENSION_ATTRDICT.ReturnCodeAtrCode], dictionaryTableName, currentPrimaryKey, dictionaryValue)
																if status.ok
																	ReturnCode = status.value
																end
															end							
														end
													end
												end
												
												if document.pSubType == 136 
													status = CAPI.Exec(prgCtx.fDbConnect.fConnection, 'select * from DTree where OwnerID = :A1 and ParentID = :A2 and Major = :A3 and Minor = :A4', document.pID, -document.pID, result.Documents[i].pMajor, result.Documents[i].pMinor)
													if (!IsError(status) && Length(status) == 1) 
														Revision = status[1].Name
													end
												end
												
												//docLink = Str.Format('<a href="%1/open/%2">%3</a><br/>', Str.Elements(request.HTTP_REFERER, '?')[1], document.pID, document.pName)
												docLink = Str.Format('<a href="%1/open/%2">%3</a><br/>', config.URL, document.pID, document.pName)
												
												docsHTML += \
													'<tr>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + docLink + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + Revision + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + ReturnCode + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + Title + '</td>' + Str.CRLF + \
													'</tr>' + Str.CRLF	
												
												//break
											else 
												if IsError(status)
													result.ok = false
													result.errMsg = 'Could not get Document Node'
												end
											end
										//end							
									end
									docsHTML += '</table>'	
									//String transmittalUrl = Str.Format("<a href='%1?func=transmittal.EditTransmittal&objId=%2&edit=true'>%3</a>", Str.Elements(request.HTTP_REFERER, '?')[1], transmittal.pID, transmittal.pName)
									String transmittalUrl = Str.Format("<a href='%1?func=transmittal.EditTransmittal&objId=%2&edit=true'>%3</a>", config.URL, transmittal.pID, transmittal.pName)
									body = Str.Replace(Str.Replace(template.Message, '%documents%', docsHTML), '%transmittal%', transmittalUrl)
								end
							end
							createRes = $KPOTRANSMITTALEXTENSION.Utils.CreateExtTrans(
										prgCtxAdm
										, transmittal
										, OrigDocsAss)
							if !(createRes.ok)
								result.ok = false
								result.errMsg = 'Could not create draft of external transmittal'
							end
							
							if ( ._IsNotError( dbConnect, result, err ) )
							  	result = KERNEL::MailUtils.SendMail(
							  		  prgCtx,
							  		  sessionSMTP.mailSession,\
									  {settings.DCCMailBox},\
									  sender,\
									  subject,\
									  body,\
									  undefined,\
									  'text/html',\ 
									  undefined,\
									  undefined,\
									  undefined,\
									  undefined )
								
									  
								list emails_list = {settings.DCCMailBox}
								transAuditRec = assoc{ \
									"NodeID" : transmittal.pID, \
									"NodeName" : transmittal.pName, \
									"Discipline": 'DCC check', \
									"To" : ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.', \ 
									"From" : sender, \
									"Performer" : prgCtx.fUSession.fUserName, \
									"Status": "successfully sent" \
								}
								string errMsg
								transAuditRec. Status = "successfully sent"
								if (!result.ok)
									errMsg = result.errmsg
									transAuditRec.Status = errMsg
								end
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
								
							end															
						end
					end
				end
			end	
			
			List AssignedTo
			List _AssignedTo
			if ( request.AssignedTo == 0 ) || ( request.AssignedTo == '0' )
				if IsFeature(request, '_AssignedTo')
					_AssignedTo = Str.StringToValue(request._AssignedTo)
					for i = 1 to Length(_AssignedTo)
						AssignedTo = List.SetAdd(AssignedTo, _AssignedTo[i].ID)
					end
					request.AssignedTo = AssignedTo 
				end
			end	
			//TL End
					//
					//	Set the error prefix.
					//
					err.prefix = .fErrorPrefixInfo2
					
			if ( ._IsNotError( dbConnect, result, err ) ) //TL addinal condition wrapper

					//
					//	Set all fields		
					//
				
					updateInfo.request = request
					updateInfo.editTask = TRUE		//	To record a edit task event.
					
					//TEM - issue with undefined reassign
						if !( IsFeature( updateInfo, 'editPerformer' ) && updateInfo.editPerformer )
							if ( IsFeature( updateInfo.Request, 'AssignedTo' ) )
								Assoc req = Assoc.FromRecord(updateInfo.Request)
								Assoc.Delete( req, 'AssignedTo' )
								updateInfo.Request = Assoc.ToRecord(req)
							end
						
						else // notification to reassigned user
							if ( IsFeature( updateInfo.Request, 'AssignedTo' ) )
								
								Integer	newPerformerID = request.AssignedTo
								Dynamic	newUserInfo = UAPI.GetUserByID( prgCtx.USession().fSession, newPerformerID)
								Integer	transmittalID = node.pExtendedData.TransmittalID
								String	sender, templateName, query
								Dynamic	transListData, transData, transList, transHeaderData, val, res
								List	emails_List = {newUserInfo[1].MailAddress}
								List	docList = {}
								Assoc	docAssoc, doc

								transmittal = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, transmittalID )
								status = lltransmittal.GetMetadata( transmittal )
								transData = status.Metadata
								
								status = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType ).GetTransmittalList(transmittal ) 
								transList = status.TransmittalList
								
								status = $LLIAPI.LLNodeSubsystem.GetItem( transList.pSubType ).GetMetadata( transList )
								transListData = status.Metadata
								sender = transListData.sender_address
								
								status = $KPOTransmittalExtension.TransUpdateUtils.GetTransmittalHeaderData(prgCtx,transmittalID)
								transHeaderData = status.transHeaderData
								
								switch node.pExtendedData.RoleKey
									case 'A'
										templateName = 'TRMApprovalTaskReAssign'
									end
									case 'R'
										templateName = 'TRMReviewTaskReAssigned'
									end
									case 'F'
										templateName = 'TRMConsolidateRETask'
									end
								end
								
								//Audit info
								transAuditRec = assoc{ \
											"NodeID" : transmittal.pID, \
											"NodeName" : transmittal.pName, \
											"Discipline": node.pExtendedData.Discipline.Discipline, \
											"From" : sender, \
											"Performer" : prgCtx.fUSession.fUserName, \
											"To": newUserInfo[1].MailAddress, \
											"Status": "successfully sent" \
										}
								transAuditRec.extendedData = Assoc.CreateAssoc()
								transAuditRec.extendedData.Role = node.pExtendedData.RoleKey
								transAuditRec.extendedData.TaskID = node.pID
								transAuditRec.extendedData.isActual = 1
								transAuditRec.extendedData.Event = 2 //edit
								transAuditRec.extendedData.Recipients = RecArray.Create( { 'DisciplineID', 'UserID' } )
								transAuditRec.extendedData.Docs = RecArray.Create( { 'DocID', 'RevisionID' } )
								
								
								status = $KPOTransmittalExtension.Utils.getTransmittalDocuments( transmittal )
								if ( status.ok )
									
									for val in status.documents
										DAPINODE	valDoc = DAPI.GetNodeByID(prgCtx.DapiSess(), val.pORIGINALID )
										for docAssoc in node.pExtendedData.reviewDocs
											if (valDoc.pName == docAssoc.Name)
												
												doc = Assoc.CreateAssoc()
												doc.Node = valDoc
												doc.Name = valDoc.pName
												docList = {@docList, doc}
												
												query = "select d.* from DTree d " + \
													"where d.ParentID=(select p.DataID from DTree p " + \ 
													"where p.OwnerID = " + Str.ValueToString(val.pOriginalID) + " and p.ParentID = -" + Str.ValueToString(val.pOriginalID) + " " + \ 
													"and p.Major = " + Str.ValueToString(val.pMajor) + " and p.Minor =  " + Str.ValueToString(val.pMinor) + ")"
												res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
												RecArray.AddRecord(transAuditRec.extendedData.Docs, {valDoc.pID, res[1].DataID})
												break
											end
										end
									end
								end
								
								status = $KPOTransmittalExtension.TransUpdateUtils._SendUpdateEmail(prgCtx,transmittal,transData,transListData,transHeaderData,emails_List,docList,node,templateName)
								
								
								RecArray.AddRecord(transAuditRec.extendedData.Recipients, {node.pExtendedData.Discipline.recipientID, newPerformerID})
								
								if !(status.ok)
									transAuditRec.Status = status.errMsg
								end
								
								//update old audit
								
								query = "UPDATE KPO_EDPM_Transmittal_Audit SET isActual=0 WHERE isActual=1 and TaskID=%1"
								query = Str.Format(query, node.pID)
								
								res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
								
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
								
								
							end
	
						end
					
					result = llnode.NodeUpdate( node, updateInfo, prgCtx )
						
			end //TL close addinal condition wrapper

					//	Redirect if no problems
						
					if ( ._IsNotError( dbConnect, result, err ) )
					
						if ( IsFeature( request, "nexturl" ) )
						
							response.location = request.nextURL
							
						else
						
							._RedirectToTaskList( prgCtx, request, response )
							
						end
						
					end
				
				end
			
		
	
	endscript

	override script Action-BrowseTask2_FullEdit
	
			
				function void BrowseTask2_FullEdit( \
					Assoc		parm )
					
					Assoc		names
					Assoc		result
					Assoc		updateInfo, createRes
					
					
					Assoc		response = parm.response
					Assoc		err = response.error
					Object		llnode = .LLNode()
					Object		prgCtx = parm.prgCtx
					Object		dbConnect = prgCtx.fDBConnect
					Record		request = parm.request
					DAPINODE	node = request.node
					Dynamic		dbRes, status, oldUser
					RecArray	user
					List		OrigDocsAss
					Assoc		userAss
					Assoc		newUser
					Assoc		extData, iExtData
					assoc		transAuditRec
					Object		prgCtxAdm	 = $sscommon.Utils.GetAdminPrgCtx()
					DAPINODE	transmittal
					Object		lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem($TypeTransmittal)
					CAPICONNECT	capiConn	= prgCtx.fDBConnect.fConnection
					Assoc		config		= $LLAgent.Utils.ConfigLoad( capiConn, 100 )
					
			//TL add newUser to extendedData
			if parm.request.TLbrowsetask == '1'
				if isFeature(request, "AssignedTo") && isDefined(request.AssignedTo) && request.AssignedTo !=0
					String query = "select * from KUAF k where k.ID = %1"
					query = Str.Format(query, request.AssignedTo)
					dbRes = CAPI.Exec(dbConnect.fConnection, query)
					if Length(dbRes)>0
						user = UAPI.GetUser(prgCtx.USession().fSession, dbRes[1].Name )
						if (user)
							extData = node.pExtendedData
							Assoc newUser 
							dynamic attr
							userAss = Assoc.FromRecord( user[ 1 ] )
							for attr in Assoc.keys(extData.Discipline.llusers[1])
								if isFeature(userAss, attr)
									newUser.(attr) = userAss.(attr)
								end
							end
							
							//clean old users from extData
							for oldUser in extData.Discipline.llusers
								extData.Discipline.llusers = List.SetRemove(extData.Discipline.llusers, oldUser )	
							end
							
							extData.Discipline.llusers = List.SetAdd(extData.Discipline.llusers, newUser )
							node.pExtendedData = extData
						
						
							dbRes = llnode.NodeUpdate(node)
							if dbRes.ok
								updateInfo.editPerformer = TRUE	
							end
						end
					end
				end
	
			end
			/*String taskLink = Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTask">link</a>', Str.Elements(request.HTTP_REFERER, '?')[1], request.objId)
			String taskListLink = Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTaskList">link</a>', Str.Elements(request.HTTP_REFERER, '?')[1], -request.node.pPARENTID)*/
			String taskLink = Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTask">link</a>', config.URL, request.objId)
			String taskListLink = Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTaskList">link</a>', config.URL, -request.node.pPARENTID)
			Boolean isApprovalTask = Str.StringToValue(request.isApprovalTask) 
			Boolean isConsolidateTask = Str.StringToValue(request.isConsolidateTask)
			Integer i, j, k, x, count, completed, roleFCount
			DAPINODE taskListNode
			List tasks
			//Assoc extData, iExtData
			Object admPrgCtx = $CMBASE.Utils.GetAdminPrgCtx()
			List approverMailList
			List consolidatorMailList
			//if request.Status == -1
			if ( ( request.Status == -1 ) && !( request.status == request.node.pStatus ) )
				if !isApprovalTask && !isConsolidateTask
					extData = node.pExtendedData
					for k = 1 to Length(extData.reviewDocs)				
						node.pExtendedData = extData
						taskListNode = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, node.pParentID) 
						tasks = DAPI.ListSubNodes(taskListNode, '', '', '', false, 0)
						
						count = 0
						completed = 0
						roleFCount = 0	
						for i = 1 to Length(tasks)
							iExtData = tasks[i].pExtendedData
							if iExtData.RoleKey == 'F'
								for j = 1 to Length(iExtData.reviewDocs)
									if iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name 
										for x = 1 to Length(iExtData.Discipline.llusers)
											consolidatorMailList = List.SetAdd(consolidatorMailList, iExtData.Discipline.llusers[x].MailAddress) 
										end
										if IsDefined(iExtData.Discipline.SharedMail) && iExtData.Discipline.SharedMail != '' && IsDefined(Str.Locate(iExtData.Discipline.SharedMail, '@'))
											consolidatorMailList = List.SetAdd(consolidatorMailList, iExtData.Discipline.SharedMail)
										end
										roleFCount += 1
										break
									end	
								end
							end
							if iExtData.RoleKey == 'R'
								for j = 1 to Length(iExtData.reviewDocs)
									if iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name 
										count +=1
										if ( tasks[i].pStatus == -1 ) || ( tasks[i].pStatus == -2 ) //tasks[i].pStatus == -1
											completed += 1
										end
										break
									end	
								end
							end
						end
						if roleFCount == 0
							for i = 1 to Length(tasks)
								iExtData = tasks[i].pExtendedData
								if iExtData.RoleKey == 'A'
									for j = 1 to Length(iExtData.reviewDocs)
										if iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name 
											for x = 1 to Length(iExtData.Discipline.llusers)
												consolidatorMailList = List.SetAdd(consolidatorMailList, iExtData.Discipline.llusers[x].MailAddress) 
											end
											if IsDefined(iExtData.Discipline.SharedMail) && iExtData.Discipline.SharedMail != '' && IsDefined(Str.Locate(iExtData.Discipline.SharedMail, '@'))
												consolidatorMailList = List.SetAdd(consolidatorMailList, iExtData.Discipline.SharedMail)
											end
											break
										end	
									end
								end
							end
						end
						extData.reviewDocs[k].isReviewed = true 
					end
					node.pExtendedData = extData
					
					if ( ._IsNotError( dbConnect, result, err ) ) && completed + 1 >= count && Length(consolidatorMailList) > 0
						//Send notification to Approver
						Assoc sessionSMTP	
						CAPICONNECT capiConn = prgCtx.fDBConnect.fConnection
						Assoc config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )	
						String sender	
						Dynamic status
						Assoc template
						String subject	
						String docsHTML, docHTML
						String body	
						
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
							sender = config.DftMsgFromAddress
							
							status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMDocumentsReviewed'")
							if IsNotError(status) && Length (status) > 0
								template = Assoc.FromRecord(status[1])
							else
								result.ok = false
								result.errMsg = 'Could not get Notification template'
							end	
							
							if ( ._IsNotError( dbConnect, result, err ) )
								status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, extData.TransmittalID)
								if IsNotError(status)
									transmittal = status
								else
									result.ok = false
									result.errMsg = 'Could not get Transmittal Node'
								end
							end
							
							
							DAPINODE translistNode = DAPI.GetNodeById(prgCtx.fDSession.fSession, transmittal.pParentID)
							Dynamic transListData = $LLIAPI.LLNodeSubsystem.GetItem(translistNode.pSubType).GetMetadata(translistNode).Metadata 
							Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittal, lltransmittal.GetMetadata(transmittal).Metadata, transListData)	
							String PON, ProjectN, IssueReason 		
							Integer POID = 0, IssuedID = 0, ProjectNameID = 0  
							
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
								PON = headerData.headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
							else
								result.ok = False
								result.errMsg = 'Could not find PO atribute in Transmittal Data'
							end
							if ProjectNameID != 0
								ProjectN = headerData.headerData.FormData.DataAssoc.Values[1].(ProjectNameID).Values[1]
							else
								result.ok = False
								result.errMsg = 'Could not find Project Name atribute in Transmittal Data'
							end
							if IssuedID != 0
								IssueReason = headerData.headerData.FormData.DataAssoc.Values[1].(IssuedID).Values[1]
							end							
							
							
							if ( ._IsNotError( dbConnect, result, err ) )
								subject = Str.Replace(template.Subject, '%transmittal%', transmittal.pName)	
								subject += ' (' + PON + ', ' + ProjectN + ', ' + IssueReason + ')'												
								body = Str.Replace(template.Message, '%transmittal%', transmittal.pName)
								body = Str.Replace(body, '%tasklist%', taskListLink)
								body = Str.Replace(body, '%task%', taskLink)
							  	result = KERNEL::MailUtils.SendMail(
							  		  prgCtx,
							  		  sessionSMTP.mailSession,\
									  consolidatorMailList,\
									  sender,\
									  subject,\
									  body,\
									  undefined,\
									  'text/html',\ 
									  undefined,\
									  undefined,\
									  undefined,\
									  undefined )
								
								list emails_list = consolidatorMailList
								transAuditRec = assoc{ \
									"NodeID" : transmittal.pID, \
									"NodeName" : transmittal.pName, \
									"Discipline": iExtData.Discipline.Discipline, \
									"To" : ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.', \ 
									"From" : sender, \
									"Performer" : prgCtx.fUSession.fUserName, \
									"Status": "successfully sent" \
								}
								
								string errMsg
								transAuditRec.Status = "successfully sent"
								if (!result.ok)
									errMsg = result.errmsg
									transAuditRec.Status = errMsg
								end 
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec)
							
							end															
						end
					end
				end
				if isConsolidateTask
					extData = node.pExtendedData
					for k = 1 to Length(extData.reviewDocs)
						taskListNode = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, node.pParentID) 
						tasks = DAPI.ListSubNodes(taskListNode, '', '', '', false, 0)
						for i = 1 to Length(tasks)
							iExtData = tasks[i].pExtendedData
							if iExtData.RoleKey == 'R'
								for j = 1 to Length(iExtData.reviewDocs)
									if iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name 
										iExtData.reviewDocs[j].isReviewed = true 
										break
									end	
								end
								tasks[i].pExtendedData = iExtData 
								count = 0
								for j = 1 to Length(iExtData.reviewDocs)
									if IsFeature(iExtData.reviewDocs[j], 'isReviewed')
										count += 1
									end
								end
								if count == Length(iExtData.reviewDocs)
									tasks[i].pStatus = -1
								end
								result = llnode.NodeUpdate(tasks[i])
							end
							if iExtData.RoleKey == 'A'
								for j = 1 to Length(iExtData.reviewDocs)
									if iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name 
										for x = 1 to Length(iExtData.Discipline.llusers)
											approverMailList = List.SetAdd(approverMailList, iExtData.Discipline.llusers[x].MailAddress) 
										end
										if IsDefined(iExtData.Discipline.SharedMail) && iExtData.Discipline.SharedMail != '' && IsDefined(Str.Locate(iExtData.Discipline.SharedMail, '@'))
											approverMailList = List.SetAdd(approverMailList, iExtData.Discipline.SharedMail)
										end
										break
									end	
								end
							end
						end
						extData.reviewDocs[k].isConsolidated = true 
					end
					node.pExtendedData = extData
					
					/*if ( ._IsNotError( dbConnect, result, err ) )  && Length(approverMailList) > 0
						//Send notification to Approver
						Assoc sessionSMTP	
						CAPICONNECT capiConn = prgCtx.fDBConnect.fConnection
						Assoc config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )	
						String sender	
						Dynamic status
						Assoc template
						String subject	
						DAPINODE transmittal
						String docsHTML, docHTML
						String body
						Object lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem($TypeTransmittal)	
						
						sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, config.SMTPSERVER, config.SMTPPORT)							
						if( sessionSMTP.ok )					
							sender = config.DftMsgFromAddress
							
							
							status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMDocumentsConsolidated'")
							if IsNotError(status) && Length (status) > 0
								template = Assoc.FromRecord(status[1])
							else
								result.ok = false
								result.errMsg = 'Could not get Notification template'
							end	
							
							if ( ._IsNotError( dbConnect, result, err ) )
								status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, extData.TransmittalID)
								if IsNotError(status)
									transmittal = status
								else
									result.ok = false
									result.errMsg = 'Could not get Transmittal Node'
								end
							end
							
							
							DAPINODE translistNode = DAPI.GetNodeById(prgCtx.fDSession.fSession, transmittal.pParentID)
							Dynamic transListData = $LLIAPI.LLNodeSubsystem.GetItem(translistNode.pSubType).GetMetadata(translistNode).Metadata 
							Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittal, lltransmittal.GetMetadata(transmittal).Metadata, transListData)	
							String PON, ProjectN, IssueReason 		
							Integer POID = 0, IssuedID = 0, ProjectNameID = 0  
							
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
								PON = headerData.headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
							else
								result.ok = False
								result.errMsg = 'Could not find PO atribute in Transmittal Data'
							end
							if ProjectNameID != 0
								ProjectN = headerData.headerData.FormData.DataAssoc.Values[1].(ProjectNameID).Values[1]
							else
								result.ok = False
								result.errMsg = 'Could not find Project Name atribute in Transmittal Data'
							end
							if IssuedID != 0
								IssueReason = headerData.headerData.FormData.DataAssoc.Values[1].(IssuedID).Values[1]
							end	
							
							
							if ( ._IsNotError( dbConnect, result, err ) )
								subject = Str.Replace(template.Subject, '%transmittal%', transmittal.pName)
								subject += ' (' + PON + ', ' + ProjectN + ', ' + IssueReason + ')'													
								body = Str.Replace(template.Message, '%transmittal%', transmittal.pName)
							  	body = Str.Replace(body, '%tasklist%', taskListLink)
								body = Str.Replace(body, '%task%', taskLink)
							  	result = KERNEL::MailUtils.SendMail(
							  		  prgCtx,
							  		  sessionSMTP.mailSession,\
									  approverMailList,\
									  sender,\
									  subject,\
									  body,\
									  undefined,\
									  'text/html',\ 
									  undefined,\
									  undefined,\
									  undefined,\
									  undefined )
								
								list emails_list = approverMailList
								 transAuditRec = assoc{ \
									"NodeID" : transmittal.pID, \
									"NodeName" : transmittal.pName, \
									"Discipline": iExtData.Discipline.Discipline, \
									"To" : ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.', \ 
									"From" : sender, \
									"Performer" : prgCtx.fUSession.fUserName, \
									"Status": "successfully sent" \
								}
								string errMsg
								transAuditRec.Status = "successfully sent"
								if (!result.ok)
									errMsg = result.errmsg
									transAuditRec.Status = errMsg
								end
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )		
									  
							end														
						end
					end*/
				end
				if isApprovalTask	
					List docNamesA = {}	
					List TasksA = {}
					result.ok = true
					extData = node.pExtendedData
					for k = 1 to Length(extData.reviewDocs)
						docNamesA = List.SetAdd(docNamesA, extData.reviewDocs[k].Name)
						taskListNode = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, node.pParentID) 
						tasks = DAPI.ListSubNodes(taskListNode, '', '', '', false, 0)
						for i = 1 to Length(tasks)
							iExtData = tasks[i].pExtendedData
							if iExtData.RoleKey == 'F' 
								for j = 1 to Length(iExtData.reviewDocs)
									if !IsFeature(iExtData.reviewDocs[j], 'isConsolidated') && iExtData.reviewDocs[j].Name == extData.reviewDocs[k].Name
										result.errMsg = [TRANSMITTALEXTENSION_MESSAGE.NotAllConsolidated]
										result.ok = false 
										break
									end
									if !result.ok
										break
									end
								end
							end
						end
						if !result.ok
							break
						end
						result = $KPOTRANSMITTALEXTENSION.Utils.setApproveMark(node.pID, ExtData.reviewDocs[k].Name, prgCtx.fUserID)
						extData.reviewDocs[k].isApproved = true 
						extData.reviewDocs[k].approvedBy = prgCtx.fUserID
					end
					node.pExtendedData = extData
					
					//Check if need DCC notification (do not notify each approval in case of Books, 
					//but only once after all tasks finished)
					Boolean needToNotify = false
					Integer x, c = 0
					String sqlStr
					Dynamic sqlRes
					
					for i = 1 to Length(tasks)
						iExtData = tasks[i].pExtendedData
						if iExtData.RoleKey == 'A'
							TasksA =  List.SetAdd(TasksA, tasks[i])
						end
					end

					for x = 1 to Length(TasksA)
						if ( TasksA[x].pStatus == -1 ) || ( TasksA[x].pStatus == -2 ) //TasksA[x].pStatus == -1
							c += 1
						end
					end
					//don't understand what is this
					sqlStr = "select distinct N.Nickname, DT.Name, D.Name from DTreeCore D " + \
							"inner join DTreeCore DT on DT.OriginDataID = D.DataID " + \
							"inner join DTreeAncestors DA on DT.DataID = DA.DataID " + \
							"inner join DTreeAncestors DTA on DTA.DataID = DT.DataID " + \
							"inner join Nickname N on N.ID = DTA.AncestorID " + \
							"where D.Name in (%1) and DT.Deleted = 0 and DT.OriginDataID <> 0 and N.Nickname = 'WORKPACKS_FOLDER'"
					sqlStr = Str.Format(sqlStr, "'" + Str.Join(docNamesA, "', '") + "'")
					sqlRes = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
							
					if !IsError(sqlRes) && Length(sqlRes) > 0
						needToNotify = false
					end
					
					
					if (c == Length(TasksA) - 1) 
						needToNotify = true
					end
					
					if ( ._IsNotError( dbConnect, result, err ) ) && needToNotify
						//Send notification to DCC
						Assoc sessionSMTP
						CAPICONNECT capiConn = prgCtx.fDBConnect.fConnection
						Assoc config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )
						String sender	
						Dynamic status
						Assoc template
						String subject	
						//String docsHTML, docHTML
						String body
						Assoc settings
						
						status = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
						if ( isNotError( status ) && isDefined( status ) ) 
							settings = status
						else
							result.ok = false
							result.errMsg = 'Could not get settings from Administration Panel'
						end
						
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
							sender = config.DftMsgFromAddress
							
							status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMDocumentsApproved'")
							if IsNotError(status) && Length (status) > 0
								template = Assoc.FromRecord(status[1])
							else
								result.ok = false
								result.errMsg = 'Could not get Notification template'
							end	
							
							if ( ._IsNotError( dbConnect, result, err ) )
								status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, extData.TransmittalID)
								if IsNotError(status)
									transmittal = status
								else
									result.ok = false
									result.errMsg = 'Could not get Transmittal Node'
								end
							end
							
							String Revision
							String ReturnCode
							String TitleEn
							String TitleRu
							String Title
							String separator
							DAPINODE document
							Integer CatID
							Object attrData
							List values
							Dynamic cat
							String currentPrimaryKey
							Integer dictionaryValue
							String dictionaryTableName
							Integer returnCodeAttrId
							String docLink
							String PON, ProjectN, IssueReason 		
							Integer POID = 0, IssuedID = 0, ProjectNameID = 0 
							
							if ( ._IsNotError( dbConnect, result, err ) )
								
								DAPINODE translistNode = DAPI.GetNodeById(prgCtx.fDSession.fSession, transmittal.pParentID)
								Dynamic transListData = $LLIAPI.LLNodeSubsystem.GetItem(translistNode.pSubType).GetMetadata(translistNode).Metadata 
								Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittal, lltransmittal.GetMetadata(transmittal).Metadata, transListData)	
								//String PON, ProjectN, IssueReason 		
								//Integer POID = 0, IssuedID = 0, ProjectNameID = 0  
								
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
									PON = headerData.headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
								else
									result.ok = False
									result.errMsg = 'Could not find PO atribute in Transmittal Data'
								end
								if ProjectNameID != 0
									ProjectN = headerData.headerData.FormData.DataAssoc.Values[1].(ProjectNameID).Values[1]
								else
									result.ok = False
									result.errMsg = 'Could not find Project Name atribute in Transmittal Data'
								end
								if IssuedID != 0
									IssueReason = headerData.headerData.FormData.DataAssoc.Values[1].(IssuedID).Values[1]
								end
																	
								subject = Str.Replace(template.Subject, '%transmittal%', transmittal.pName)
								subject += ' (' + PON + ', ' + ProjectN + ', ' + IssueReason + ')'															
								
								String docsHTML = \
								'<table style="border-collapse:collapse" border=0 cellspacing=0 cellpadding=0>' + Str.CRLF + \
									'<tr>' + Str.CRLF + \
										'<td style="font-weight:bold;border:solid black 1.0pt;background:#BFBFBF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Document No.</td>' + Str.CRLF + \
										'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#BFBFBF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Rev.</td>' + Str.CRLF + \
										'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#BFBFBF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Code</td>' + Str.CRLF + \
										'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#BFBFBF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Document Description</td>' + Str.CRLF + \
									'</tr>' + Str.CRLF
								
								result = lltransmittal.GetDocuments(transmittal)
								if ( ._IsNotError( dbConnect, result, err ) )
									for i = 1 to Length(result.Documents)
										//for j = 1 to Length(extData.reviewDocs)
											status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, result.Documents[i].pOriginalID)
											if IsNotError(status) //&& status.pName == extData.reviewDocs[j].Name
												
												Revision = ''
												ReturnCode = ''
												TitleEn = ''
												TitleRu = ''
												Title = ''
												separator = ''
												document = status
												docLink = ''
												OrigDocsAss = List.SetAdd(OrigDocsAss, document)
												CatID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID(prgCtx, document.pID);
												if IsDefined(CatID)
													attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( prgCtx, document.pID, document.pVersionNum )
													attrData.DBGet()	 
													values = attrData.ValueGetByAttrName(CatID, [TRANSMITTALEXTENSION_ATTRNAME.TitleEnglish])
													if IsDefined(values) && Length(values) > 0
														TitleEn = values[1]
													end
													values = attrData.ValueGetByAttrName(CatID, [TRANSMITTALEXTENSION_ATTRNAME.TitleRussian])
													if IsDefined(values) && Length(values) > 0
														TitleRu = values[1]
													end
													if (IsDefined(TitleEn) && IsDefined(TitleRu))
														separator = ' / '
													else
														separator = ''
													end
													Title = (IsDefined(TitleEn) ? TitleEn : '') + separator + (IsDefined(TitleRu) ? TitleRu : '')
												
													for cat in Assoc.Keys( attrData.fDefinitions )
														for j = 1 to Length( attrData.fDefinitions.( cat ).Children )
															if attrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.ReturnCode]
																returnCodeAttrId = attrData.fDefinitions.( cat ).Children[j].ID
																dictionaryTableName = attrData.fDefinitions.( cat ).Children[j].DictionaryTableName	
																currentPrimaryKey = attrData.fDefinitions.( cat ).Children[j].CurrentPrimaryKey	
																dictionaryValue = attrData.fData.( cat ).Values[1].( returnCodeAttrId ).Values[1]
																status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(prgCtx, [TRANSMITTALEXTENSION_ATTRDICT.ReturnCodeAtrCode], dictionaryTableName, currentPrimaryKey, dictionaryValue)
																if status.ok
																	ReturnCode = status.value
																end
															end							
														end
													end
												end
												
												if document.pSubType == 136 
													status = CAPI.Exec(prgCtx.fDbConnect.fConnection, 'select * from DTree where OwnerID = :A1 and ParentID = :A2 and Major = :A3 and Minor = :A4', document.pID, -document.pID, result.Documents[i].pMajor, result.Documents[i].pMinor)
													if (!IsError(status) && Length(status) == 1) 
														Revision = status[1].Name
													end
												end
												
												//docLink = Str.Format('<a href="%1/open/%2">%3</a><br/>', Str.Elements(request.HTTP_REFERER, '?')[1], document.pID, document.pName)
												docLink = Str.Format('<a href="%1/open/%2">%3</a><br/>', config.URL, document.pID, document.pName)
												
												docsHTML += \
													'<tr>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + docLink + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + Revision + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + ReturnCode + '</td>' + Str.CRLF + \
														'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + Title + '</td>' + Str.CRLF + \
													'</tr>' + Str.CRLF	
												 
												//break
											else 
												if IsError(status)
													result.ok = false
													result.errMsg = 'Could not get Document Node'
												end
											end
										//end							
									end								
									docsHTML += '</table>' 
									//String transmittalUrl = Str.Format('<a href="%1?func=transmittal.EditTransmittal&objId=%2&edit=true">%3</a>', Str.Elements(request.HTTP_REFERER, '?')[1], transmittal.pID, transmittal.pName)
									String transmittalUrl = Str.Format('<a href="%1?func=transmittal.EditTransmittal&objId=%2&edit=true">%3</a>', config.URL, transmittal.pID, transmittal.pName)
									body = Str.Replace(Str.Replace(template.Message, '%documents%', docsHTML), '%transmittal%', transmittalUrl)
								end
							end
							
							createRes = $KPOTRANSMITTALEXTENSION.Utils.CreateExtTrans(
										prgCtxAdm
										, transmittal
										, OrigDocsAss)
							if !(createRes.ok)
								result.ok = false
								result.errMsg = 'Could not create draft of external transmittal'
							end			
										
							if ( ._IsNotError( dbConnect, result, err ) )
								result = KERNEL::MailUtils.SendMail(
									prgCtx,
									sessionSMTP.mailSession,\
									{settings.DCCMailBox},\
									sender,\
									subject,\
									body,\
									undefined,\
									'text/html',\ 
									undefined,\
									undefined,\
									undefined,\
									undefined )
								
								list emails_list = {settings.DCCMailBox}
								transAuditRec = assoc{ \
									"NodeID" : transmittal.pID, \
									"NodeName" : transmittal.pName, \
									"Discipline": 'DCC check', \
									"To" : ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.', \ 
									"From" : sender, \
									"Performer" : prgCtx.fUSession.fUserName, \
									"Status": "successfully sent" \
								}
								string errMsg
								transAuditRec.Status = "successfully sent"
								if (!result.ok)
									errMsg = result.errmsg
									transAuditRec.Status = errMsg
								end
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
							end
						end
					end
				end
			end
			
			List AssignedTo
			List _AssignedTo
			if request.AssignedTo == 0
				if IsFeature(request, '_AssignedTo')
					_AssignedTo = Str.StringToValue(request._AssignedTo)
					for i = 1 to Length(_AssignedTo)
						AssignedTo = List.SetAdd(AssignedTo, _AssignedTo[i].ID)
					end
					request.AssignedTo = AssignedTo 
				end
			end		
			//TL End	
					//
					//	Set the error prefix.
					//
					err.prefix = .fErrorPrefixInfo2
					
			if ( ._IsNotError( dbConnect, result, err ) ) //TL addinal condition wrapper	
			

					//
					//  get the names from the request using the Multilingual Metadata widget
					//  and rename the task.  NodeRename determines if its necessary or not.
					//
					result = ._SubclassBrowseTask2Multilingual( prgCtx, request, response )
					
			end //TL close addinal condition wrapper
			
					if ( ._IsNotError( dbConnect, result, err ) )
					
						names = result.names
						result = llnode.NodeRename( node, names )
					end
					
					//
					//	Set all fields		
					//
					if ._IsNotError( dbConnect, result, err )
				
						//	Update the specified object.
				
						updateInfo.Request = request
						updateInfo.EditTask = TRUE		//	To record a edit task event.
						
						//TEM - issue with undefined reassign
						if !( IsFeature( updateInfo, 'editPerformer' ) && updateInfo.editPerformer )
							if ( IsFeature( updateInfo.Request, 'AssignedTo' ) )
								Assoc req = Assoc.FromRecord(updateInfo.Request)
								Assoc.Delete( req, 'AssignedTo' )
								updateInfo.Request = Assoc.ToRecord(req)
							end
							
						else // notification to reassigned user
							if ( IsFeature( updateInfo.Request, 'AssignedTo' ) )
								
								Integer	newPerformerID = request.AssignedTo
								Dynamic	newUserInfo = UAPI.GetUserByID( prgCtx.USession().fSession, newPerformerID)
								Integer	transmittalID = node.pExtendedData.TransmittalID
								String	sender, templateName, query
								Dynamic	transListData, transData, transList, transHeaderData, val, res
								List	emails_List = {newUserInfo[1].MailAddress}
								List	docList = {}
								Assoc	docAssoc, doc

								transmittal = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, transmittalID )
								status = lltransmittal.GetMetadata( transmittal )
								transData = status.Metadata
								
								status = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType ).GetTransmittalList(transmittal ) 
								transList = status.TransmittalList
								
								status = $LLIAPI.LLNodeSubsystem.GetItem( transList.pSubType ).GetMetadata( transList )
								transListData = status.Metadata
								sender = transListData.sender_address
								
								status = $KPOTransmittalExtension.TransUpdateUtils.GetTransmittalHeaderData(prgCtx,transmittalID)
								transHeaderData = status.transHeaderData
								
								switch node.pExtendedData.RoleKey
									case 'A'
										templateName = 'TRMApprovalTaskReAssign'
									end
									case 'R'
										templateName = 'TRMReviewTaskReAssigned'
									end
									case 'F'
										templateName = 'TRMConsolidateRETask'
									end
								end
								
								//Audit info
								transAuditRec = assoc{ \
											"NodeID" : transmittal.pID, \
											"NodeName" : transmittal.pName, \
											"Discipline": node.pExtendedData.Discipline.Discipline, \
											"From" : sender, \
											"Performer" : prgCtx.fUSession.fUserName, \
											"To": newUserInfo[1].MailAddress, \
											"Status": "successfully sent" \
										}
								transAuditRec.extendedData = Assoc.CreateAssoc()
								transAuditRec.extendedData.Role = node.pExtendedData.RoleKey
								transAuditRec.extendedData.TaskID = node.pID
								transAuditRec.extendedData.isActual = 1
								transAuditRec.extendedData.Event = 2 //edit
								transAuditRec.extendedData.Recipients = RecArray.Create( { 'DisciplineID', 'UserID' } )
								transAuditRec.extendedData.Docs = RecArray.Create( { 'DocID', 'RevisionID' } )
								
								
								status = $KPOTransmittalExtension.Utils.getTransmittalDocuments( transmittal )
								if ( status.ok )
									
									for val in status.documents
										DAPINODE	valDoc = DAPI.GetNodeByID(prgCtx.DapiSess(), val.pORIGINALID )
										for docAssoc in node.pExtendedData.reviewDocs
											if (valDoc.pName == docAssoc.Name)
												
												doc = Assoc.CreateAssoc()
												doc.Node = valDoc
												doc.Name = valDoc.pName
												docList = {@docList, doc}
												
												query = "select d.* from DTree d " + \
													"where d.ParentID=(select p.DataID from DTree p " + \ 
													"where p.OwnerID = " + Str.ValueToString(val.pOriginalID) + " and p.ParentID = -" + Str.ValueToString(val.pOriginalID) + " " + \ 
													"and p.Major = " + Str.ValueToString(val.pMajor) + " and p.Minor =  " + Str.ValueToString(val.pMinor) + ")"
												res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
												RecArray.AddRecord(transAuditRec.extendedData.Docs, {valDoc.pID, res[1].DataID})
												break
											end
										end
									end
								end
								
								status = $KPOTransmittalExtension.TransUpdateUtils._SendUpdateEmail(prgCtx,transmittal,transData,transListData,transHeaderData,emails_List,docList,node,templateName)
								
								
								RecArray.AddRecord(transAuditRec.extendedData.Recipients, {node.pExtendedData.Discipline.recipientID, newPerformerID})
								
								
								if !(status.ok)
									transAuditRec.Status = status.errMsg
								end
								
								//update old audit
								
								query = "UPDATE KPO_EDPM_Transmittal_Audit SET isActual=0 WHERE isActual=1 and TaskID=%1"
								query = Str.Format(query, node.pID)
								
								res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
								
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
								
								
							end
								
						end
						
						result = llnode.NodeUpdate( node, updateInfo, prgCtx )
							
						//	Redirect if no problems
							
						if ._IsNotError( dbConnect, result, err )
							if IsFeature( request, "nexturl" )
								response.location = request.nextURL
							else
								._RedirectToTaskList( prgCtx, request, response )
							end
						end
					end
				end
			
		
	
	endscript

	override	List	fPrototypeBrowseTask2_PartialEdit = { { 'ObjID', 2, [WEBNODE_RHPARAMS.ObjectID], FALSE }, 
															{ 'NextURL', -1, [WEBNODE_RHPARAMS.URLToReturnTo], TRUE }, 
															{ 'Status', 2, [TASK_RHPARAMS.Status], FALSE }, 
															{ 'name', -1, [WEBNODE_RHPARAMS.Name], TRUE, Undefined, FALSE, 248, Undefined, Undefined, TRUE }, 
															{ 'Comments', -1, [TASK_RHPARAMS.Comments], FALSE }, 
															{ 'Milestone', 2, 'Milestone ID', TRUE }, 
															{ 'AssignedTo', 2, [TASK_RHPARAMS.AssignedTo], TRUE },
																'__LL_CheckPost__' }
	
	/*override	List	fPrototypeBrowseTask2_FullEdit = { { 'ObjID',
														   2,
														     [WEBNODE_RHPARAMS.ObjectID],
														   FALSE },
														   { 'NextURL',
														   -1,
														     [WEBNODE_RHPARAMS.URLToReturnTo],
														   TRUE },
														   { 'name',
														   -1,
														     [WEBNODE_RHPARAMS.Name],
														   TRUE,
														   Undefined,
														   FALSE,
														   248,
														   Undefined,
														   Undefined,
														   TRUE },
														   { 'AssignedTo',
														   2,
														     [TASK_RHPARAMS.AssignedTo],
														   FALSE },
														   { 'DateStarted',
														   -7,
														     [TASK_RHPARAMS.StartedDate],
														   FALSE },
														   { 'DateDue',
														   -7,
														     [TASK_RHPARAMS.DueDate],
														   FALSE },
														   { 'Priority',
														   2,
														     [TASK_RHPARAMS.Priority],
														   FALSE },
														   { 'Status',
														   2,
														     [TASK_RHPARAMS.Status],
														   FALSE },
														   { 'Instructions',
														   -1,
														     [TASK_RHPARAMS.Instructions],
														   FALSE },
														   { 'Comments',
														   -1,
														     [TASK_RHPARAMS.Comments],
														   FALSE },
														   { 'Milestone',
														   2,
														   'Milestone ID',
														   TRUE },
														   '__LL_CheckPost__' }
	override	List	fPrototypeBrowseTask = { { 'ObjID', 2, [WEBNODE_RHPARAMS.ObjectID], FALSE }, { 'SortAttachments', -1, [TASK_RHPARAMS.SortAttachments], TRUE, 'name' }, { 'SortTasks', -1, [TASK_RHPARAMS.SortTasks], TRUE, 'name' }, { 'SortTransDocs', -1, [TRANSMITTAL_RHPARAMS.SortTransDocs], TRUE, 'name' } }
	*/

end

