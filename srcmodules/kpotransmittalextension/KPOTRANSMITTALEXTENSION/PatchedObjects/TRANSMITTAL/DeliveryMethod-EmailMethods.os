package KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL

public object #'DeliveryMethod-EmailMethods'# inherits TRANSMITTAL::DeliveryMethod::EmailMethods

	override function String _GetLinks( Object prgCtx, DAPINODE transmittal, String URL )
	
		Dynamic		status
		List		genList
		DAPINODE 	generation = undefined
		DAPINODE	original = undefined
		DAPIVERSION	version = undefined
	
		Object		llnode = undefined
	
		String 		links = ""
		String		versionDisplay = ""
		String		nextline = ""
		String		errorline = ""
	
		Boolean		goodline = TRUE
		Object		lltrans
		DAPINODE	transList
		Record		transListData
		Assoc		checkVal
		DAPINODE	renditionNode
		Boolean		ok = TRUE
		Assoc		rtnval
		Dynamic 	GetAllRenditions, rendition
		DAPINODE	Node = undefined
		Dynamic		URLext
		Dynamic     releaseResult				
	
		status = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType ).GetDocuments( transmittal )
	
		if ( status.OK )
	
			genList = status.documents
	
			for generation in genlist
					
				//TL it seems should be cleared each iteration
				nextline = "" 
				//TL End  
	
				original = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, generation.pOriginalID )
	
				if IsNotError( original )
	
					llnode = $LLIAPI.LLNodeSubsystem.GetItem( original.pSubType )
	
					if ( IsDefined( original.pMajor ) && isDefined( original.pMinor ) )
	
						versionDisplay = Str.Format( "%1.%2", generation.pMajor, generation.pMinor )
						//TL versionDisplay for compound document
						if original.pSubType == 136 
							status = CAPI.Exec(prgCtx.fDbConnect.fConnection, 'select * from DTree where OwnerID = :A1 and ParentID = :A2 and Major = :A3 and Minor = :A4', original.pID, -original.pID, generation.pMajor, generation.pMinor)
							if (!IsError(status) && Length(status) == 1) 
								versionDisplay = status[1].Name
							end
						end
	
					else
	
						version = DAPI.GetVersion( original, generation.pVersionNum )
	
						if isError( version )
	
							goodline = FALSE
							errorline = Str.Format( 
											[TRANSMITTAL_ERRMSG.CouldNotLinkVersion1OfDocument2], 
											generation.pOriginalID, 
											generation.pVersionNum )
	
	
						else
	
							versionDisplay = ( 
								llnode.IsMajorMinorNode( prgCtx.DSession().fSession, 
								original ) ) ? Str.Format( "%1.%2", 
												version.pVerMajor, 
												version.pVerMinor ) : Str.ValueToString( generation.pVersionNum )
	
	
							if isDefined( generation.pExAtt1 )
	
								versionDisplay = versionDisplay + "[" + generation.pExAtt1 + "]"
	
							end
	
						end
	
					end
	
	
					if goodline
	
						// commented for Ticket TRANS-979
						// Getting Translist
						lltrans = $LLIAPI.LLNodeSubsystem.GetItem(  $TypeTransmittal )
						status = lltrans.GetTransmittalList( transmittal )
						// Get the metadata
	
						if ( status.OK )
	
							transList = status.TransmittalList
							status = $LLIAPI.LLNodeSubsystem.GetItem( transList.pSubType ).GetMetadata( transList )
	
							if ( status.OK )
	
								transListData = status.Metadata
	
							else
	
								ok = FALSE
								rtnval = status
	
							end
	
						else
	
							ok = FALSE
							rtnval = status
	
						end
	
						// compound doc case 
	
						if ( original.pSubType == $TypeCompoundDoc )
	
							// compound doc release rendition  send case 
	
							if ( IsDefined( transListData.mergedoc ) &&
									transListData.mergedoc &&
									IsDefined( generation.pExAtt1 ) &&
									Length( generation.pExAtt1 ) > 0 )
	
								checkVal = $Transmittal.Utils.GetCompDocTransmittalRendition(
											prgCtx,
											generation.pID,
											generation.pExAtt1 )
	
								if ( checkVal.ok )
	
									renditionNode = 
										DAPI.GetNodeByID( prgCtx.DSession().fSession, checkVal.selectedRenditionDataID )
	
									if ( IsNotError( renditionNode ) )
	
										version = DAPI.GetVersion( renditionNode, renditionNode.pVersionNum )
	
										if ( IsNotError( version ) )
	
											URLext = .URLString(
														prgCtx,
														renditionNode,
														Str.ValueToString( renditionNode.pVERSIONNUM ),
														version.pMIMETYPE )
											nextline = nextline + 
												Str.CRLF + 
												"<br>" + 
												Str.Format(
													" %1 (%2): %3?%4 ",
													renditionNode.pName,
													renditionNode.pVERSIONNUM,
													URL,
													URLext )
	
										end
	
									end
	
								end
	
							else	// compound doc release send case
	
	                                                        releaseResult = $LLIAPI.ReleasePkg.ReleaseGet(
													Original,
													Str.StringToInteger( Str.ValueToString( generation.pMajor ) ),
													Str.StringToInteger( Str.ValueToString( generation.pMinor ) ),
													TRUE )
								nextline = 
									nextline +
									Str.CRLF +
									"<br>" +
									Str.Format( "%1 (%2): %3/open/%4", original.pName, versionDisplay, URL, releaseResult.ReleasedNode.pID )
	
	
							end
	
							links = links + nextline + Str.CRLF + "<br>"
	
							continue
	
						end
	
	
	
						//Send All Renditions
	
						if( transListData.sendallrenditions == 1 && IsUnDefined( generation.pExAtt1 ) )
	
							if( version )
	
								GetAllRenditions = DAPI.ListRenditions( version )
	
							end
	
							if ( IsNotError( GetAllRenditions ) )
	
								for rendition in GetAllRenditions
	
									Node = DAPI.GetNodeByID( prgCtx.dSession().fSession, rendition.pNODEID )
									URLext = .URLString( prgCtx, Node, versionDisplay, rendition.pMIMETYPE, rendition.pTYPE )
									nextline = nextline + Str.CRLF + "<br>" + Str.Format(
																				"%1 (%2): %3?%4 ",
																				rendition.pFileName,
																				versionDisplay,
																				URL,
																				URLext )
	
								end
	
							end
	
						end
	
						// Send Rendition and Parent
	
						if ( transListData.send_parent == 1 and transListData.rendition == 1 and IsDefined( generation.pExAtt1 ) )
	
							if( Str.Upper( generation.pExAtt1 ) == Str.Upper( transListData.renditiontype ) )
	
								URLext = .URLString( prgCtx, original, Str.ValueToString( original.pVERSIONNUM ), version.pMIMETYPE )
								nextline = nextline + Str.CRLF + "<br>" + Str.Format(
																			" %1 (%2): %3?%4 ",
																			original.pName,
																			original.pVERSIONNUM,
																			URL,
																			URLext )
	
							end
	
						end
	
						// check if pdf_conversion is enabled
	
						if ( transListData.pdf_conversion && original.pSubType != $TypeCompoundDoc )
	
							URLext = .URLString( prgCtx, original, Str.ValueToString( original.pVERSIONNUM ), version.pMIMETYPE, 'TSMT' )
							nextline = nextline + Str.CRLF + "<br>" + Str.Format(
																		"%1 (%2): %3?%4 ",
																		original.pName,
																		versionDisplay,
																		URL,
																		URLext )
	
						else
	
							nextline = nextline + Str.CRLF + "<br>" + Str.Format( "%1 (%2): %3/open/%4",\
																		original.pName,\
																		versionDisplay,\
																		URL,\
																		generation.pID )
	
						end
	
					end
	
	
				else
	
					goodline = FALSE
					errorline = Str.Format( [TRANSMITTAL_ERRMSG.CouldNotLinkOriginalDocument1], generation.pOriginalID )
	
				end
	
				if goodline
	
					links = links + nextline + Str.CRLF + "<br>"
	
				else
	
					links = links + errorline + Str.CRLF + "<br>"
	
				end
	
				nextline = ""
				errorline = ""
				goodline = TRUE
	
			end
	
		end
	
		return links
	
	end
	
	override function Assoc Send ( \
		DAPINODE 	transmittalNode, \
		Dynamic 	transMetadata,\
		Dynamic 	nodeRights,\
		DAPINODE	transmittalListNode,\
		Dynamic		transListData,\
		List		recipientFilter = UNDEFINED, Integer cacheId = 0 )
	
		Assoc			attachment		
		Assoc			change			
		Assoc			emailresult		
		Assoc			email_body		
		Assoc			result			
		Assoc			right			
		Assoc			rtnval			
		Boolean			found			
		Boolean			ok				
		Dynamic			status			
		List			external_recipients
		List			internal_recipients
		List			to_users_emails_List
		List			cc_users_emails_List
		List			rightsList		
		List			transChangeList	
		RecArray		attachments	
		RecArray		documents		
		SMTPSession		mailSession		
		String			ApiError		
		String			errMsg			

		Dynamic			prgCtx			 = undefined
		Dynamic			recipients		 = undefined
		Record			recip			 = undefined
		String			sender			 = ""
		String			subject			 = ""
		String			message			 = ""
		String			acksection		 = ""
		String			header			 = ""
		String			footer			 = ""
		String			links			 = ""
		Assoc			placeholderData
		String			query
		Dynamic			dbResults

		
		rtnval.OK = true
		
		Object llnode	= $LLIAPI.LLNodeSubsystem.GetItem( transmittalNode.pSubType )	
		
		$Transmittal.Utils.Log(4,Str.Format("Zip And Email: Send start, nodeid: %1",transmittalNode.pID))
		
		result = $LLIApi.NodeUtil.FindDapiCtx( transmittalNode )		
		if ( !result.OK )
			errMsg = [TRANSMITTAL_ERRMSG.CouldNotGetContextToSendEmail]
			._MajorSendFailure(prgCtx, transmittalNode, errMsg)
			return result
		end
		prgCtx = result.dapiCtx.fPrgCtx
		
		Assoc events 
		Dynamic cacheResult = $LLIAPI.CacheUtil.Load( prgCtx, cacheId )
		if cacheResult.ok and IsDefined(cacheResult.ObjectValue) AND IsFeature(cacheResult.ObjectValue, 'Events')
			events = cacheResult.ObjectValue.Events
		end
		
		if ( IsUnDefined( events ) )

			events = Assoc.CreateAssoc()

		end

		if ( !IsFeature( events, 'EmailMethods' ) || IsUndefined( events.EmailMethods ) )

			RecArray EmailMethods = RecArray.Create({'DeliveryMethod', 'TimeStamp', 'Message'})
			events.EmailMethods = EmailMethods

		end
			
		//////////////////////////////////////////////////////////////
		// Setup the SMTP Session
		//////////////////////////////////////////////////////////////					
		CAPICONNECT	capiConn	= prgCtx.fDBConnect.fConnection	// capi connection variable
		Assoc 		config		= $LLNotify.NotifyConfigCache.Get( prgCtx, "NotifyConfig" )
		
		rtnval = KERNEL::MailUtils.GetNotificationSMTPSession( prgCtx )
		
		if ( rtnval.ok == TRUE )
		
			mailSession = rtnval.mailSession
		
		else
		
			errMsg = [TRANSMITTAL_ERRMSG.CouldNotConnectToMailServer] + " - " + rtnval.errMsg
			._MajorSendFailure(prgCtx, transmittalNode, errMsg)
			
			echo( '......SMTP Error: ' + rtnval.errMsg )
		
		end
		
		if( rtnval.ok )
		
			//////////////////////////////////////////////////////////////
			// Get the Sender's email (who clicked "Send Transmittal")
			//////////////////////////////////////////////////////////////
			if ( transListData.use_sender == 1 )
				sender = transListData.sender_address
			else		
				rtnval = ._GetSender(prgCtx, transmittalNode)
				if rtnval.OK
					sender = rtnval.email
				else
					errMsg = [TRANSMITTAL_ERRMSG.CouldNotRetrieveSender]
					._MajorSendFailure(prgCtx, transmittalNode, errMsg)
					return rtnval
				end
			end
				
	
			//////////////////////////////////////////////////////////////			
			// Set the Subject to the name of the transmittal
			//////////////////////////////////////////////////////////////
			placeholderData.prgCtx = prgCtx
			placeholderData.transData = transMetadata
			placeholderData.transListData = transListData
			placeholderData.transmittalName = transmittalNode.pName

			if( IsDefined( $CRT ) && IsFeature( transMetadata, "project_id" ) && IsDefined( transMetadata.project_id ) && transMetadata.project_id > 0 )

				query = "SELECT PROJECT FROM CRT_PROJECT WHERE PROJECTID=:A1"
				dbResults = CAPI.Exec( prgCtx.fDBConnect.fConnection, query, transMetadata.project_id )

				if( IsNotError( dbResults ) && Length( dbResults ) > 0 )

					placeholderData.transmittalProject = dbResults[1].PROJECT

				end

			end
			subject = $Transmittal.EmailUtils.GetSubject(transmittalNode,placeholderData)


			//////////////////////////////////////////////////////////////
			// Get the recipients from the DAPINode
			//	Get all Email recipients
			//		Get all Internal recipients
			// 		Get all External recipients
			//////////////////////////////////////////////////////////////
			status = llnode.GetRecipients(transmittalNode, .fkey, recipientFilter)
			if ( !status.OK )
				errMsg = status.ErrMsg
				._MajorSendFailure(prgCtx, transmittalNode, errMsg)
				return status
			else
				recipients = status.recipients
			end
	
			if ( Length( recipients ) > 0 )
	
				message = ._GetMessage(transmittalNode)
				header 	= $Transmittal.EmailUtils.GetHeader(prgCtx,transmittalListNode.pID,transmittalNode.pID,placeholderData,TRUE)
				footer 	= $Transmittal.EmailUtils.GetFooter(prgCtx,transmittalListNode.pID,transmittalNode.pID,TRUE )
				if ( transListData.document_links == 1 &&
						 config.ok &&
						 IsDefined( config.data ) &&
						 IsFeature( config.data, "config" ) &&
						 IsDefined( config.data.config ) &&
						 IsDefined( config.data.config.URL ) )

					links = ._GetLinks( prgCtx, transmittalNode, config.data.config.URL )
				end
		
				status = ._AddAttachments( transmittalNode )
				if ( status.OK )		
					attachments = status.Attachments
					
					if(status.Documents)
						documents = status.Documents
					end
					rtnval.recipients = Assoc.CreateAssoc()
				
					$Transmittal.Utils.Log(4,Str.Format("Zip And Email: Send recipient specific start, nodeid: %1",transmittalNode.pID))
					//////////////////////////////////////////////////////////			
					// For each recipient
					//////////////////////////////////////////////////////////
		
					for recip in recipients
						
						if isDefined(recip.lluserid) && (recip.lluserid != 0)

							if( transListData.primary_recip_to )

								if( recip.is_primary == 1 )

									to_users_emails_List = List.SetAdd( to_users_emails_List, recip.email )

								else

									cc_users_emails_List = List.SetAdd( cc_users_emails_List, recip.email )

								end

							else

								to_users_emails_List = List.SetAdd( to_users_emails_List, recip.email )

							end
							internal_recipients =   List.SetAdd( internal_recipients , recip)											
							rightsList = nodeRights
							found = False
							change = Assoc.CreateAssoc()
							change.RightID = recip.lluserid 
							change.Permissions = $PSee | $PSeeContents

							for right in rightsList
								if ( right.RightID == recip.lluserid )
								
									change.Type = $LLIAPI.UpdateRightReplace
									change.PermType = right.PermType
									change.Permissions |= right.Permissions 
									found = True
									break
								end
							end

							if ( !found )
								change.Type = $LLIAPI.UpdateRightAdd
								change.PermType = DAPI.PERMTYPE_ACL
							end

							transChangeList = { @transChangeList, change }

						else

							if( recip.is_primary == 1 )

								to_users_emails_List = List.SetAdd( to_users_emails_List, recip.email )

							else

								cc_users_emails_List = List.SetAdd( cc_users_emails_List, recip.email )

							end
							internal_recipients =   List.SetAdd( internal_recipients , recip)

						end

					end 

						//////////////////////////////////////////////////////////////////////////////////////
						//SEND EMAIL TO ALL THE RECIPIENTS
						/////////////////////////////////////////////////////////////////////////////////////
					
					//TL
					Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittalNode, llnode.GetMetadata(transmittalNode).Metadata, transListData)	
					String PON, ProjectN, IssueReason 		
					Integer POID = 0, IssuedID = 0, ProjectNameID = 0  
					Integer i
					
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
					
					subject = Str.Format('Transmittal %1 Sent for Information', subject)
					subject += ' (' + PON + ', ' + ProjectN + ', ' + IssueReason + ')'
					//TL End					
					
						emailresult = Assoc.CreateAssoc()
						email_body = ._GetBody(header, message, links, ackSection, footer)

						if( Length( to_users_emails_List ) == 0 )

							to_users_emails_List = cc_users_emails_List
							cc_users_emails_List = {}

						end
						
						assoc transAuditRec = assoc{ \
							"NodeID" : transmittalNode.pID, \
							"NodeName" : transmittalNode.pName, \
							"Discipline": "", \ 
							"To" : ( Length( to_users_emails_List ) > 0 ) ? Str.Join( to_users_emails_List, '; ' ) : 'Email isn''t assign.', \
							"From" : sender, \
							"Performer" : prgCtx.fUSession.fUserName, \
							"Status": "" \
						}
						
						if Length( to_users_emails_List ) > 0

							emailresult = KERNEL::MailUtils.SendMail(
											prgCtx,
											mailSession,
											to_users_emails_List,
											sender,
											subject,
											email_body.message,
											"",
											email_body.bodyFileMime,
											attachments,
											cc_users_emails_List )
						end

						if IsFeature(emailresult, 'OK') && emailresult.OK
							Assoc email_body_details = Assoc.CreateAssoc()
							email_body_details.header = header
							email_body_details.message = message
							email_body_details.footer = footer
							
							for recip in internal_recipients
								._SendSuccess(prgCtx, transmittalNode, recip.recipient_id)																		
								//ACKNOWLEDGEMENT TO EACH INTERNAL USER
								.SendAcknowledgement(prgCtx, capiConn, mailSession, config, transmittalNode, transListData, recip, Sender, subject, email_body_details)																	
							end
							transAuditRec.Status = "successfully sent"
						else
							errMsg = emailresult.errmsg
							transAuditRec.Status = errMsg
							for recip in internal_recipients
								._MinorSendFailure(prgCtx, transmittalNode, recip.recipient_id,errMsg )
							end
						end
						
						if IsFeature(emailresult, 'OK') && emailresult.OK
							Assoc email_body_details = Assoc.CreateAssoc()
							email_body_details.header = header
							email_body_details.message = message
							email_body_details.footer = footer
							for recip in external_recipients
								._SendSuccess(prgCtx, transmittalNode, recip.recipient_id)									
								//ACKNOWLEDGEMENT TO EACH INTERNAL USER
								.SendAcknowledgement(prgCtx, capiConn, mailSession, config, transmittalNode, transListData, recip, Sender, subject, email_body_details)								
							end
						else
							errMsg	 = emailresult.errmsg
							for recip in external_recipients									
								._MinorSendFailure(prgCtx, transmittalNode, recip.recipient_id, errMsg)
							end
						end			
						
					$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
					$Transmittal.Utils.Log(4,Str.Format("Zip And Email: Send recipient specific finish, nodeid: %1",transmittalNode.pID))
					
					
					status = llnode.NodeRightsUpdate( transmittalNode, transChangeList )
					if ( !status.OK )
						ok = False		
						errMsg = 	[TRANSMITTAL_ERRMSG.CouldNotApplyPermissionsToTransmittal]
						._MajorSendFailure( prgCtx, transmittalNode, errMsg )
					end
				else
					rtnval.OK = false
					rtnval.ErrMsg = attachment.ErrMsg
					errMsg = status.ErrMsg
					._MajorSendFailure(prgCtx, transmittalNode, errMsg)
	
				end // if attachment
				
				if(isDefined(documents))
					._CleanAttachments( documents )
				end
				
				._CleanAttachments( attachments )
															
			end // if recipients length
		
		else
			errMsg = [TRANSMITTAL_ERRMSG.CouldNotConnectToMailServer]
			._MajorSendFailure(prgCtx, transmittalNode, errMsg)
		end	
		
		if ( IsUndefined( rtnval.OK ) )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = ApiError
		end
		
		if(rtnval.ErrMsg == '')
			RecArray.AddRecord(events.EmailMethods, {.fKey, Date.Now(),Str.Format([TRANSMITTAL_HTMLLABEL.Transmittal1SuccessfullySent], transmittalNode.pName)})
		else
			RecArray.AddRecord(events.EmailMethods, {.fKey, Date.Now(), rtnval.ErrMsg})
		end
		if cacheResult.ok and IsDefined(cacheResult.ObjectValue) AND IsFeature(cacheResult.ObjectValue, 'Events')
			cacheResult.ObjectValue.Events = events
			$LLIApi.CacheUtil.Update( prgCtx, cacheId, cacheResult.ObjectValue )
		end		
		
		$Transmittal.Utils.Log(4,Str.Format("Zip And Email: Send finish, nodeid: %1",transmittalNode.pID))
		return rtnval
		

	end


	override function SendAcknowledgement( Object		prgCtx,\
		CAPICONNECT		capiConn,\
		SMTPSession		mailSession,\
		Assoc			config,\
		DAPINODE		transmittalNode,\
		Dynamic			transListData,\
		Record			recip,\
		String			Sender,\
		String			subject,\
		Assoc			email_body_details )

		Assoc   ack
		String  ackSection = ""
		Assoc   ack_emailresult
		Assoc   rtnval
		String  errMsg

		Dynamic status
		Assoc   email_body
		String  urlStr = ""


		rtnval.OK = TRUE

		// For V1 we assume anything other than NULL is "ack on transmittal"

		if ( IsDefined( recip ) && IsDefined( recip.ack_type ) && IsDefined( transListData.acknowledgement ) && ( transListData.acknowledgement == 1 ) )

			ack = ._AddAckRequired( capiconn, transmittalNode.pID, recip.recipient_id, TRUE )

			if ( ack.OK )

				if ( config.ok && 
						IsDefined( config.data ) && 
						IsFeature( config.data, "config" ) && 
						IsDefined( config.data.config ) && 
						IsDefined( config.data.config.URL ) )

					urlStr = config.data.config.URL

				end

				ackSection = Str.Format(
								"%1%2%3?func=transmittal.emailacknowledge&key=%4",
								[TRANSMITTAL_HTMLLABEL.ClickHereToAutomaticallyAcknowledgeThisTransmittal],
								"<br>",
								( IsDefined( transListData.acknowledgement_url ) && 
					Length( transListData.acknowledgement_url ) > 0 ) ?
					transListData.acknowledgement_url :
					urlStr,
								Web.Escape( ack.ackKey ) )


			else

				rtnval.OK = FALSE
				rtnval.ErrMsg = ack.ErrMsg
				errMsg = ack.ErrMsg
				._MinorSendFailure( prgCtx, transmittalNode, recip.recipient_id, errMsg )


			end

			email_body = ._GetBody(
							email_body_details.header,
							email_body_details.message,
							"",
							ackSection,
							email_body_details.footer )
			assoc transAuditRec = assoc{ \
							"NodeID" : transmittalNode.pID, \
							"NodeName" : transmittalNode.pName, \
							"Discipline": "", \ 
							"To" : ( recip.email ) ? recip.email : 'Email isn''t assign.', \ 
							"From" : sender, \
							"Performer" : prgCtx.fUSession.fUserName, \
							"Status": "" \
						}
			ack_emailresult = KERNEL::MailUtils.SendMail(
								prgCtx,
								mailSession,
								{ recip.email },
								sender,
								subject,
								email_body.message,
								"",
								email_body.bodyFileMime )

			if ( ack_emailresult.OK )

				._SendSuccess( prgCtx, transmittalNode, recip.recipient_id )
				transAuditRec.Status = "successfully sent"
			else

				errMsg = ack_emailresult.errmsg
				transAuditRec.Status = errMsg
				._MinorSendFailure( prgCtx, transmittalNode, recip.recipient_id, errMsg )
				// Delete the acknowledgement record

				if ( recip.ack != 0 )

					status = CAPI.Exec(
								capiconn,
								"DELETE FROM trans_recip_ack WHERE trans_id=:A1 AND ack_key=:A2",
								transmittalNode.pID,
								ack.ackKey )

					if ( IsError( status ) )

						rtnval.OK = FALSE
						rtnval.ErrMsg = 
							[TRANSMITTAL_ERRMSG.CouldNotRemoveTransmittalAcknowledgementRecord]
						rtnval.ApiError = status

					end

				end
			end
			$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
		end

		return undefined

	end

end

