package KPOTRANSMITTALEXTENSION::DeliveryMethod

public object ToContractor inherits TRANSMITTAL::DeliveryMethod
	
	override	Boolean	fEnabled = TRUE
	override	Integer	fKey = 10
	override	String	fName = 'To Contractor'
	override	Boolean	fResendAllowed = TRUE
	
	override script Send
		function Assoc Send( \
			DAPINODE	transmittal, \
			Dynamic 	transData,\
			Dynamic 	nodeRights,\
			DAPINODE	transmittalListNode,\
			Dynamic		transListData,\
			List		recipientFilter	= UNDEFINED, \
			Integer 	cacheId = 0 )
			
			Assoc		headerData, change, right, rtnval
			Boolean		found, ok = True
			Dynamic		apiError, status
			List		rightsList, documents, transChangeList, documentContent
			Object		dbConnect, prgCtx, llnode = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType )
			RecArray	recipients
			Record		rec
			String		errMsg, organisation, PO = '', IssueReason = ''
			Integer i, j, POID, IssuedID, organisationID = 0
			DAPINODE incomingFolder, transmittalFolder, original, documentFolder
			
			status = $LLIApi.NodeUtil.FindDapiCtx( transmittal )
			
			if ( status.OK )
				
				prgCtx = status.dapiCtx.fPrgCtx
				dbConnect = status.dapiCtx.fDbConnect
				
			else
				
				ok = FALSE
				._MajorSendFailure( prgCtx, transmittal, [TRANSMITTAL_ERRMSG.CouldNotGetContextToSendEmail] )
				rtnval = status
			end
			
			if ( ok )
				
				status = llnode.GetRecipients( transmittal, .fKey, recipientFilter )
				if ( status.OK )
					
					recipients = status.recipients
				else
					
					ok = FALSE
					._MajorSendFailure( prgCtx, transmittal, status.ErrMsg )
					rtnval = status
				end
			end
			
			if ( ok && Length( recipients ) > 0 )
				
				for rec in recipients
					
					// For V1 we assume anything other than NULL is "ack on transmittal"
					
					if ( IsDefined( rec.ack_type ) )
						
						status = ._AddAckRequired( dbConnect.fConnection, transmittal.pID, rec.recipient_id, TRUE )
						
						if ( !status.OK )
							
							ok = FALSE
							rtnval = status
							._MinorSendFailure( prgCtx, transmittal, rec.recipient_id, status.ErrMsg )
								
							continue
							// move on to next recipient
						end
					end
					
					if ( IsDefined( rec.lluserid ) && rec.lluserid != 0 )
						
						status = llnode.NodeRightsGet( transmittal )
						
						if ( status.OK )
							
							rightsList = status.Rights
							found = False
							change = Assoc.CreateAssoc()
							change.RightID = rec.lluserid
							change.Permissions = $PSee | $PSeeContents
							
							for right in rightsList
								
								if ( right.RightID == rec.lluserid )
									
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
						end
					end
				end
				
				status = llnode.NodeRightsUpdate( transmittal, transChangeList ) 
				
				if ( !status.OK )
					
					ok = False
					errMsg = [TRANSMITTAL_ERRMSG.CouldNotApplyPermissionsToTransmittal]
					._MajorSendFailure( prgCtx, transmittal, errMsg )
				end
				
				if ( ok )
					status = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittal, transData, transListData)
					if ( !status.OK )
						ok = False
						._MajorSendFailure ( prgCtx, transmittal, status.errMsg )
					end	
				end
					
				if ( ok )
					headerData = status.headerData
					for i = 1 to Length(headerData.FormData.Content.RootSet.Children)
						if headerData.FormData.Content.RootSet.Children[i].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.ToOrganisation]
							organisationID = headerData.FormData.Content.RootSet.Children[i].ID
						end
						if headerData.FormData.Content.RootSet.Children[i].Name == 'PO'
							POID = headerData.FormData.Content.RootSet.Children[i].ID
						end
						if headerData.FormData.Content.RootSet.Children[i].Name == 'Issue_Reason'
							IssuedID = headerData.FormData.Content.RootSet.Children[i].ID
						end
					end
					if POID != 0
						PO = headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
					end
					if IssuedID != 0
						IssueReason = headerData.FormData.DataAssoc.Values[1].(IssuedID).Values[1]
					end
					if organisationID != 0
						organisation = headerData.FormData.DataAssoc.Values[1].(organisationID).Values[1]
					else
						ok = FALSE
						._MajorSendFailure ( prgCtx, transmittal, Str.Format('Could not find "%1" atribute in Transmittal Data', [TRANSMITTALEXTENSION_ATTRNAME.ToOrganisation]) )
					end
				end
				
				if (ok)
					status = $KPOTRANSMITTALEXTENSION.Utils.findIncomingFolder(prgCtx, organisation, 'CONTRACTORSFOLDER')
					if ( !status.OK )
						ok = False
						._MajorSendFailure ( prgCtx, transmittal, status.errMsg )
					end 
				end
				
				if (ok)
					incomingFolder = status.incomingFolder
					status = DAPI.ListSubNodes(incomingFolder, Str.Format(" Name = '%1'", transmittal.pName))
					if IsNotError(status) && Length(status) > 0
						status = DAPI.DeleteNode(status[1])
					end
				end
				
				if (ok) 
					status = $KPOTRANSMITTALEXTENSION.Utils.createFolder(prgCtx, transmittal.pName, incomingFolder.pID)
					if ( !status.OK )
						ok = False
						._MajorSendFailure ( prgCtx, transmittal, status.errMsg )
					end	
				end
				
				if (ok)
					transmittalFolder = status.node
					status = llnode.GetDocuments(transmittal)
					if ( !status.OK )
						ok = False
						._MajorSendFailure ( prgCtx, transmittal, status.errMsg )
					end
				end
				
				if (ok) //need to modify for Documents too (suptype 144) not only for Compounds (suptype 136)
					documents = status.Documents
					for i = 1 to Length(documents)
						status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, documents[i].pOriginalID)
						if IsError(status)
							ok = False
							._MajorSendFailure ( prgCtx, transmittal, 'Could not get original Document' )
							break
						end	
						original = status
						status = $KPOTRANSMITTALEXTENSION.Utils.createFolder(prgCtx, original.pName, transmittalFolder.pID)
						if ( !status.OK )
							ok = False
							._MajorSendFailure ( prgCtx, transmittal, status.errMsg )
							break
						end
						documentFolder = status.node
						status = DAPI.ListSubNodes(original)
						if IsError(status)
							ok = False
							._MajorSendFailure ( prgCtx, transmittal, 'Could not get Document content' )
							break	
						end	
						documentContent = status
						for j = 1 to Length(documentContent)
							if IsDefined(Str.Locate(documentContent[j].pName, 'Comments Sheet.xlsx')) || documentContent[j].pOrdering == 0	
								status = DAPI.CopyNode(documentContent[j], documentFolder)
								if IsError(status)
									ok = False
									._MajorSendFailure ( prgCtx, transmittal, 'Could not copy Document content to Document folder NodeID = ' + Str.String( documentContent[j].pID ) + "; " + "ParentID = " + Str.String( documentFolder.pID ) )
									break
								end
							end
						end
						if !ok
							break
						end
					end
					//Find VDR Attachment Folder
					String sqlStr = "select top 1 TTT.attach_folder_id from DTreeCore DDD " + \
									"inner join trans_data TTT on TTT.doc_folder_id = DDD.ParentID " + \
									"where DDD.OriginDataID in " + \
									"(select DD.OriginDataID  from trans_data TT " + \
									"inner join DTreeCore DD on TT.doc_folder_id = DD.ParentID " + \
									"where TT.trans_id = :A1 and DD.DataType = 136) " + \
									"and TTT.trans_id <> :A2 " + \
									"and (select P.Name from DTreeCore D inner join DTreeCore P on D.ParentID = P.DataID where D.DataID = TTT.trans_id) = '0. Internal Transmittals' " + \
									"order by TTT.trans_id desc"
					status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, transmittal.pID, transmittal.pID) 
					if !IsError(status) && Length(status) > 0
						status = DAPI.GetNodeByID(prgCtx.fDSession.fSession, status[1].attach_folder_id)
						if !IsError(status)
							DAPINODE trmAttachFolder = status
							status = DAPI.ListSubNodes(original)
							if !IsError(status) && Length(status) > 0
								status = DAPI.CopyNode(trmAttachFolder, transmittalFolder)
							end	
						end
					end
				end
				
				for rec in recipients
					//Send notification
					if ok
						Assoc sessionSMTP, template
						CAPICONNECT capiConn = prgCtx.fDBConnect.fConnection
						Assoc config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )
						String sender, subject, body, DCCMailBox
						List ccList = {}
						
						status = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
						if ( isNotError( status ) && isDefined( status ) )
							//sender = status.DCCMailBox
							//ccList = List.SetAdd(ccList, status.DCCMailBox)
							DCCMailBox = status.DCCMailBox
						end
						
						//sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, status.SMTPServer, status.SMTPPort)
						
						sessionSMTP = KERNEL::MailUtils.GetSMTPSession( prgCtx, 
													config.smtpServer, 
													config.smtpPort, 
													config.smtpssl, 
													config.smtpauth, 
													config.smtpUsername, 
													config.smtpPassword,
													config.smtpTimeout,
													config.SMTPHELOHostName )
						
						sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
						
						if( sessionSMTP.ok )
							
							/*if IsUndefined(sender)
								sender = config.DftMsgFromAddress
							end*/
							
							status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMExternalNotification'")
							if IsNotError(status) && Length (status) > 0
								template = Assoc.FromRecord(status[1])
							else
								ok = false
								._MajorSendFailure ( prgCtx, transmittal, 'Could not get Notification template')
							end	
							
							if ok
								
								List headers
								Assoc a 
								
								a = Assoc{'field': 'Disposition-Notification-To', 'value': DCCMailBox}
								headers = List.SetAdd(headers, a)
								a =  Assoc{'field': 'Return-Receipt-To', 'value': DCCMailBox}
								headers = List.SetAdd(headers, a)
								
								a =  Assoc{'field': 'Reply-To', 'value': DCCMailBox}
								headers = List.SetAdd(headers, a)
								
								subject = Str.Replace(template.Subject, '%PO%', PO)
								subject = Str.Replace(subject, '%I%', IssueReason)
								
								if isDefined(recipientFilter)
									subject = Str.Replace(subject, '%transmittal%', (transmittal.pName + ' Updated') )
									
									
									if isDefined(transData.comments) && Length(transData.comments) > 0
										body = Str.Replace(template.Message, '%transmittal%', (transmittal.pName + ' Updated') + '<br>' + transData.comments )
									else
										body = Str.Replace(template.Message, '%transmittal%', (transmittal.pName + ' Updated') )
									end
								else
									subject = Str.Replace(subject, '%transmittal%', transmittal.pName)
									body = Str.Replace(template.Message, '%transmittal%', transmittal.pName)
								end
								
								RecArray attachments
								status = ._AddAttachments( transmittal )
								if ( status.OK )		
									attachments = status.Attachments
								end
								
								status = KPOTRANSMITTALEXTENSION::MailUtils.SendMail( 
									prgCtx,
									sessionSMTP.mailSession,\
									{rec.email},\
									sender,\
									subject,\
									body,\
									undefined,\
									'text/html',\ 
									attachments[1].FilePath,\
									ccList, \ //undefined,\
									undefined,\
									attachments[1].DisplayName,
									headers )
								
								._CleanAttachments(attachments)
							end
							assoc transAuditRec = assoc{ \
								"NodeID" : transmittal.pID, \
								"NodeName" : transmittal.pName, \
								"Discipline": "", \
								"To" : rec.email, \ 
								"From" : sender, \
								"Performer" : prgCtx.fUSession.fUserName, \
								"Status": "Sent" \
							}
							if !( IsFeature(status, 'OK') && status.OK )
								ok = False
								._MinorSendFailure( prgCtx, transmittal, rec.recipient_id, status.errMsg )
								._MajorSendFailure( prgCtx, transmittal, status.errMsg + ' (' + rec.email +')' )
							end
							$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
						end
					end
				end
			end
			
			if ok
				._SendSuccess( prgCtx, transmittal )
			end
			
			if ( IsUndefined( rtnval.OK ) )
				
				rtnval.OK = ok
				rtnval.ErrMsg = errMsg
				rtnval.ApiError = apiError
			end
			
			return rtnval
		end
	endscript
	
	override function void __Init()
		
		if ( .fEnabled )
			
			$Transmittal.DeliveryMethodSubsystem.RegisterItem( this, .fKey )
		end
	end
	
	function Assoc _AddAttachments( DAPINode transmittal )
		
		Assoc		rtnval, settings
		String		errMsg, outputpath	= ""
		Dynamic		apiError, status, latestversion,upversion
		Record		transListData
		Object		prgCtx, lltrans
		DAPINODE	transList, coversheet = undefined
		Boolean		ok = TRUE
		RecArray	attachments	= RecArray.Create( { "FilePath", "MimeType", "DisplayName", "Encoding" } )
		Integer 	attMaxSize = 0, coversheet_id = 0
		
		status = $LLIApi.NodeUtil.FindDapiCtx( transmittal )
		if status.OK
			prgCtx = status.dapiCtx.fPrgCtx
		else
			ok = FALSE
			rtnval = status
		end
		
		if ( ok )
			status = $MULTIFILE.Settings.Get( prgCtx )
			if status.ok
				AttMaxSize = status.config.emlatt_max_size
			else
				ok = FALSE
				rtnval = status
			end
		end
		
		if ( ok )
			status = $Transmittal.Utils.GetRenditionSettings( prgCtx )
			if ( status.OK )
				settings = status.settings
			else
				ok = FALSE
				rtnval = status
			end
		end
		
		if ( ok )
			lltrans = $LLIAPI.LLNodeSubsystem.GetItem($TypeTransmittal)
			
			// need to metadata to get the coversheet id
			status = lltrans.GetMetaData(transmittal)
			if ( status.OK )
				coversheet_id = status.metadata.coversheet_id
			else
				ok = FALSE
				rtnval = status
			end
		end
		
		if ( ok )
			status = lltrans.GetTransmittalList( transmittal )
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
		end
		
		if ( ok ) && IsDefined(coversheet_id)
			status = DAPI.GetNodeByID(prgCtx.DSession().fSession, coversheet_id)
			if ( IsNotError( status ) )
				latestversion = DAPI.GetVersion( status,status.pVersionNum )
				if(latestversion.pMimeType == "text/html")
					latestversion.pFileType = "html"
					upversion = DAPI.UpdateVersion( latestversion)
					DAPI.RefreshNode(status)
				elseif( latestversion.pMimeType == "application/vnd.ms-excel" )
					latestversion.pFileType = "xls"
					upversion = DAPI.UpdateVersion( latestversion )
					DAPI.RefreshNode(status)
				elseif(latestversion.pMimeType == "application/msword")
					latestversion.pFileType = "doc"
					upversion = DAPI.UpdateVersion( latestversion )
					DAPI.RefreshNode(status)
				end	
				echo( upversion )
				coversheet = status
			else
				ok = FALSE
				apiError = status
				errMsg = 'Could not get cover sheet.'
			end
		end
		
		if ( ok )
			// we need some unique temporary directory to copy the coversheet to
			// so that it isn't deleted by the Send method, before a different
			// delivery method needs it.
			status = $MULTIFILE.Utils.CreateUniquePath( prgCtx, Str.ValueToString(prgCtx.USession().fUserID) )
			if ( status.OK )
				outputPath = status.path
			else
				ok = FALSE
				rtnval = status
			end
		end
		
		if ( ok ) && IsDefined( coversheet )
			// copy the cover sheet to the unique temp directory
			status = $Transmittal.Utils.CopyCoverSheetToZipDirectory( prgCtx, \
															coversheet, \
															coversheet.pVersionNum, \ 
															'', \
															outputPath,\
															transListData.pdf_coversheet, \
															settings.renditionExt )
			
			// Make sure the attachment is not too big!
			if ( status.OK )
				if $Transmittal.Utils.BytesToKB(status.fileSize) > attMaxSize
					ok = FALSE
					errMsg = Str.Format( [TRANSMITTAL_ERRMSG.AttachmentSizeExceedMaximumSizeOf1], attMaxSize )
				else
					RecArray.AddRecord( attachments, { status.filepath, $WebDSP.MimeTypePkg.GetFileExtMIMEType( settings.renditionExt ), status.fileName, UNDEFINED } )
				end
			else
				ok = FALSE
				rtnval = status
			end
		end	
		
		if ( IsUndefined( rtnval.OK ) )
			rtnval.OK = ok
			rtnval.ApiError = apiError
			rtnval.ErrMsg = errMsg
			rtnval.Attachments = attachments
		end
		
		return rtnval
	end
	
	function void _CleanAttachments( RecArray attachments )
		
		Record	rec
		
		for rec in attachments
			File.Delete( rec.FilePath )
		end
	end

end