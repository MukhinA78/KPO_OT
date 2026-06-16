package KPOTRANSMITTALEXTENSION::Utils

public Object TransUpdateUtils inherits KPOTRANSMITTALEXTENSION::KPOTransmittalExtensionRoot
	
	public function Assoc CheckDiscipline(Object prgCtx, String discName, Integer ProjectID)
		
		Assoc		rtnVal
		Dynamic		resultSQL, rec
		String		textSQL
		Assoc		discipline
		
		rtnVal.errMsg = ''
		rtnVal.ok = true
		
		textSQL = "select Attr_RecordID, Attr_Discipline as Discipline, Attr_SharedMail as SharedMail from KPO_EDPM_DisciplineEngineers where Attr_Discipline='%1'"
		textSQL = Str.Format(textSQL, discName)
		resultSQL = CAPI.Exec( prgCtx.fDBConnect.fConnection, textSQL )
		
		if isError( resultSQL )
			rtnVal.errMsg = Str.Format("Cannot get Discipline %2 in the KPO_EDPM_DisciplineEngineers table. Error text: %1", Error.ErrorToString(resultSQL), discName) //TODO properties file
			rtnVal.ok = false
			return rtnVal
		end
		
		if Length( resultSQL ) < 1
			rtnVal.errMsg = Str.Format('No Discipline "%1" in Dictionary', discName)//TODO properties file
			rtnVal.ok = false
			return rtnVal	
		end
		
		discipline = Assoc.FromRecord(resultSQL[1])
		
		textSQL = "select * from KPO_EDPM_DisciplinesForProjects where disciplineID=%1 and projectID=%2"
		textSQL = Str.Format(textSQL, discipline.Attr_RecordID,ProjectID)
		resultSQL = CAPI.Exec( prgCtx.fDBConnect.fConnection, textSQL )
		
		if isError( resultSQL )
			rtnVal.errMsg = Str.Format("Cannot get Discipline for Project record in the KPO_EDPM_DisciplinesForProjects table. Error text: %1", Error.ErrorToString(resultSQL)) //TODO properties file
			rtnVal.ok = false
			return rtnVal
		end
		
	/*	if Length( resultSQL ) < 1
			rtnVal.errMsg = Str.Format('No Discipline "%1" in Dictionary KPO_EDPM_DisciplinesForProjects', discName)//TODO properties file
			rtnVal.ok = false
			return rtnVal	
		end
	*/	
		discipline.users = {}
		if Length( resultSQL ) >0 
			for rec in resultSQL
				discipline.users = List.SetAdd(discipline.users, rec.userID)
			end
		end
		rtnVal.discipline = Assoc.CreateAssoc()
		rtnVal.discipline = discipline
		
		return rtnVal
	end
	
	public function Assoc GetTransmittalHeaderData(Object prgCtx, Integer transmittalID)
		
		Assoc		rtnVal
		Dynamic		resultSQL, transList, status
		String		textSQL
		Integer		i, POID, ProjectNameID, IssuedID, SupplierID, DDMAttrID
		DAPINOde 	node
		Object		llnode
		
		rtnVal.errMsg = ''
		rtnVal.ok = true
		rtnVal.transHeaderData = Assoc.CreateAssoc()
		
		node = DAPI.GetNodeByID( prgCtx.DapiSess(), transmittalID )
		if IsError( node ) || !IsDefined( node )
				rtnVal.ok = false
				rtnVal.errMsg = "Cannot get DAPINODE, nodeID = " + Str.String(transmittalID)
				return rtnVal
		end
		
		llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		
		status = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType ).GetTransmittalList( node ) //TODO .fError
		
		transList = status.TransmittalList
		
		status = $LLIAPI.LLNodeSubsystem.GetItem( transList.pSubType ).GetMetadata( transList )
		
		Dynamic transListData = status.Metadata
		
		status = llnode.GetMetadata( node )

		Dynamic transData = status.Metadata
		
		Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, node, transData, transListData)
		
		if !(headerData.ok)
			rtnVal.ok = false
			rtnVal.errMsg = headerData.errMsg
			return rtnVal
		end
		
		for i = 1 to Length( headerData.headerData.FormData.Content.RootSet.Children )

			if headerData.headerData.FormData.Content.RootSet.Children[i].Name == 'DDM'

				DDMAttrID = headerData.headerData.FormData.Content.RootSet.Children[i].ID

			end

			if headerData.headerData.FormData.Content.RootSet.Children[i].Name == 'PO'

				POID = headerData.headerData.FormData.Content.RootSet.Children[i].ID

			end

			if headerData.headerData.FormData.Content.RootSet.Children[i].Name == 'Project_Name'

				ProjectNameID = headerData.headerData.FormData.Content.RootSet.Children[i].ID

			end

			if headerData.headerData.FormData.Content.RootSet.Children[i].Name == 'Issue_Reason'

				IssuedID = headerData.headerData.FormData.Content.RootSet.Children[i].ID

			end

			if headerData.headerData.FormData.Content.RootSet.Children[i].DisplayName == 'From'

				SupplierID = headerData.headerData.FormData.Content.RootSet.Children[i].ID

			end

		end

		rtnVal.transHeaderData.DDMAttr = headerData.headerData.FormData.DataAssoc.Values[1].( DDMAttrID ).Values[1]
		rtnVal.transHeaderData.PO = headerData.headerData.FormData.DataAssoc.Values[1].( POID ).Values[1]
		rtnVal.transHeaderData.PON = headerData.headerData.FormData.DataAssoc.Values[1].( POID ).Values[1]
		rtnVal.transHeaderData.ProjectNameAtt = headerData.headerData.FormData.DataAssoc.Values[1].( ProjectNameID ).Values[1]
		
		textSQL = Str.Format(
					"select p.Attr_RecordID from KPO_EDPM_ProjectNames p where p.Attr_Description = '%1'",
					rtnVal.transHeaderData.ProjectNameAtt )
		resultSQL = CAPI.Exec( prgCtx.fDBConnect.fConnection, textSQL )

		if Length( resultSQL ) > 0

			rtnVal.transHeaderData.ProjectID = resultSQL[1].Attr_RecordID
			//TODO .fError
		end
		rtnVal.transHeaderData.IssueReason = headerData.headerData.FormData.DataAssoc.Values[1].( IssuedID ).Values[1]
		rtnVal.transHeaderData.Supplier = headerData.headerData.FormData.DataAssoc.Values[1].( SupplierID ).Values[1]
		
		rtnVal.idDDM = headerData.headerData.FormData.DataAssoc.Values[1].(DDMAttrID).Values[1]
		
		return rtnVal
	end
	
	public function Assoc UpdateCompoundsPermissions(Object prgCtx, List changesArray, Assoc updateTasks)
		
		Assoc		rtnVal
		Dynamic		rec, status
		Assoc		changes = Assoc.CreateAssoc()
		List		removeRights, addRights
		Assoc 		right
		Integer		userID, docID
		DAPINODE	compound, doc
		Object		llcompound	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeCompoundDoc )
		
		rtnVal.errMsg = ''
		rtnVal.ok = true
		
		//prepare changes Assoc
		for rec in changesArray

			if !( isFeature(changes, rec.docname) )
				changes.(rec.docname) = Assoc.CreateAssoc()
				changes.(rec.docname).removeRights = {}
				changes.(rec.docname).addRights = {}
				changes.(rec.docname).compdocID = rec.docid
			end
			
			for userID in updateTasks.(rec.discipline).users
				right = Assoc.CreateAssoc()
				switch rec.event
					case 'add'
						right.Type = $LLIAPI.UpdateRightAddReplace
						right.RightID = userID
						right.PermType = DAPI.PERMTYPE_ACL
						
						switch rec.role
							case 'A'
								right.Permissions = ($PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | 
													$PRemoveNode | $PAddMajorVersion | $PDeleteVersions | $PCheckout | 
													$Brava.PDownload | $Brava.PPrint | $Brava.PMarkup | $Brava.PReview | 
													$Brava.PStampAuthor | $Brava.PRedact)
							end
							case 'R'
								right.Permissions = ($PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | 
													$PRemoveNode | $PAddMajorVersion | $PDeleteVersions | $PCheckout | 
													$Brava.PDownload | $Brava.PPrint | $Brava.PMarkup | $Brava.PReview | 
													$Brava.PStampAuthor)
							end
							case 'F'
								right.Permissions = ($PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | 
													$PRemoveNode | $PAddMajorVersion | $PDeleteVersions | $PCheckout | 
													$Brava.PDownload | $Brava.PPrint | $Brava.PMarkup | $Brava.PReview | 
													$Brava.PStampAuthor)
							end
							case 'I'
								right.Permissions = ($PSee | $PSeeContents)
							end
						end
						
						changes.(rec.docname).addRights = List.SetAdd(changes.(rec.docname).addRights,right)
					end
					
					case 'remove'
						right.Type = $LLIAPI.UpdateRightRemove
						right.RightID = userID
						right.PermType = DAPI.PERMTYPE_ACL
						
						changes.(rec.docname).removeRights = List.SetAdd(changes.(rec.docname).removeRights,right)
					end
				end
			end
			
		end
		
		//update compounds rights
		for rec in changes
			compound = DAPI.GetNodeByID(prgCtx.DapiSess(), rec.compdocID)
			if ( isError( compound ) )
				rtnVal.ok = FALSE
				return rtnVal
			end
			
			status = ._UpdateDocNodeRights(rec, compound)
			if !(status.ok)
				rtnVal.ok = false
				return rtnVal
			end
			
			//get children documents list
			List docChildren = ._GetChildrenDocumentsList(prgCtx, rec.compdocID)

			for docID in docChildren
				doc = DAPI.GetNodeByID( prgCtx.DapiSess(), docID )
				if ( isError( doc ) )
					rtnVal.ok = FALSE
					return rtnVal

				end

				status = ._UpdateDocNodeRights( rec, doc )
				if !( status.ok )
					rtnVal.ok = FALSE
					return rtnVal
				end
				
			end
		end
		
		return rtnVal
		
	end
	
	function String GetInfoLinks( Object prgCtx, DAPINODE transmittal, String URL, List docs )

		Dynamic		status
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
		Dynamic 	GetAllRenditions, rendition
		DAPINODE	Node = undefined
		Dynamic		URLext
		Dynamic		doc
		Boolean		ok = TRUE
		Assoc		rtnval

		for doc in docs
			
			generation = doc.genNode
			//TL it seems should be cleared each iteration
			nextline = ""
			//TL End  

			//original = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, generation.pOriginalID )
			original = doc.Node
			if IsNotError( original )

				llnode = $LLIAPI.LLNodeSubsystem.GetItem( original.pSubType )

				if ( IsDefined( original.pMajor ) && isDefined( original.pMinor ) )

					versionDisplay = Str.Format( "%1.%2", generation.pMajor, generation.pMinor )
					//TL versionDisplay for compound document

					if original.pSubType == 136

						status = CAPI.Exec(
									prgCtx.fDbConnect.fConnection,
									'select * from DTree where OwnerID = :A1 and ParentID = :A2 and Major = :A3 and Minor = :A4',
									original.pID,
									-original.pID,
									generation.pMajor,
									generation.pMinor )

						if ( !IsError( status ) && Length( status ) == 1 )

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
					lltrans = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittal )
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

										URLext = TRANSMITTAL::DeliveryMethod::EmailMethods.URLString(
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

							nextline = 
								nextline + 
								Str.CRLF + 
								"<br>" + 
								Str.Format(
									"%1 (%2): %3/open/%4",
									original.pName,
									versionDisplay,
									URL,
									generation.pID )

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
								URLext = TRANSMITTAL::DeliveryMethod::EmailMethods.URLString(
											prgCtx,
											Node,
											versionDisplay,
											rendition.pMIMETYPE,
											rendition.pTYPE )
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

							URLext = TRANSMITTAL::DeliveryMethod::EmailMethods.URLString(
										prgCtx,
										original,
										Str.ValueToString( original.pVERSIONNUM ),
										version.pMIMETYPE )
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

						URLext = TRANSMITTAL::DeliveryMethod::EmailMethods.URLString(
									prgCtx,
									original,
									Str.ValueToString( original.pVERSIONNUM ),
									version.pMIMETYPE,
									'TSMT' )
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

		return links

	end

	function Assoc AddTask( Object prgCtx, String role, Integer disciplineID, List users, Assoc rec, Integer transmittalID)
		
		Assoc		rtnVal, transRight, tasklistRight, createInfo, transAuditRec, doc, names, transHeaderData
		Integer		userID, j
		DAPINODE	transmittal, task = UNDEFINED
		Object		lltransmittal,
					lltasklist	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeTaskList ),
					lltranstask = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittalTask )
		
		List		docList = {}, emails_List, llusers = {}
		Record		r, recipient, currentName
		String		Instructions, docName, query, disciplineName, sender,
					taskName = "%1 (%2-%3-DDM)" //1 - trans name, 2 - discipline name, 3 - role
		String 		templateName = UNDEFINED
		Dynamic		status, transListData, transData, transList, res, val, user,
					transPermissions = ($PSee | $PSeeContents), \
					tasklistPermissions = ($PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PDeleteVersions | $PCheckout | $PDelete), \
					permType = DAPI.PERMTYPE_ACL, \
					rightType = $LLIAPI.UpdateRightAddReplace
				
		rtnVal.errMsg = ''
		rtnVal.ok = true
		rtnVal.transRights = {}
		rtnVal.tasklistRights = {}
		
		transmittal = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, transmittalID )
		//get task info
		
		status = $KPOTransmittalExtension.TransUpdateUtils.GetTransmittalHeaderData(prgCtx,transmittalID)
		transHeaderData = status.transHeaderData

		lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType )
		
		status = lltransmittal.GetMetadata( transmittal )
		transData = status.Metadata

		status = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType ).GetTransmittalList(
					transmittal ) //TODO .fError

		transList = status.TransmittalList

		status = $LLIAPI.LLNodeSubsystem.GetItem( transList.pSubType ).GetMetadata( transList ) //TODO .fError

		transListData = status.Metadata

		status = lltransmittal.GetRecipients( transmittal, 9, undefined )

		sender = transListData.sender_address

		for r in status.recipients
			recipient = r
		end

		query = "select Name from DTree where DataID=%1"
		query = Str.Format(query, disciplineID)
			
		res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
		disciplineName = res[1].Name
		
		status = CAPI.Exec(prgCtx.fDBConnect.fConnection, "select Attr_SharedMail as SharedMail, Attr_RecordID from KPO_EDPM_DisciplineEngineers where Attr_Discipline = '" + disciplineName + "'")
		emails_List = {}
		if (isDefined(status[1].SharedMail))
			emails_List = List.SetAdd(emails_List,status[1].SharedMail)
		end//TODO if SharedMail is null
		
		//Audit info
		transAuditRec = assoc{ \
					"NodeID" : transmittal.pID, \
					"NodeName" : transmittal.pName, \
					"Discipline": disciplineName, \
					"From" : sender, \
					"Performer" : prgCtx.fUSession.fUserName, \ //TODO now admin, change to user who do update
					"Status": "successfully sent" \
				}
					
		transAuditRec.extendedData = Assoc.CreateAssoc()
		transAuditRec.extendedData.Role = role
		transAuditRec.extendedData.isActual = 1
		transAuditRec.extendedData.Event = 1 //add
		transAuditRec.extendedData.Recipients = RecArray.Create( { 'DisciplineID', 'UserID' } )
		transAuditRec.extendedData.Docs = RecArray.Create( { 'DocID', 'RevisionID' } )
		
		for userID in users
			RecArray.AddRecord(transAuditRec.extendedData.Recipients, {disciplineID,userID})
			user = UAPI.GetUserByID(prgCtx.USession().fSession, userID)
			if IsError(user)
				//TODO
			end
			llusers = List.SetAdd(llusers, Assoc.FromRecord(user[1]))
			emails_List = {@emails_List,user[1].MailAddress}
		end
		
		Assoc discip = Assoc.CreateAssoc()
		discip.Attr_RecordID = status[1].Attr_RecordID
		discip.Discipline = disciplineName
		discip.llusers = llusers
		discip.recipientID = disciplineID
		discip.SharedMail = status[1].SharedMail
		
		transAuditRec.("To") = ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.'
		
		//docList
		List docNames = {}
		status = $KPOTransmittalExtension.Utils.getTransmittalDocuments( transmittal )
		if ( status.ok )
			for docName in Assoc.Keys( rec.data )
				for val in status.documents
					if (val.pORIGINALID == rec.data.(docName))
						query = "select d.* from DTree d " + \
								"where d.ParentID=(select p.DataID from DTree p " + \ 
								"where p.OwnerID = " + Str.ValueToString(val.pOriginalID) + " and p.ParentID = -" + Str.ValueToString(val.pOriginalID) + " " + \ 
								"and p.Major = " + Str.ValueToString(val.pMajor) + " and p.Minor =  " + Str.ValueToString(val.pMinor) + ")"
						res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
		
						RecArray.AddRecord(transAuditRec.extendedData.Docs,{rec.data.(docName),res[1].DataID})
						
						doc = Assoc.CreateAssoc()
						doc.Node = DAPI.GetNodeByID(prgCtx.DapiSess(), rec.data.(docName))
						doc.Name = docName 
						docList = {@docList, doc}
						docNames = {@docNames, docName}
						break
					end
				end
			end
		end
		
		if !( role == 'I')
			query = "select DataID from DTree where ParentID=%1 and SubType=204"
			query = Str.Format(query, transmittalID)
			
			res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
			
			DAPINODE	taskList = DAPI.GetNodeByID(prgCtx.DapiSess(),res[1].DataID)
			
			status = lltasklist.NodeAssociatedVolumeGet( tasklist )
			
			if ( !status.OK )
				//TODO
			end
			
			DAPINODE tasklistvol = status.Volume
			
			for currentName in transmittal.pMultilingual
				names.( currentName.LanguageCode ) = Str.Format( taskName, currentName.Name, disciplineName, role )
			end
			
			
			//add task info
			
			createInfo.request					= Assoc.CreateAssoc()
			createInfo.request.Priority			= transListData.task_priority
			createInfo.request.DateDue			= transData.due_date
			createInfo.request.Status			= $Inbox.InboxUtil.fStatusPending
			createInfo.request.TransmittalID	= transmittal.pID // link the task to a transmittal
			createInfo.request.FolderID			= transData.doc_folder_id // link the task to the folder with generations
			createInfo.request.Comments			= transData.comments
			
			createInfo.request.AssignedTo = {}
			createInfo.request.RecipientID = recipient.recipient_id
			createInfo.request.RoleKey = role
			createInfo.request.reviewDocs = docList
			createInfo.request.Discipline = discip
			
			switch role
				case 'A'
					Instructions = 'List of documents pending your approval:%1%2'
					templateName = 'TRMApprovalTask'
				end
				case 'R'
					Instructions = 'List of documents pending your review:%1%2'
					templateName = 'TRMReviewTask'
				end
				case 'F'
					Instructions = 'Documents for Comments Consolidation are following:%1%2'
					templateName = 'TRMConsolidateTask'
				end
			end
			
			createInfo.request.Instructions = Str.Format(Instructions, Str.CRLF, Str.Join(docNames, Str.CRLF))
			
			for userID in users
				
				createInfo.request.AssignedTo = List.SetAdd(createInfo.request.AssignedTo,userID)
				
				//permissions to transmittal and tasklist
				
				tasklistRight = Assoc.CreateAssoc()
				tasklistRight.Type = rightType
				tasklistRight.RightID = userID
				tasklistRight.PermType = permType
				tasklistRight.Permissions = tasklistPermissions
				
				transRight = Assoc.CreateAssoc() 
				transRight.Type = rightType
				transRight.RightID = userID
				transRight.PermType = permType
				transRight.Permissions = transPermissions
				
				rtnVal.transRights = List.SetAdd(rtnVal.transRights, transRight)
				rtnVal.tasklistRights = {rtnVal.tasklistRights, tasklistRight}
			end
			
			status = lltranstask.NodeAlloc( tasklist, names )
			task = status.node
			
			status = lltranstask.NodeCreate( task, tasklistvol, createInfo )
			if ( !status.OK ) 
				//TODO
			end
			
			transAuditRec.extendedData.TaskID = task.pID
			
			for j = 1 to Length(createInfo.request.AssignedTo)
				$KPOTRANSMITTALEXTENSION.Utils.addTaskToUserTasksTab (prgCtx, createInfo.request.AssignedTo[j], status.node.pID, transHeaderData.PO + ' - ' + transHeaderData.Supplier)
			end
			
			//send message
			status = ._SendUpdateEmail(prgCtx,transmittal,transData,transListData,transHeaderData,emails_List,docList,task,templateName)
			
			if !(status.ok)
				rtnVal.ok = false
				rtnVal.errMsg = status.errMsg
				transAuditRec.Status = status.errMsg
			end
			//put to Audit
			$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
		else
			//send message
			status = .SendEmailForInfo(prgCtx,transmittal,transData,transListData,transHeaderData,emails_List,docList,task,templateName)
			transAuditRec.extendedData.TaskID = 0
			//put to Audit
			$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
		end
		
		return rtnVal
	end
	
	function Assoc UpdateTask( Object prgCtx, String role, Integer disciplineID, List users, Assoc rec, Integer transmittalID)
		
		Assoc		rtnVal, transRight, tasklistRight, createInfo, transAuditRec, doc, names, transHeaderData
		Integer		userID, j
		DAPINODE	transmittal, task = UNDEFINED
		Object		lltransmittal,
					lltasklist	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeTaskList ),
					lltranstask = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittalTask )
		
		List		docList = {}, emails_List, llusers = {}
		Record		r, recipient, currentName
		String		Instructions, docName, query, disciplineName, sender,
					taskName = "%1 (%2-%3-DDM)" //1 - trans name, 2 - discipline name, 3 - role
		String 		templateName = UNDEFINED
		Dynamic		status, transListData, transData, transList, res, val, user, docrec, docrec2, extData
		Boolean		find = false
					
		rtnVal.errMsg = ''
		rtnVal.ok = true
		
		transmittal = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, transmittalID )
		//get task info
		
		status = $KPOTransmittalExtension.TransUpdateUtils.GetTransmittalHeaderData(prgCtx,transmittalID)
		transHeaderData = status.transHeaderData

		lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType )
		
		status = lltransmittal.GetMetadata( transmittal )
		transData = status.Metadata

		status = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType ).GetTransmittalList(
					transmittal ) //TODO .fError

		transList = status.TransmittalList

		status = $LLIAPI.LLNodeSubsystem.GetItem( transList.pSubType ).GetMetadata( transList ) //TODO .fError

		transListData = status.Metadata

		status = lltransmittal.GetRecipients( transmittal, 9, undefined )

		sender = transListData.sender_address

		for r in status.recipients
			recipient = r
		end

		query = "select Name from DTree where DataID=%1"
		query = Str.Format(query, disciplineID)
			
		res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
		disciplineName = res[1].Name
		
		status = CAPI.Exec(prgCtx.fDBConnect.fConnection, "select Attr_SharedMail as SharedMail, Attr_RecordID from KPO_EDPM_DisciplineEngineers where Attr_Discipline = '" + disciplineName + "'")
		emails_List = {}
		if (isDefined(status[1].SharedMail))
			emails_List = List.SetAdd(emails_List,status[1].SharedMail)
		end//TODO if SharedMail is null
			
		//Audit info
		transAuditRec = assoc{ \
					"NodeID" : transmittal.pID, \
					"NodeName" : transmittal.pName, \
					"Discipline": disciplineName, \
					"From" : sender, \
					"Performer" : prgCtx.fUSession.fUserName, \ //TODO now admin, change to user who do update
					"Status": "successfully sent" \
				}
					
		transAuditRec.extendedData = Assoc.CreateAssoc()
		transAuditRec.extendedData.Role = role
		transAuditRec.extendedData.isActual = 1
		transAuditRec.extendedData.Event = 2 //edit
		transAuditRec.extendedData.Recipients = RecArray.Create( { 'DisciplineID', 'UserID' } )
		transAuditRec.extendedData.Docs = RecArray.Create( { 'DocID', 'RevisionID' } )
		
		for userID in users
			RecArray.AddRecord(transAuditRec.extendedData.Recipients, {disciplineID,userID})
			user = UAPI.GetUserByID(prgCtx.USession().fSession, userID)
			if IsError(user)
				//TODO
			end
			llusers = List.SetAdd(llusers, Assoc.FromRecord(user[1]))
			emails_List = {@emails_List,user[1].MailAddress}
		end
		
		Assoc discip = Assoc.CreateAssoc()
		discip.Attr_RecordID = status[1].Attr_RecordID
		discip.Discipline = disciplineName
		discip.llusers = llusers
		discip.recipientID = disciplineID
		discip.SharedMail = status[1].SharedMail
		
		transAuditRec.("To") = ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.'
		
		//docList
		List docNames = {}
		status = $KPOTransmittalExtension.Utils.getTransmittalDocuments( transmittal )
		if ( status.ok )
			for docName in Assoc.Keys( rec.data )
				for val in status.documents
					if (val.pORIGINALID == rec.data.(docName))
						query = "select d.* from DTree d " + \
								"where d.ParentID=(select p.DataID from DTree p " + \ 
								"where p.OwnerID = " + Str.ValueToString(val.pOriginalID) + " and p.ParentID = -" + Str.ValueToString(val.pOriginalID) + " " + \ 
								"and p.Major = " + Str.ValueToString(val.pMajor) + " and p.Minor =  " + Str.ValueToString(val.pMinor) + ")"
						res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
		
						RecArray.AddRecord(transAuditRec.extendedData.Docs,{rec.data.(docName),res[1].DataID})
						
						doc = Assoc.CreateAssoc()
						doc.Node = DAPI.GetNodeByID(prgCtx.DapiSess(), rec.data.(docName))
						doc.Name = docName 
						docList = {@docList, doc}
						docNames = {@docNames, docName}
						break
					end
				end
			end
		end
		
		if !( role == 'I')
			query = "select DataID from DTree where ParentID=%1 and SubType=204"
			query = Str.Format(query, transmittalID)
			
			res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
			
			switch role
				case 'A'
					templateName = 'TRMApprovalTaskUpdate'
					Instructions = 'List of documents pending your approval:%1%2'
				end
				case 'R'
					templateName = 'TRMReviewTaskUpdate'
					Instructions = 'List of documents pending your review:%1%2'
				end
				case 'F'
					templateName = 'TRMConsolidateTaskUpdate'
					Instructions = 'Documents for Comments Consolidation are following:%1%2'
				end
			end

			task = DAPI.GetNodeByID(prgCtx.DapiSess(),rec.TaskID)
			
			task.pStatus = $Inbox.InboxUtil.fStatusPending
			
			extData = task.pExtendedData
			
			extData.Instructions = Str.Format(Instructions, Str.CRLF, Str.Join(docNames, Str.CRLF))
			//task.pExtendedData.reviewDocs
			//delete docs
			for docrec in extData.reviewDocs
				find = false
				for docrec2 in docList
					if (docrec.Name == docrec2.Name)
						find = true
						break
					end
				end
				if !(find)
					extData.reviewDocs = List.SetRemove(extData.reviewDocs,docrec)
				end
			end
			
			//add docs
			for docrec2 in docList
				find = false
				for docrec in extData.reviewDocs
					if (docrec.Name == docrec2.Name)
						find = true
					end
				end
				if !(find)
					extData.reviewDocs = List.SetAdd(extData.reviewDocs,docrec2)
				end
			end
			
			task.pExtendedData = extData
			
			status = lltranstask.NodeUpdate(task)
			
			transAuditRec.extendedData.TaskID = task.pID
			
			//send message
			status = ._SendUpdateEmail(prgCtx,transmittal,transData,transListData,transHeaderData,emails_List,docList,task,templateName)
			
			if !(status.ok)
				rtnVal.ok = false
				rtnVal.errMsg = status.errMsg
				transAuditRec.Status = status.errMsg
			end
			//put to Audit
			$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
			//update old audit
			
			query = "UPDATE KPO_EDPM_Transmittal_Audit SET isActual=0 WHERE ID=%1"
			query = Str.Format(query, rec.AuditID)
			
			res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
			
		else
			//send message
			status = .SendEmailForInfo(prgCtx,transmittal,transData,transListData,transHeaderData,emails_List,docList,task,templateName)
			transAuditRec.extendedData.TaskID = 0
			//put to Audit
			$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
			//update old audit
		end
		
		return rtnVal
	end
	
	function Assoc RemoveTask( Object prgCtx, String role, Integer disciplineID, List users, Assoc rec, Integer transmittalID)
		
		Assoc		rtnVal, transRight, tasklistRight, createInfo, transAuditRec, doc, names, transHeaderData
		Integer		userID, j
		DAPINODE	transmittal, task = UNDEFINED
		Object		lltransmittal,
					lltasklist	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeTaskList ),
					lltranstask = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittalTask )
		
		List		docList = {}, emails_List, llusers = {}
		Record		r, recipient, currentName
		String		Instructions, docName, query, disciplineName, sender,
					taskName = "%1 (%2-%3-DDM)" //1 - trans name, 2 - discipline name, 3 - role
		String 		templateName = UNDEFINED
		Dynamic		status, transListData, transData, transList, res, val, user, docrec, docrec2, extData
		Boolean		find = false
					
		rtnVal.errMsg = ''
		rtnVal.ok = true
		
		transmittal = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, transmittalID )
		//get task info
		
		status = $KPOTransmittalExtension.TransUpdateUtils.GetTransmittalHeaderData(prgCtx,transmittalID)
		transHeaderData = status.transHeaderData

		lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType )
		
		status = lltransmittal.GetMetadata( transmittal )
		transData = status.Metadata

		status = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType ).GetTransmittalList(
					transmittal ) //TODO .fError

		transList = status.TransmittalList

		status = $LLIAPI.LLNodeSubsystem.GetItem( transList.pSubType ).GetMetadata( transList ) //TODO .fError

		transListData = status.Metadata

		status = lltransmittal.GetRecipients( transmittal, 9, undefined )

		sender = transListData.sender_address

		for r in status.recipients
			recipient = r
		end

		query = "select Name from DTree where DataID=%1"
		query = Str.Format(query, disciplineID)
			
		res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
		disciplineName = res[1].Name
		
		status = CAPI.Exec(prgCtx.fDBConnect.fConnection, "select Attr_SharedMail as SharedMail, Attr_RecordID from KPO_EDPM_DisciplineEngineers where Attr_Discipline = '" + disciplineName + "'")
		emails_List = {}
		if (isDefined(status[1].SharedMail))
			emails_List = List.SetAdd(emails_List,status[1].SharedMail)
		end//TODO if SharedMail is null
			
		//Audit info
		transAuditRec = assoc{ \
					"NodeID" : transmittal.pID, \
					"NodeName" : transmittal.pName, \
					"Discipline": disciplineName, \
					"From" : sender, \
					"Performer" : prgCtx.fUSession.fUserName, \ //TODO now admin, change to user who do update
					"Status": "successfully sent" \
				}
					
		transAuditRec.extendedData = Assoc.CreateAssoc()
		transAuditRec.extendedData.Role = role
		transAuditRec.extendedData.isActual = 0
		transAuditRec.extendedData.Event = 4 //edit
		/*transAuditRec.extendedData.Recipients = RecArray.Create( { 'DisciplineID', 'UserID' } )
		transAuditRec.extendedData.Docs = RecArray.Create( { 'DocID', 'RevisionID' } )*/
		
		for userID in users
			user = UAPI.GetUserByID(prgCtx.USession().fSession, userID)
			if IsError(user)
				//TODO
			end
			llusers = List.SetAdd(llusers, Assoc.FromRecord(user[1]))
			emails_List = {@emails_List,user[1].MailAddress}
		end
		
		Assoc discip = Assoc.CreateAssoc()
		discip.Attr_RecordID = status[1].Attr_RecordID
		discip.Discipline = disciplineName
		discip.llusers = llusers
		discip.recipientID = disciplineID
		discip.SharedMail = status[1].SharedMail
		
		transAuditRec.("To") = ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.'
		
		if !( role == 'I')
			query = "select DataID from DTree where ParentID=%1 and SubType=204"
			query = Str.Format(query, transmittalID)
			
			res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
			
			switch role
				case 'A'
					templateName = 'TRMApprovalTaskDelete'
				end
				case 'R'
					templateName = 'TRMReviewTaskDelete'
				end
				case 'F'
					templateName = 'TRMConsolidateTaskDelete'
				end
			end

			task = DAPI.GetNodeByID(prgCtx.DapiSess(),rec.TaskID)
			
			task.pStatus = $Inbox.InboxUtil.fStatusCancelled
			
			extData = task.pExtendedData
			//task.pExtendedData.reviewDocs
			//delete docs
			extData.reviewDocs = {}
			
			task.pExtendedData = extData
			
			status = lltranstask.NodeUpdate(task)
			
			transAuditRec.extendedData.TaskID = task.pID
			
			//send message
			status = ._SendUpdateEmail(prgCtx,transmittal,transData,transListData,transHeaderData,emails_List,docList,task,templateName)
			
			if !(status.ok)
				rtnVal.ok = false
				rtnVal.errMsg = status.errMsg
				transAuditRec.Status = status.errMsg
			end
			//put to Audit
			$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
			//update old audit
			
			query = "UPDATE KPO_EDPM_Transmittal_Audit SET isActual=0 WHERE ID=%1"
			query = Str.Format(query, rec.AuditID)
			
			res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
			
		else
			//send message
			
			transAuditRec.extendedData.TaskID = 0
			//put to Audit
			$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
			//update old audit
		end
		
		//permissions to transmittal and tasklist
		//TODO need an analysis that there are no another tasks
		
				
		return rtnVal
	end
	
	function Assoc _SendUpdateEmail( Object prgCtx, \
									DAPINODE transmittal, \
									Dynamic transData, \
									Dynamic transListData, \
									Assoc transHeaderData, \
									List emails_List, \
									List docList, \
									DAPINODE task = UNDEFINED, \
									String templateName = UNDEFINED )
		
		Assoc		rtnVal, sessionSMTP, template, emailresult, documentsFormData
		String		sender, subject, docsHTML, message, docName, docRevision, docTitle, projectName,
					supplierName, PONumber, CON, body, dictionaryTableName, currentPrimaryKey
		Dynamic		status
		Record		r
		Integer		j, descriptionID, CatID, projectNameAttrId, CONAttrId, PONumberAttrId, dictionaryValue, supplierNameAttrId
		DAPINODE	document
		Object		attrData
		List		cat
		
		CAPICONNECT	capiConn	= prgCtx.fDBConnect.fConnection	
		Assoc		config		= $LLAgent.Utils.ConfigLoad( capiConn, 100 )
		
		rtnVal.ok = TRUE
		rtnVal.errMsg = ""
		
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
				
		if( !sessionSMTP.ok )
			return assoc{"ok":false, "errMsg":Str.String(sessionSMTP)}
		end

		/*if ( transListData.use_sender == 1 )
			sender = transListData.sender_address
		else
			status = TRANSMITTAL::DeliveryMethod::EmailMethods._GetSender( prgCtx, transmittal )

			if !status.OK
				rtnVal.errMsg = "Could not get sender"
				rtnVal.ok = FALSE
				return rtnVal
			end

			sender = status.email
		end*/
		
		sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
		
		if ( isDefined(templateName) ) //for A,F,R
			status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = '" + templateName + "'")
			if IsNotError( status ) && Length ( status ) > 0
				template/*Review*/ = Assoc.FromRecord( status[1] )
			else
				rtnVal.errMsg = "Could not get Notification Template"
				rtnVal.ok = FALSE
				return rtnVal
			end
		end
		
		subject = Str.Replace(template.Subject, '%transmittalNumber%', transmittal.pName)
		
		emailresult = Assoc.CreateAssoc()
		
		if ( Length(docList) > 0)
		
		docsHTML = \
			'<table style="border-collapse:collapse" border=0 cellspacing=0 cellpadding=0>' + Str.CRLF + \
			'<tr>' + Str.CRLF + \
			'<td style="font-weight:bold;border:solid black 1.0pt;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Document Number</td>' +
			Str.CRLF +
			\
			'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Document Description</td>' +
			Str.CRLF +
			\
			'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">CON / PO Number</td>' +
			Str.CRLF +
			\
			'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Project</td>' +
			Str.CRLF +
			\
			'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Contractor / Vendor / Supplier</td>' +
			Str.CRLF +
			\
			'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Revision Number</td>' +
			Str.CRLF +
			\
			'</tr>' + Str.CRLF

		documentsFormData = $TRANSMITTAL.TransmittalManager.GetDocumentsFormData( prgCtx, transData, transListData )

		for r in documentsFormData.documentsData.Documents
			docName = r.Name
			docRevision = r.DisplayVersion
			for j = 1 to Length( r.FormData.Content.RootSet.Children )
				if r.FormData.Content.RootSet.Children[j].Name == 'Description'
					descriptionID = r.FormData.Content.RootSet.Children[j].ID
				end
			end

			docTitle = r.FormData.DataAssoc.Values[1].( descriptionID ).Values[1]

			for j = 1 to Length( docList )

				if docList[j].Name == docName

					projectName = ''
					supplierName = ''
					PONumber = ''
					CON = ''
					document = docList[j].Node
					CatID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID( prgCtx, document.pID );

					if IsDefined( CatID )

						attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( prgCtx, document.pID, document.pVersionNum )
						attrData.DBGet()

					end

					for cat in Assoc.Keys( attrData.fDefinitions )

						for j = 1 to Length( attrData.fDefinitions.( cat ).Children )

							if attrData.fDefinitions.( cat ).Children[j].DisplayName ==
									[TRANSMITTALEXTENSION_ATTRNAME.ProjectName]

								projectNameAttrId = attrData.fDefinitions.( cat ).Children[j].ID
								dictionaryTableName = attrData.fDefinitions.( cat ).Children[j].DictionaryTableName
								currentPrimaryKey = attrData.fDefinitions.( cat ).Children[j].CurrentPrimaryKey
								dictionaryValue = attrData.fData.( cat ).Values[1].( projectNameAttrId ).Values[1]
								status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(
											prgCtx,
											[TRANSMITTALEXTENSION_ATTRDICT.ProjectAtrDescription],
											dictionaryTableName,
											currentPrimaryKey,
											dictionaryValue )

								if status.ok

									projectName = status.value

								end

							end

							if attrData.fDefinitions.( cat ).Children[j].DisplayName ==
									[TRANSMITTALEXTENSION_ATTRNAME.SupplierName]

								supplierNameAttrId = attrData.fDefinitions.( cat ).Children[j].ID
								dictionaryTableName = attrData.fDefinitions.( cat ).Children[j].DictionaryTableName
								currentPrimaryKey = attrData.fDefinitions.( cat ).Children[j].CurrentPrimaryKey
								dictionaryValue = attrData.fData.( cat ).Values[1].( supplierNameAttrId ).Values[1]
								status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(
											prgCtx,
											[TRANSMITTALEXTENSION_ATTRDICT.SupplierAtrDescription],
											dictionaryTableName,
											currentPrimaryKey,
											dictionaryValue )

								if status.ok

									supplierName = status.value

								end

							end

							if attrData.fDefinitions.( cat ).Children[j].DisplayName ==
									 [TRANSMITTALEXTENSION_ATTRNAME.CON]

								CONAttrId = attrData.fDefinitions.( cat ).Children[j].ID
								CON = attrData.fData.( cat ).Values[1].( CONAttrId ).Values[1]

							end

							if attrData.fDefinitions.( cat ).Children[j].DisplayName ==
									 [TRANSMITTALEXTENSION_ATTRNAME.PONumber]

								PONumberAttrId = attrData.fDefinitions.( cat ).Children[j].ID
								dictionaryTableName = attrData.fDefinitions.( cat ).Children[j].DictionaryTableName
								currentPrimaryKey = attrData.fDefinitions.( cat ).Children[j].CurrentPrimaryKey
								dictionaryValue = attrData.fData.( cat ).Values[1].( PONumberAttrId ).Values[1]
								status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(
											prgCtx,
											[TRANSMITTALEXTENSION_ATTRDICT.PONumberAttrCode],
											dictionaryTableName,
											currentPrimaryKey,
											dictionaryValue )

								if status.ok

									PONumber = status.value

								end

							end

						end

					end

					docsHTML += \
						'<tr>' + Str.CRLF + \
						'<td style="border:solid black 1.0pt;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + ( IsDefined( docName ) ? docName : ' ' ) + '</td>' + Str.CRLF + \
						'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + ( IsDefined( docTitle ) ? docTitle : ' ' ) + '</td>' + Str.CRLF + \
						'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + ( IsDefined( CON ) && CON != '' ? ( CON + ' / ' ) : '' ) + ( IsDefined( PONumber ) ? PONumber : ' ' ) + '</td>' + Str.CRLF + \
						'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + ( IsDefined( projectName ) ? projectName : ' ' ) + '</td>' + Str.CRLF + \
						'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + ( IsDefined( supplierName ) ? supplierName : ' ' ) + '</td>' + Str.CRLF + \
						'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + ( IsDefined( docRevision ) ? docRevision : ' ' ) + '</td>' + Str.CRLF + \
						'</tr>' + Str.CRLF

					break

				end

			end

		end

		docsHTML += '</table>'

		body = Str.Replace( template.Message, '%transmittalNumber%', transmittal.pName )
		body = Str.Replace(
						body,
						'%taskLink%',
						Str.Format( '<a href="%1?func=ll&objId=%2&objAction=BrowseTask">%3</a>', config.URL, task.pID, task.pName ) )
		body = Str.Replace( body, '%documents%', docsHTML )

		else
			body = Str.Replace( template.Message, '%transmittalNumber%', transmittal.pName )
		end
		subject += ' (' + transHeaderData.PON + ', ' + transHeaderData.ProjectNameAtt + ')'// + IssueReason + ')' 
		message = body
		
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

		if !( IsFeature( emailresult, 'OK' ) && emailresult.OK )
			rtnVal.errMsg = emailresult.errmsg
			rtnVal.ok = FALSE
		end
		
		return rtnVal
	end
	
	function List _GetChildrenDocumentsList(Object prgCtx, Integer compoundID)
		
		List 		IDs = {}
		Object		dbConnect = prgCtx.fDbConnect
		CAPICONNECT	LLConnect = dbConnect.fConnection
		Dynamic		dbResults, item
		
		String 		query = "select t.DataID from DTreeAncestors t " + \
							"inner join DTreeCore c on c.DataID = t.DataID and c.Deleted = 0 " + \
							"where t.AncestorID = %1 and t.DataID <> %1 and t.DataID > 0 " + \
							"and c.OwnerID = -2000 and c.SubType = 144"
		
		query = Str.format( query, compoundID )
		dbResults = CAPI.Exec( LLConnect, query )
		
		if ( IsNotError( dbResults ) && Length( dbResults ) > 0 )
			for item in dbResults
				IDs = {@IDs, item.DataID}
			end
		end
		
		return IDs
		
	end
	
	function Assoc _UpdateDocNodeRights(Dynamic rec, DAPINODE node)
		
		Assoc	rtnVal
		Dynamic	status
		
		rtnVal.ok = TRUE

		status = $LLIAPI.LLNode.NodeRightsUpdate( node, rec.removeRights )

		if !( status.ok )

			rtnVal.ok = FALSE

			return rtnVal

		end

		status = $LLIAPI.LLNode.NodeRightsUpdate( node, rec.addRights )

		if !( status.ok )

			rtnVal.ok = FALSE

			return rtnVal

		end
		
		return rtnVal
	end	
	
	function String _Test()
		
		Integer 	transmittalID = 8485519
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		DAPINODE 	transmittal, docOriginal
		Object		lltransmittal
		Dynamic		transList, status
		Assoc		compoundCurrentRightsAssoc = Assoc.CreateAssoc()
		
		transmittal = DAPI.GetNodeByID( prgCtx.DapiSess(), transmittalID )
		
		lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType )
		
		status = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType ).GetTransmittalList( transmittal ) //TODO .fError
		
		transList = status.TransmittalList
		
		status = $LLIAPI.LLNodeSubsystem.GetItem( transList.pSubType ).GetMetadata( transList )
		
		Dynamic transListData = status.Metadata
		
		status = lltransmittal.GetMetadata( transmittal )

		Dynamic transData = status.Metadata
		
		Integer i
		List docs
		Assoc doc
		Object		llcompound	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeCompoundDoc )
		Object		lldocument	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeDocument )
		
		status = lltransmittal.GetDocuments(transmittal)
		
		for i = 1 to Length(status.Documents)
			docOriginal = DAPI.GetNodeByID(prgCtx.DapiSess(), status.Documents[i].pORIGINALID)
			doc = Assoc.CreateAssoc()
			doc.Node = docOriginal
			compoundCurrentRightsAssoc.(doc.Node.pID) = llcompound.NodeRightsGet( doc.Node )
			docs = List.SetAdd(docs, doc)
		end
		
		List rights = {}
		Assoc right = Assoc.CreateAssoc()
		right.Type = $LLIAPI.UpdateRightRemove
		right.RightID = 7427358
		right.PermType = DAPI.PERMTYPE_ACL
		
		rights = {@rights, right}
		
		right = Assoc.CreateAssoc()
		right.Type = $LLIAPI.UpdateRightAddReplace
		right.RightID = 7427358
		right.PermType = DAPI.PERMTYPE_ACL
		right.Permissions = ( $PSee | $PSeeContents )
		
		rights = {@rights, right}
		
		for doc in docs
			$LLIAPI.LLNode.NodeRightsUpdate(doc.Node, rights)
		end	
		
		Integer taskID = 8601036
		
		/*String textSQL = "select * from DTree where DataID=" + Str.ValueToString(taskID)*/
		Dynamic resultSQL, dataTask
		Object		dbConnect = prgCtx.fDBConnect
		DAPINODE taskNode
		
		status = DAPI.GetNodeByID(prgCtx.fDsession.fSession, taskId) 
		
		/*resultSQL = CAPI.Exec(dbConnect.fConnection,textSQL)
		
		dataTask = Str.StringToValue(resultSQL[1].ExtendedData)*/
		
		Object lltranstask = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittalTask )
		
		//Assoc dataDocs = 
		
		return ""
	end
	
	public function  additionalCheckTask (Object prgCtx, String role,  Integer DiscID, Integer transID)
		
		// DAY 16.04.2023
		//Checking  whether the required task was deleted earlier through the synchronization functionality with DDM
		Assoc 		res
		Object		dbConnect = prgCtx.fDbConnect
		CAPICONNECT	LLConnect = dbConnect.fConnection
		Dynamic		dbResults, item
		
		String 		query
		
		query = "select distinct(a.TaskID) from KPO_EDPM_Transmittal_Audit a" + \
					" where a.NodeID = %1 " + \  
					" and a.RoleCode = '%2' " + \
					" and a.Discipline = (select Name from DTree where DataID= %3)"
		query = Str.Format(query, transID, role,DiscID)
		dbResults = CAPI.Exec(LLConnect, query)

		return dbResults
		
	end
	
	function Assoc SendEmailForInfo ( Object prgCtx, \
									DAPINODE transmittal, \
									Dynamic transData, \
									Dynamic transListData, \
									Assoc transHeaderData, \
									List emails_List, \
									List docList, \
									DAPINODE task = UNDEFINED, \
									String templateName = UNDEFINED )
		
		Assoc		rtnVal, sessionSMTP, email_body, placeholderData
		String		sender, subject,  message
		String		footer = "", ackSection = "", header = ""
		Dynamic		status, doc, emailresult
		DAPINODE	transmittalListNode
		RecArray 	attachments
		
		CAPICONNECT	capiConn	= prgCtx.fDBConnect.fConnection	
		Assoc		config		= $LLAgent.Utils.ConfigLoad( capiConn, 100 )
		
		rtnVal.ok = TRUE
		rtnVal.errMsg = ""
		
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
		
		transmittalListNode = DAPI.GetNodeByID( prgCtx.DapiSess(), transmittal.pID )		

		/*if ( transListData.use_sender == 1 )
			sender = transListData.sender_address
		else
			status = TRANSMITTAL::DeliveryMethod::EmailMethods._GetSender( prgCtx, transmittal )

			if !status.OK
				rtnVal.errMsg = "Could not get sender"
				rtnVal.ok = FALSE
				return rtnVal
			end

			sender = status.email
		end*/
		sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
		
		status = TRANSMITTAL::DeliveryMethod::EmailMethods::EmailCoverSheet._AddAttachments( transmittal )
		if ( status.OK )
			attachments = status.Attachments
			
			subject = Str.Format('Transmittal %1 Sent for Information', transmittal.pNAME)
			subject += ' (' + transHeaderData.PON + ', ' + transHeaderData.ProjectNameAtt + ')'
			
			placeholderData.prgCtx = prgCtx
			placeholderData.transData = transData
			placeholderData.transListData = transListData
			placeholderData.transmittalName = transmittal.pName
			placeholderData.transmittalProject = transHeaderData.ProjectNameAtt
			
			String html = "<br> "
			if ( transListData.document_links == 1 )
				for doc in docList
					string test1 = config.URL
					string test2 = Str.ValueToString(doc.Node.pID)
					string test3 = doc.Name
		
					
					html += "<a href='"+config.URL+"?func=ll&objId="+Str.ValueToString(doc.Node.pID)+"&objAction=browse'>"+doc.Name+"</a>"
					html += "<br> "
				end
			end
			message = TRANSMITTAL::DeliveryMethod::EmailMethods._GetMessage(transmittal)
			header 	= $Transmittal.EmailUtils.GetHeader(prgCtx,transmittalListNode.pID,transmittal.pID,placeholderData,TRUE)
			footer 	= "Note: This e-mail an system generated email, please, do not reply to this email. "
			
			//TEM add DCC footer 04/01/2024
			status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMDCCFooter'")
			if IsNotError(status) && Length (status) > 0
				Assoc templateDCCFooter = Assoc.FromRecord(status[1])
				footer = footer + "<div>" + templateDCCFooter.Message + "</div>"
			end
			
			email_body = TRANSMITTAL::DeliveryMethod::EmailMethods._GetBody(header, message, html, ackSection, footer)
			
			if Length( emails_List ) > 0										
				emailresult = KERNEL::MailUtils.SendMail(
											prgCtx,
											sessionSMTP.mailSession,
											emails_List,
											sender,
											subject,
											email_body.message,
											"",
											email_body.bodyFileMime,
											attachments )										
			end	
			
		end

		return rtnVal
	end
end
