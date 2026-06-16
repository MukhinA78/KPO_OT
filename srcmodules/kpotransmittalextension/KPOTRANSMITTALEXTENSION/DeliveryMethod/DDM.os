package KPOTRANSMITTALEXTENSION::DeliveryMethod

public object DDM inherits TRANSMITTAL::DeliveryMethod

	override	Boolean	fEnabled = true
	override	Integer	fKey = 9
	override	String	fName = 'DDM Tasks'
	override	Boolean	fResendAllowed = false
	
	override script Send
		function Assoc Send( \
			DAPINODE	transmittal, \
			Dynamic 	transData,\
			Dynamic 	nodeRights,\
			DAPINODE	transmittalListNode,\
			Dynamic		transListData,\
			List		recipientFilter	= UNDEFINED, \
			Integer		cacheId = 0 )
			
			String		errMsg, uuid, fmpath, PO, ProjectNameAtt, query,
						supplierName, Supplier, PONumber, CON, currentPrimaryKey, dictionaryTableName, projectName,
						subjectApprove, bodyApprove, subjectConsolidate, bodyConsolidate, docName, docRevision, 
						docTitle, subjectReview, bodyReview, sender, PON = '', IssueReason = '',
						message, subject, docsHTML, BookForTitle
			Object		prgCtx, dapiCtx
			DAPINODE	tasklist, tasklistvol, task, docOriginal, csvNode, document
			DAPIVERSION	csvVers
			List		taskChangeList, rightsList, transChangeList, docs, l, DDM, dictDisciplines, logins,
						infoRecipients = {}, reviewRecipients = {}, approvalRecipients = {}, consolidateRecipients = {},
						infoDocs, reviewDocs, approvalDocs, consolidateDocs, emails_list, cat
						
			Assoc		rtnval, createInfo, right, change, names, doc, events, discip,
						settings, placeholderData, templateConsolidate,transAuditRec,
						info, review, approval, consolidate, sessionSMTP,
						documentsFormData, templateApprove, templateReview, emailresult, transmittalDocuments
			Integer		tasklistID, i, j, index, k, row,
						POID = 0, ProjectNameID = 0, DDMAttrID = 0, DDMAttr,
						idxDiscipLast,
						PONumberAttrId, dictionaryValue, IssuedID, projectNameAttrId, supplierNameAttrId, SupplierID, 
						CONAttrId, descriptionID, CatID, CatIDforTitle
			RecArray	user
			Record		currentName, discipline, r, recipient
			Dynamic		tasklistRights, status, trldata, res, ProjectID, valExt, valTransDoc
			Boolean		found, ok = true, isFind
			Object		lltasklist	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeTaskList ), \
						lltranstask = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittalTask ), //$TypeTransmittalTask
						lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem( transmittal.pSubType ),
						fileReader, attrData
			Object		llcompound	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeCompoundDoc )
			Object		lldocument	= $LLIAPI.LLNodeSubsystem.GetItem( $TypeDocument )

			Assoc compoundCurrentRightsAssoc = Assoc{}
			Assoc compoundNewRightsAssoc = Assoc{}
			
			status = $LLIAPI.NodeUtil.FindDapiCtx( transmittal )
			if ( !status.OK )
				
				return .returnRes( prgCtx, status, cacheId, assoc{}, events )
			end
			
			dapiCtx = status.DapiCtx
			prgCtx = dapiCtx.fPrgCtx
			
			Dynamic settingsEDPM = $KPOTRANSMITTALEXTENSION.Utils.getSettings(prgCtx)
			if !( settingsEDPM )
				
				return .returnRes( prgCtx, status, cacheId, assoc{}, events )
			end
			
			Dynamic cacheResult = $LLIAPI.CacheUtil.Load( prgCtx, cacheId )
			
			if cacheResult.ok and IsDefined(cacheResult.ObjectValue) AND IsFeature(cacheResult.ObjectValue, 'Events')
				events = cacheResult.ObjectValue.Events
			end
			
			Assoc headerData = $TRANSMITTAL.TransmittalManager.GetHeaderFormData(prgCtx, transmittal, transData, transListData)	
			
			if !headerData.ok
				return .returnRes( prgCtx, headerData, cacheId, cacheResult, events )
			end
			
			status = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
			if ( isError( status ) || isUnDefined( status ) ) 
				return .returnRes(	prgCtx, 
									assoc{	"ok":false, "errMsg":"Could not get settings from Administration Panel" }, 
									cacheId, cacheResult, events )
			end
			
			settings = status
			
			Integer idxDoc = settings.DDMDocColumn,
					idxDiscipFirst = settings.DDMDisciplineFirstColumn,
					idxHeaderRow = settings.DDMDisciplineRow
			CAPICONNECT	capiConn	= prgCtx.fDBConnect.fConnection	// capi connection variable
			Assoc		config		= $LLAgent.Utils.ConfigLoad( capiConn, 100 )
			
			for i = 1 to Length(headerData.headerData.FormData.Content.RootSet.Children)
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
			
			if DDMAttrID == 0
				return .returnRes(	prgCtx, 
									assoc{ "ok":false, "errMsg":"Could not find DDM atribute in Transmittal Data" },
									cacheId, cacheResult, events )
			end
			
			DDMAttr = headerData.headerData.FormData.DataAssoc.Values[1].( DDMAttrID ).Values[1]
			
			if IsUndefined(DDMAttr)
				return .returnRes(	prgCtx, 
									assoc{ "ok":false, "errMsg":"DDM is not specified in Transmittal Header Form" },
									cacheId, cacheResult, events )
			end
			
			if POID == 0
				return .returnRes(	prgCtx, 
									assoc{ "ok":false, "errMsg":"Could not find PO atribute in Transmittal Data" },
									cacheId, cacheResult, events )
			end
			
			PO = headerData.headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
			PON = headerData.headerData.FormData.DataAssoc.Values[1].(POID).Values[1]
			
			if ProjectNameID == 0
				
				return .returnRes(	prgCtx, 
									assoc{ "ok":false, "errMsg":"Could not find Project Name atribute in Transmittal Data" },
									cacheId, cacheResult, events )
			end
			
			ProjectNameAtt = headerData.headerData.FormData.DataAssoc.Values[1].(ProjectNameID).Values[1]
			query = Str.Format("select p.Attr_RecordID from KPO_EDPM_ProjectNames p where p.Attr_Description = '%1'", ProjectNameAtt)
			res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)
			
			if Length(res) >0
				ProjectID = res[1].Attr_RecordID
			end
			
			if IssuedID == 0
				return .returnRes(	prgCtx, 
									assoc{ "ok":false, "errMsg":"Could not find Issue Reason atribute in Transmittal Data" },
									cacheId, cacheResult, events )
			end
			
			IssueReason = headerData.headerData.FormData.DataAssoc.Values[1].(IssuedID).Values[1]
			
			if SupplierID == 0
				return .returnRes(	prgCtx, 
									assoc{ "ok":false, "errMsg":"Could not find From atribute in Transmittal Data" },
									cacheId, cacheResult, events )
			end
			
			Supplier = headerData.headerData.FormData.DataAssoc.Values[1].(SupplierID).Values[1]
			
			//start TEM 31/03/2023 get transmittal documents (for extended audit)
			status = $KPOTransmittalExtension.Utils.getTransmittalDocuments( transmittal )
			if ( status.ok )
				transmittalDocuments.documents = RecArray.Create({'pORIGINALID','extID'})

				for valExt in status.documents
					query = "select d.* from DTree d " + \
						"where d.ParentID=(select p.DataID from DTree p " + \ 
						"where p.OwnerID = " + Str.ValueToString(valExt.pOriginalID) + " and p.ParentID = -" + Str.ValueToString(valExt.pOriginalID) + " " + \ 
						"and p.Major = " + Str.ValueToString(valExt.pMajor) + " and p.Minor =  " + Str.ValueToString(valExt.pMinor) + ")"
					res = CAPI.Exec(prgCtx.fDBConnect.fConnection,query)

					RecArray.AddRecord(transmittalDocuments.documents,{valExt.pOriginalID,res[1].DataID})	
				end
			end
			//end TEM 31/03/2023 get transmittal documents
			
			csvNode = DAPI.GetNodeByID(dapiCtx.fSession, DDMAttr)
			if isError(csvNode)
				status = prgCtx.DSession().checkError( csvNode )
				return .returnRes(	prgCtx,
									assoc{ "ok":false, "errMsg":.getErrorAsString( status ) },
									cacheId, cacheResult, events )
			end
			
			//download csv
			csvVers = DAPI.GetVersion(csvNode, DAPI.VERSION_GET_CURRENT)
			if isError(csvVers)
				status = prgCtx.DSession().checkError(csvVers)
				return .returnRes(	prgCtx,
									assoc{ "ok":false, "errMsg":.getErrorAsString( status ) },
									cacheId, cacheResult, events )
			end
			
			uuid = KPOEXCELUTILS::Root::Utils.newUUID()
			fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
			status = DAPI.FetchVersion(csvVers, fmpath)
			if isError(status)
				status = prgCtx.DSession().checkError(csvVers)
				return .returnRes(	prgCtx,
									assoc{ "ok":false, "errMsg":.getErrorAsString( status ) },
									cacheId, cacheResult, events )
			end
			
			//read excel
			fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
			status = fileReader.openFile(fmpath)
			if !status.ok
				OS.Delete(fileReader)
				File.Delete(File.StringToFile(fmpath))
				return .returnRes(	prgCtx,
									status,
									cacheId, cacheResult, events )
			end
			
			status = fileReader.readNextRow()
			if !status.ok
				return .returnRes(	prgCtx,
									status,
									cacheId, cacheResult, events )
			end
			if isUndefined(status.row)
				fileReader.closeFile()
				OS.Delete(fileReader)
				File.Delete(File.StringToFile(fmpath))
				return .returnRes(	prgCtx,
									assoc{ "ok":false, "errMsg":"Empty File" },
									cacheId, cacheResult, events )
			end
			
			//read column names
			l = status.row
			DDM = List.SetAdd( DDM, l )
			
			//read colums data
			status = fileReader.readNextRow()
			if !status.ok
				fileReader.closeFile()
				OS.Delete(fileReader)
				File.Delete(File.StringToFile(fmpath))
				return .returnRes(	prgCtx,
									status,
									cacheId, cacheResult, events )
			end
			
			while isDefined(status.row)
				
				l = status.row
				l = List.SetAdd(l, row)
				DDM = List.SetAdd(DDM, l)
				
				row += 1
				status = fileReader.readNextRow()
				
				if !status.ok
					fileReader.closeFile()
					OS.Delete(fileReader)
					break
				end
			end //end of column reading
			
			if( !status.ok )
				return .returnRes(	prgCtx,
									status,
									cacheId, cacheResult, events )
			end
			
			fileReader.closeFile()
			OS.Delete(fileReader)
			File.Delete(File.StringToFile( fmpath ) )
			
			//check documents
			status = lltransmittal.GetDocuments(transmittal)
			if !status.ok
				return .returnRes(	prgCtx,
									status,
									cacheId, cacheResult, events )
			end
			ok = true
			for i = 1 to Length(status.Documents)
				docOriginal = DAPI.GetNodeByID(dapiCtx.fSession, status.Documents[i].pORIGINALID)
				if isError(docOriginal)
					ok = false
					status = prgCtx.DSession().checkError(docOriginal)
					status.errMsg = .getErrorAsString(status)
					status.ok = ok
					rtnval = status
					break
				end
				CatIDforTitle = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID(prgCtx, docOriginal.pID);
				
				
				if CatIDforTitle == settingsEDPM.EDPM_KPONumberingID && isDefined(settingsEDPM.EDPM_KPONumberingID)
					attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( prgCtx, docOriginal.pID, docOriginal.pVersionNum )
					attrData.DBGet();
					dynamic  catTemp
					for catTemp in Assoc.Keys(attrData.fData)
						if CatIDforTitle in catTemp
							if isDefined(settingsEDPM.BookNumID) && settingsEDPM.BookNumID != ''
								if isDefined(attrData.fData.(catTemp).values[1].(settingsEDPM.BookNumID).values[1])
									bookForTitle = attrData.fData.(catTemp).values[1].(settingsEDPM.BookNumID).values[1]
								end
							end
						end
					end
					
				end
								
				doc = Assoc.CreateAssoc()
				doc.Name = docOriginal.pName
				doc.Node = docOriginal
				doc.genNode = status.Documents[i] //TEM 06/04/2023 added for changing info notifications	 
				doc.hasRecipients = false //TEM 09/04/2023 added for checking that recipients for document exist
				index = 0
				for j = idxHeaderRow + 1 to Length(DDM)
					
					string checkName  = DDM[j][idxDoc]
					if (checkName == docOriginal.pName)
						index = j
						break
					end
				end
				if (index != 0)
					doc.index = index
					docs = List.SetAdd(docs, doc)
					compoundCurrentRightsAssoc.(doc.Node.pID) = llcompound.NodeRightsGet( doc.Node )
				else
					ok = false
					rtnval.ok = ok
					rtnval.errMsg = Str.Format('Document %1 missing in DDM', docOriginal.pName)
					break
				end
			end
			
			if (!ok)
				return .returnRes(	prgCtx,
									rtnval,
									cacheId, cacheResult, events )
			end
////START WORK WITH DOSCIPLINE////			
			//get disciplines from dictionary
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, 'select Attr_RecordID, Attr_Discipline as Discipline, Attr_SharedMail as SharedMail from KPO_EDPM_DisciplineEngineers')
			if IsError( status ) || Length( status ) < 1
				return .returnRes(	prgCtx,
									assoc{"ok":false, "errMsg": "No Disciplines Data in Dictionary"},
									cacheId, cacheResult, events )
			end
			
			for discipline in status
				discip = Assoc.FromRecord(discipline)
				dictDisciplines = List.SetAdd( dictDisciplines, discip )
			end
			
			//prepare distribution lists
			idxDiscipLast = idxDiscipFirst
			while IsDefined(DDM[idxHeaderRow][idxDiscipLast])
				idxDiscipLast += 1
			end
			
			idxDiscipLast -= 1
			if IntegerType == Type(DDM[idxHeaderRow][idxDiscipLast])
				idxDiscipLast -= 1
			end
			
			for i = idxDiscipFirst to idxDiscipLast
				infoDocs = {}
				reviewDocs = {}
				approvalDocs = {}
				consolidateDocs = {}
				for j = 1 to Length(docs)
					switch DDM[docs[j].index][i]
						case 'I'
							infoDocs = List.SetAdd(infoDocs, docs[j])
							docs[j].hasRecipients = true //TEM 09/04/2023 added for checking that recipients for document exist
						end
						case 'A'
							approvalDocs = List.SetAdd( approvalDocs, docs[j] )
							docs[j].hasRecipients = true //TEM 09/04/2023 added for checking that recipients for document exist
						end
						case 'R'
							reviewDocs = List.SetAdd( reviewDocs, docs[j] )
							docs[j].hasRecipients = true //TEM 09/04/2023 added for checking that recipients for document exist
						end
						case 'F'
							consolidateDocs = List.SetAdd( consolidateDocs, docs[j] )
							docs[j].hasRecipients = true //TEM 09/04/2023 added for checking that recipients for document exist
						end
						default
						end
					end
				end
				isFind = FALSE
				//TODO TEM update sql table for storing users ID and edit/delete this code
				for j = 1 to Length(dictDisciplines)
					discip = dictDisciplines[j]
					if (discip.Discipline == DDM[idxHeaderRow][i])
						isFind = TRUE
						discip.llusers = {}
						query = Str.Format("Select * from KPO_EDPM_DisciplinesForProjects dp where dp.disciplineID = %1 and dp.projectID = %2",
																			discip.Attr_RecordID, ProjectID)
						res =  CAPI.Exec(prgCtx.fDBConnect.fConnection,query);
						if Length(res)>0
						//logins = Str.Elements( discip.EngineerLogins, ';' )
							for k = 1 to Length(res)
								user = UAPI.GetUser(prgCtx.USession().fSession, res[k].userLogin)
								if IsError(user)
									return .returnRes(	prgCtx,
										assoc{"ok":false, "errMsg": Str.Format( 'Could not get user "%1" data', logins[ k ] ) },
										cacheId, cacheResult, events )
								end
								discip.llusers = List.SetAdd(discip.llusers, Assoc.FromRecord(user[1]))
							end
						end
						if (!ok)
							break 
						end
 						status = $RECIPIENTS.Utils.GetContactIDFromName(prgCtx, discip.Discipline) // get task recipient id
						if !status.ok
							return .returnRes(	prgCtx,
									status,
									cacheId, cacheResult, events )
						end
						discip.recipientID = status.dataID
						break
					end
				end
				if (!ok)
					break
				end
				if (!isFind && (Length(infoDocs) > 0 || Length(approvalDocs) > 0 || Length(reviewDocs) > 0 || Length(consolidateDocs) > 0))
					return .returnRes(	prgCtx,
									assoc{"ok":false, "errMsg": Str.Format( 'Discipline "%1" does not match dictionary', DDM[ idxHeaderRow ][ i ] ) },
									cacheId, cacheResult, events )
				else
					if Length( infoDocs ) > 0
						info = Assoc.CreateAssoc()
						info.Discipline = discip
						info.Docs = infoDocs
						infoRecipients = List.SetAdd(infoRecipients, info)
					end
					if Length( approvalDocs ) > 0
						approval = Assoc.CreateAssoc()
						approval.Discipline = discip
						approval.Docs = approvalDocs
						approvalRecipients = List.SetAdd(approvalRecipients, approval)
					end
					if Length( reviewDocs ) > 0
						review = Assoc.CreateAssoc()
						review.Discipline = discip
						review.Docs = reviewDocs
						reviewRecipients = List.SetAdd(reviewRecipients, review)
					end
					if Length( consolidateDocs ) > 0
						consolidate = Assoc.CreateAssoc()
						consolidate.Discipline = discip
						consolidate.Docs = consolidateDocs
						consolidateRecipients = List.SetAdd(consolidateRecipients, consolidate)
					end
				end
			end
			
			//TEM 09/04/2023 start - added for checking that recipients for document exist
			for doc in docs
				if !( doc.hasRecipients )
					return .returnRes(	prgCtx,
					assoc{"ok":false, "errMsg": Str.Format( 'Document "%1" does not have recipients', doc.Name ) },
					cacheId, cacheResult, events )
				end
			end
			//TEM 09/04/2023 end - added for checking that recipients for document exist
			
			status = lltransmittal.GetRecipients( transmittal, .fKey, recipientFilter )
			if ( !status.ok )
				
				return .returnRes(	prgCtx,
									status,
									cacheId, cacheResult, events )
			end
			
			for r in status.recipients
				recipient = r
			end
			
			///////
			// Create transmittal task list in transmittal, or load
			// an existing one.
			/////////////////////////////////////////////////////////////////
			for currentName in transmittal.pMultilingual
				if (BookForTitle) && BookForTitle != ''
					currentName.Name = currentName.Name+"_"+ ProjectNameAtt+" ( "+BookForTitle +" )"
				else
					currentName.Name = currentName.Name+"_"+ ProjectNameAtt
				end
				names.( currentName.LanguageCode ) = Str.Format( [TRANSMITTAL_HTMLLABEL._TaskList], currentName.Name )
			end
			
			//TODO TEM resend of DDM transmittal does not work, goes to line "else status = lltasklist.NodeAlloc( transmittal, names )"
			status = $LLIAPI.NodeUtil.ListNodes( prgCtx, "ParentID=:A1 AND SubType=:A2", { transmittal.pID, $TypeTaskList } )
			if ( !status.ok )
				._MajorSendFailure( prgCtx, transmittal, status.ErrMsg )
				return .returnRes(	prgCtx,
									status,
									cacheId, cacheResult, events )
			elseif ( Length( status.Contents ) > 0 )
				
				tasklistID = status.Contents[ 1 ].DataID
				status = DAPI.GetNodeByID( dapiCtx.fSession, tasklistID )
				if ( IsError( status ) )
					._MajorSendFailure( prgCtx, transmittal, [TRANSMITTAL_ERRMSG.CouldNotLoadTransmittalTaskList] )
					RecArray.AddRecord(events.DDMTasks, {.fKey, Date.Now(), [TRANSMITTAL_HTMLLABEL.CouldNotLoadTransmittalTaskList]})
					return .returnRes(	prgCtx,
									assoc{"ok":false, "errMsg": [TRANSMITTAL_HTMLLABEL.CouldNotLoadTransmittalTaskList] },
									cacheId, cacheResult, events )
				else
					tasklist = status
					tasklistRights = lltasklist.NodeRightsGet( tasklist )
				end
			else
				
				status = lltasklist.NodeAlloc( transmittal, names )
				if ( !status.OK )
					._MajorSendFailure( prgCtx, transmittal, status.ErrMsg )
					return .returnRes(	prgCtx,
									status,
									cacheId, cacheResult, events )
				end
				
				tasklist = status.node
				status = lltasklist.NodeCreate( tasklist, transmittal )
				tasklistRights = lltasklist.NodeRightsGet( tasklist )
				if ( !status.OK )
					._MajorSendFailure( prgCtx, transmittal, status.ErrMsg )
					return .returnRes(	prgCtx,
									status,
									cacheId, cacheResult, events )
				end
			end
			
			RecArray.AddRecord( events.DDMTasks, { .fKey, Date.Now(), [TRANSMITTAL_HTMLLABEL.TransmittalTaskListLoaded] } )
			
			/////////////////////////////////////////////////////////////////
			// Get the task list volume node
			/////////////////////////////////////////////////////////////////
			
			status = lltasklist.NodeAssociatedVolumeGet( tasklist )
			if ( !status.OK )
				._MajorSendFailure( prgCtx, transmittal, status.ErrMsg )
				return .returnRes(	prgCtx,
								status,
								cacheId, cacheResult, events )
			end
			
			tasklistvol = status.Volume
			
			RecArray.AddRecord(events.DDMTasks, {.fKey, Date.Now(), [TRANSMITTAL_HTMLLABEL.AddingTaskforRecipients] } )
			
			/////////////////////////////////////////////////////////////////
			// For each reviever add a task
			/////////////////////////////////////////////////////////////////
			
			createInfo.request					= Assoc.CreateAssoc()
			createInfo.request.Priority			= transListData.task_priority
			createInfo.request.DateDue			= transData.due_date
			createInfo.request.Status			= $Inbox.InboxUtil.fStatusPending
			createInfo.request.TransmittalID	= transmittal.pID // link the task to a transmittal
			createInfo.request.FolderID			= transData.doc_folder_id // link the task to the folder with generations
			createInfo.request.Comments			= transData.comments
			
			//Reviwer Tasks
			for i = 1 to Length( reviewRecipients )
				//need some check if user exists for Disciplne if clarification shows that DDM may have no users
				rightsList = nodeRights
				for j = 1 to Length(reviewRecipients[i].Discipline.llusers)
					found = FALSE
					for right in rightsList
						if ( right.RightID == reviewRecipients[i].Discipline.llusers[j].ID )
							change = Assoc.CreateAssoc()
							change.Type = $LLIAPI.UpdateRightReplace
							change.PermType = right.PermType
							change.RightID = reviewRecipients[i].Discipline.llusers[j].ID
							change.Permissions = right.Permissions | $PSee | $PSeeContents| $PModify
							transChangeList = { @transChangeList, change }
							found = TRUE
							break
						end
					end
					
					if ( !found )
						change = Assoc.CreateAssoc()
						change.Type = $LLIAPI.UpdateRightAdd
						change.PermType = DAPI.PERMTYPE_ACL
						change.RightID = reviewRecipients[i].Discipline.llusers[j].ID
						change.Permissions = $PSee | $PSeeContents| $PModify //TODO TEM Approvers don't have $PModify right 
						transChangeList = { @transChangeList, change }
					end
				end 
				
				// set up compound permissions ----------------
				._fillNewRigtsAssoc(reviewRecipients[i].Docs, reviewRecipients[i].Discipline.llusers, compoundCurrentRightsAssoc, compoundNewRightsAssoc, 
				($PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PAddMajorVersion | $PDeleteVersions | $PCheckout | 
				$Brava.PDownload | $Brava.PPrint | $Brava.PMarkup | $Brava.PReview | $Brava.PStampAuthor))
				// --------------------------------------------
				
				if ( !tasklistRights.OK )
					
					._MinorSendFailure( prgCtx, transmittal, recipient.recipient_id, status.ErrMsg )
					return .returnRes(	prgCtx,
									tasklistRights,
									cacheId, cacheResult, events )
				end
					
				rightsList = tasklistRights.Rights
				for j = 1 to Length(reviewRecipients[i].Discipline.llusers)
					found = False
					for right in rightsList
						if ( right.RightID == reviewRecipients[i].Discipline.llusers[j].ID )
							change = Assoc.CreateAssoc()
							change.Type = $LLIAPI.UpdateRightReplace
							change.PermType = right.PermType
							change.RightID = reviewRecipients[i].Discipline.llusers[j].ID
							change.Permissions = right.Permissions | $PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PDeleteVersions | $PCheckout | $PDelete
							taskChangeList = { @taskChangeList, change }
							found = true
							break
						end
					end
					
					if ( !found )
						
						change = Assoc.CreateAssoc()
						change.Type = $LLIAPI.UpdateRightAdd
						change.PermType = DAPI.PERMTYPE_ACL
						change.RightID = reviewRecipients[i].Discipline.llusers[j].ID
						change.Permissions = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PDeleteVersions | $PCheckout | $PDelete
						taskChangeList = { @taskChangeList, change }
					end
				end
				
				// set up the task specific data
				l = {} ////TODO TEM we can do it when set rights list at string 622 
				for j = 1 to Length(reviewRecipients[i].Discipline.llusers)
					l = List.SetAdd(l, reviewRecipients[i].Discipline.llusers[j].ID)
				end
				
				createInfo.request.AssignedTo = l
				//createInfo.request.RecipientID = reviewRecipients[i].Discipline.recipientID // link to contact
				createInfo.request.RecipientID = recipient.recipient_id
				createInfo.request.RoleKey = 'R'
				
				//add documents list to instructions
				l = {} //TODO TEM we can do it when set rights list at string 622 
				for j = 1 to Length(reviewRecipients[i].Docs)
					l = List.SetAdd(l, reviewRecipients[i].Docs[j].Name)
				end
				createInfo.request.Instructions = Str.Format('List of documents pending your review:%1%2', Str.CRLF, Str.Join(l, Str.CRLF))
				createInfo.request.reviewDocs = reviewRecipients[i].Docs //add list of docs for review
				createInfo.request.Discipline = reviewRecipients[i].Discipline //add discipline to task data
				
				// we use the username to give each task a unique name
				//userinfo = UAPI.GetByID(prgCtx.USession().fSession, recip.lluserid)
				
				// attempt to allocate the transmittal task
				for currentName in transmittal.pMultilingual
					
					names.( currentName.LanguageCode ) = Str.Format( "%1 (%2-R-DDM)", currentName.Name, reviewRecipients[i].Discipline.Discipline )
				end
				
				//< To do check exist task
				status = lltranstask.NodeAlloc( tasklist, names )
				
				// attempt to create the transmittal task
				if( !status.OK )
					
					._MinorSendFailure(	prgCtx, transmittal, recipient.recipient_id, rtnval.ErrMsg )
					return .returnRes(	prgCtx,
							status,
							cacheId, cacheResult, events )
				end
				
				task = status.node
				
				// Reset the sender if this is running within an agent.
				if ( transData.sender_id != dapiCtx.fUserID )
					task.pUserID = transData.sender_id
					task.pCreatedBy = transData.sender_id
				end
				
				status = lltranstask.NodeCreate( task, tasklistvol, createInfo )
				
				if ( !status.OK ) // give this user permissions on the task and generations
					._MinorSendFailure( prgCtx, transmittal, recipient.recipient_id, status.ErrMsg )
					return .returnRes(	prgCtx,
							status,
							cacheId, cacheResult, events )
				end
				
				for j = 1 to Length(createInfo.request.AssignedTo)
					$KPOTRANSMITTALEXTENSION.Utils.addTaskToUserTasksTab (prgCtx, createInfo.request.AssignedTo[j], status.node.pID, PO + ' - ' + Supplier)
				end
				
				//>> To do
				
				//TL Task Notification
				//sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, config.SMTPSERVER, config.SMTPPORT)//TODO TEM in every block of delivery we get email settings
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
					
				end
				
				//////////////////////////////////////////////////////////////
				// Get the Sender's email (who clicked "Send Transmittal")
				//////////////////////////////////////////////////////////////
				/*if ( transListData.use_sender == 1 )
					sender = transListData.sender_address
				else
					rtnval = TRANSMITTAL::DeliveryMethod::EmailMethods._GetSender(prgCtx, transmittal)
					if !rtnval.OK
						._MinorSendFailure(prgCtx, transmittal, recipient.recipient_id, [TRANSMITTAL_ERRMSG.CouldNotRetrieveSender] )
						return .returnRes(	prgCtx,
									rtnval,
									cacheId, cacheResult, events )
					end
					sender = rtnval.email
				end*/
				sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
				
				status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMReviewTask'")
				if IsNotError(status) && Length (status) > 0
					templateReview = Assoc.FromRecord(status[1])
				else
					._MinorSendFailure(prgCtx, transmittal, recipient.recipient_id, 'Could not get Notification Template' )
				end	
				
				//////////////////////////////////////////////////////////////
				// Set the Subject to the name of the transmittal
				//////////////////////////////////////////////////////////////
				subjectReview = Str.Replace(templateReview.Subject, '%transmittalNumber%', transmittal.pName)
				
				//////////////////////////////////////////////////////////////////////////////////////
				//SEND EMAIL TO ALL THE RECIPIENTS
				/////////////////////////////////////////////////////////////////////////////////////
				emailresult = Assoc.CreateAssoc()
				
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
					for j = 1 to Length(r.FormData.Content.RootSet.Children)
						if r.FormData.Content.RootSet.Children[j].Name == 'Description'
							descriptionID = r.FormData.Content.RootSet.Children[j].ID
						end
					end
					
					docTitle = r.FormData.DataAssoc.Values[1].(descriptionID).Values[1] 
					for j = 1 to Length(createInfo.request.reviewDocs)
						if createInfo.request.reviewDocs[j].Name == docName
							projectName = ''
							supplierName = ''
							PONumber = ''
							CON = ''
							document = createInfo.request.reviewDocs[j].Node
							CatID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID(prgCtx, document.pID);
							if IsDefined(CatID)
								attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( prgCtx, document.pID, document.pVersionNum )
								attrData.DBGet()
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
									if attrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.CON]
										CONAttrId = attrData.fDefinitions.( cat ).Children[j].ID
										CON = attrData.fData.( cat ).Values[1].( CONAttrId ).Values[1]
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
								end
							end
							docsHTML += \
								'<tr>' + Str.CRLF + \
									'<td style="border:solid black 1.0pt;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(docName) ? docName : ' ') + '</td>' + Str.CRLF + \
									'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(docTitle) ? docTitle : ' ') + '</td>' + Str.CRLF + \
									'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(CON) && CON != '' ? (CON + ' / ') : '') + (IsDefined(PONumber) ? PONumber : ' ') + '</td>' + Str.CRLF + \
									'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(projectName) ? projectName : ' ') + '</td>' + Str.CRLF + \
									'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(supplierName) ? supplierName : ' ') + '</td>' + Str.CRLF + \
									'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(docRevision) ? docRevision : ' ') + '</td>' + Str.CRLF + \
								'</tr>' + Str.CRLF	
							break
						end
					end
				end
				
				docsHTML += '</table>'
				
				bodyReview = Str.Replace(templateReview.Message, '%transmittalNumber%', transmittal.pName)
				bodyReview = Str.Replace(bodyReview, '%taskLink%', Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTask">%3</a>', config.URL, task.pID, task.pName))
				bodyReview = Str.Replace(bodyReview, '%documents%', docsHTML)
				
				//emails_List = {reviewRecipients[i].Discipline.SharedMail}
				emails_List = {}
				for k = 1 to Length(reviewRecipients[i].Discipline.llusers)
					emails_List = List.SetAdd(emails_List, reviewRecipients[i].Discipline.llusers[k].MailAddress)
				end
				if IsDefined(reviewRecipients[i].Discipline.SharedMail) && reviewRecipients[i].Discipline.SharedMail != 'NULL'
					emails_List = List.SetAdd(emails_List, reviewRecipients[i].Discipline.SharedMail)
				end
				
				subject = subjectReview
				subject += ' (' + PON + ', ' + ProjectNameAtt + ')'// + IssueReason + ')' 
				message = bodyReview
				
				transAuditRec = assoc{ \
					"NodeID" : transmittal.pID, \
					"NodeName" : transmittal.pName, \
					"Discipline": reviewRecipients[i].Discipline.Discipline, \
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
					._MinorSendFailure(prgCtx, transmittal, recipient.recipient_id, errMsg)
				end
				
				//start TEM 31/03/2023 extended history
				transAuditRec.extendedData = Assoc.CreateAssoc()
				transAuditRec.extendedData.TaskID = task.pID
				transAuditRec.extendedData.isActual = 1
				transAuditRec.extendedData.Role = 'R'
				transAuditRec.extendedData.Event = 0 //new
				transAuditRec.extendedData.Recipients = RecArray.Create({'DisciplineID','UserID'})
				for valExt in reviewRecipients[i].Discipline.llusers
					RecArray.AddRecord(transAuditRec.extendedData.Recipients, {reviewRecipients[i].Discipline.recipientID,valExt.ID})
				end
				transAuditRec.extendedData.Docs = RecArray.Create({'DocID','RevisionID'})
				for valExt in reviewRecipients[i].Docs
					for valTransDoc in transmittalDocuments.documents
						if ( valTransDoc.pORIGINALID == valExt.Node.pID)
							RecArray.AddRecord(transAuditRec.extendedData.Docs, {valExt.Node.pID,valTransDoc.extID})
							break
						end
					end
				end
				//end TEM 31/03/2023 extended history
				
				$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
				
				//TL End Task Notification
				._SendSuccess( prgCtx, transmittal, recipient.recipient_id )
			end //End Reviewer Tasks
			
			//Approver Tasks
			for i = 1 to Length( approvalRecipients )
				//need some check if user exists for Disciplne if clarification shows that DDM may have no users
				rightsList = nodeRights
				for j = 1 to Length(approvalRecipients[i].Discipline.llusers)
					found = FALSE
					for right in rightsList
						if ( right.RightID == approvalRecipients[i].Discipline.llusers[j].ID )
							change = Assoc.CreateAssoc()
							change.Type = $LLIAPI.UpdateRightReplace
							change.PermType = right.PermType
							change.RightID = approvalRecipients[i].Discipline.llusers[j].ID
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
						change.RightID = approvalRecipients[i].Discipline.llusers[j].ID
						change.Permissions = $PSee | $PSeeContents
						transChangeList = { @transChangeList, change }
					end
				end 
				
				// set up compound permissions ----------------
				._fillNewRigtsAssoc(approvalRecipients[i].Docs, approvalRecipients[i].Discipline.llusers, compoundCurrentRightsAssoc, compoundNewRightsAssoc, 
				($PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PAddMajorVersion | $PDeleteVersions | $PCheckout | 
				$Brava.PDownload | $Brava.PPrint | $Brava.PMarkup | $Brava.PReview | $Brava.PStampAuthor | $Brava.PRedact))
				// --------------------------------------------
				
				
				if ( tasklistRights.OK )
					rightsList = tasklistRights.Rights
					for j = 1 to Length(approvalRecipients[i].Discipline.llusers)
						found = False
						for right in rightsList
							if ( right.RightID == approvalRecipients[i].Discipline.llusers[j].ID )
								change = Assoc.CreateAssoc()
								change.Type = $LLIAPI.UpdateRightReplace
								change.PermType = right.PermType
								change.RightID = approvalRecipients[i].Discipline.llusers[j].ID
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
							change.RightID = approvalRecipients[i].Discipline.llusers[j].ID
							change.Permissions = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PDeleteVersions | $PCheckout | $PDelete
							taskChangeList = { @taskChangeList, change }
						end
					end
					
					// set up the task specific data
					l = {}
					for j = 1 to Length(approvalRecipients[i].Discipline.llusers)
						l = List.SetAdd(l, approvalRecipients[i].Discipline.llusers[j].ID)
					end
					createInfo.request.AssignedTo = l
					//createInfo.request.RecipientID = reviewRecipients[i].Discipline.recipientID // link to contact   
					createInfo.request.RecipientID = recipient.recipient_id
					createInfo.request.RoleKey = 'A'
					
					//add documents list to instructions
					l = {}
					for j = 1 to Length(approvalRecipients[i].Docs)
						l = List.SetAdd(l, approvalRecipients[i].Docs[j].Name)
					end
					createInfo.request.Instructions = Str.Format('List of documents pending your approval:%1%2', Str.CRLF, Str.Join(l, Str.CRLF))
					createInfo.request.reviewDocs = approvalRecipients[i].Docs //add list of docs for review
					createInfo.request.Discipline = approvalRecipients[i].Discipline //add discipline to task data
					
					// we use the username to give each task a unique name
					//userinfo = UAPI.GetByID(prgCtx.USession().fSession, recip.lluserid)
					
					// attempt to allocate the transmittal task
					for currentName in transmittal.pMultilingual
						
						names.( currentName.LanguageCode ) = Str.Format( "%1 (%2-A-DDM)", currentName.Name, approvalRecipients[i].Discipline.Discipline )
						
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
							
							for j = 1 to Length(createInfo.request.AssignedTo)
								$KPOTRANSMITTALEXTENSION.Utils.addTaskToUserTasksTab (prgCtx, createInfo.request.AssignedTo[j], status.node.pID, PO + ' - ' + Supplier)
							end
							
							//TL Task Notification
							//sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, config.SMTPSERVER, config.SMTPPORT)//TODO TEM in every block of delivery we get email settings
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
										._MinorSendFailure(prgCtx, transmittal, recipient.recipient_id, errMsg)
										return rtnval
									end
								end*/
								sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
								
								status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMApprovalTask'")
								if IsNotError(status) && Length (status) > 0
									templateApprove = Assoc.FromRecord(status[1])
								else
									errMsg = 'Could not get Notification Template'
									._MinorSendFailure(prgCtx, transmittal, recipient.recipient_id, errMsg)
								end
								
								//////////////////////////////////////////////////////////////
								// Set the Subject to the name of the transmittal
								//////////////////////////////////////////////////////////////
								subjectApprove = Str.Replace(templateApprove.Subject, '%transmittalNumber%', transmittal.pName)
								
								//////////////////////////////////////////////////////////////////////////////////////
								//SEND EMAIL TO ALL THE RECIPIENTS
								/////////////////////////////////////////////////////////////////////////////////////
								emailresult = Assoc.CreateAssoc()
								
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
									for j = 1 to Length(r.FormData.Content.RootSet.Children) 
										if r.FormData.Content.RootSet.Children[j].Name == 'Description'
											descriptionID = r.FormData.Content.RootSet.Children[j].ID
										end
									end
									docTitle = r.FormData.DataAssoc.Values[1].(descriptionID).Values[1] 
									for j = 1 to Length(createInfo.request.reviewDocs)
										if createInfo.request.reviewDocs[j].Name == docName
											projectName = ''
											supplierName = ''
											PONumber = ''
											CON = ''
											document = createInfo.request.reviewDocs[j].Node
											CatID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID(prgCtx, document.pID);
											if IsDefined(CatID)
												attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( prgCtx, document.pID, document.pVersionNum )
												attrData.DBGet()	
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
													if attrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.CON]
														CONAttrId = attrData.fDefinitions.( cat ).Children[j].ID
														CON = attrData.fData.( cat ).Values[1].( CONAttrId ).Values[1]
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
												end
											end
											docsHTML += \
												'<tr>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(docName) ? docName : ' ') + '</td>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(docTitle) ? docTitle : ' ') + '</td>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(CON) && CON != '' ? (CON + ' / ') : '') + (IsDefined(PONumber) ? PONumber : ' ') + '</td>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(projectName) ? projectName : ' ') + '</td>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(supplierName) ? supplierName : ' ') + '</td>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(docRevision) ? docRevision : ' ') + '</td>' + Str.CRLF + \
												'</tr>' + Str.CRLF
											break
										end
									end
								end
								
								docsHTML += '</table>'
								
								bodyApprove = Str.Replace(templateApprove.Message, '%transmittalNumber%', transmittal.pName)
								bodyApprove = Str.Replace(bodyApprove, '%taskLink%', Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTask">%3</a>', config.URL, task.pID, task.pName))
								bodyApprove = Str.Replace(bodyApprove, '%documents%', docsHTML)
								
								//emails_List = {approvalRecipients[i].Discipline.SharedMail}
								emails_List = {}
								for k = 1 to Length(approvalRecipients[i].Discipline.llusers)
									emails_List = List.SetAdd(emails_List, approvalRecipients[i].Discipline.llusers[k].MailAddress)
								end
								if IsDefined(approvalRecipients[i].Discipline.SharedMail) && approvalRecipients[i].Discipline.SharedMail != 'NULL'
									emails_List = List.SetAdd(emails_List, approvalRecipients[i].Discipline.SharedMail)
								end
								
								subject = subjectApprove
								subject += ' (' + PON + ', ' + ProjectNameAtt + ')'// + IssueReason + ')'
								message = bodyApprove
								
								transAuditRec = assoc{ \
									"NodeID" : transmittal.pID, \
									"NodeName" : transmittal.pName, \
									"Discipline": approvalRecipients[i].Discipline.Discipline, \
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
									._MinorSendFailure(prgCtx, transmittal, recipient.recipient_id, errMsg)
								end
								
								//start TEM 31/03/2023 extended history
								transAuditRec.extendedData = Assoc.CreateAssoc()
								transAuditRec.extendedData.TaskID = task.pID
								transAuditRec.extendedData.isActual = 1
								transAuditRec.extendedData.Role = 'A'
								transAuditRec.extendedData.Event = 0 //new
								transAuditRec.extendedData.Recipients = RecArray.Create({'DisciplineID','UserID'})
								for valExt in approvalRecipients[i].Discipline.llusers
									RecArray.AddRecord(transAuditRec.extendedData.Recipients, {approvalRecipients[i].Discipline.recipientID,valExt.ID})
								end
								transAuditRec.extendedData.Docs = RecArray.Create({'DocID','RevisionID'})
								for valExt in approvalRecipients[i].Docs
									for valTransDoc in transmittalDocuments.documents
										if ( valTransDoc.pORIGINALID == valExt.Node.pID)
											RecArray.AddRecord(transAuditRec.extendedData.Docs, {valExt.Node.pID,valTransDoc.extID})
											break
										end
									end
								end
								//end TEM 31/03/2023 extended history
								
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
							end
							//TL End Task Notification
							
							._SendSuccess( prgCtx, transmittal, recipient.recipient_id )
							
						else // task could not be created
							ok = FALSE
							rtnval = status
							._MinorSendFailure( prgCtx, transmittal, recipient.recipient_id, rtnval.ErrMsg )
						end // if task created
					else
						ok = False
						rtnval = status
						._MinorSendFailure( prgCtx, transmittal, recipient.recipient_id, rtnval.ErrMsg )
					end
				else // task could not be allocated
					ok = FALSE
					rtnval = status
					._MinorSendFailure( prgCtx, transmittal, recipient.recipient_id, status.ErrMsg )
				end // if task allocated
			end //End Approver Tasks
			
			//Consolidate Tasks
			for i = 1 to Length(consolidateRecipients)
				//need some check if user exists for Disciplne if clarification shows that DDM may have no users
				rightsList = nodeRights
				for j = 1 to Length(consolidateRecipients[i].Discipline.llusers)
					found = FALSE
					for right in rightsList
						if ( right.RightID == consolidateRecipients[i].Discipline.llusers[j].ID )
							change = Assoc.CreateAssoc()
							change.Type = $LLIAPI.UpdateRightReplace
							change.PermType = right.PermType
							change.RightID = consolidateRecipients[i].Discipline.llusers[j].ID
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
						change.RightID = consolidateRecipients[i].Discipline.llusers[j].ID
						change.Permissions = $PSee | $PSeeContents
						transChangeList = { @transChangeList, change }
					end
				end 
				
				// set up compound permissions ----------------
				._fillNewRigtsAssoc(consolidateRecipients[i].Docs, consolidateRecipients[i].Discipline.llusers, compoundCurrentRightsAssoc, compoundNewRightsAssoc, 
				($PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PAddMajorVersion | $PDeleteVersions | $PCheckout | 
				$Brava.PDownload | $Brava.PPrint | $Brava.PMarkup | $Brava.PReview | $Brava.PStampAuthor))
				// --------------------------------------------
				
				if ( tasklistRights.OK )
					rightsList = tasklistRights.Rights
					for j = 1 to Length(consolidateRecipients[i].Discipline.llusers)
						found = False
						for right in rightsList
							if ( right.RightID == consolidateRecipients[i].Discipline.llusers[j].ID )
								change = Assoc.CreateAssoc()
								change.Type = $LLIAPI.UpdateRightReplace
								change.PermType = right.PermType
								change.RightID = consolidateRecipients[i].Discipline.llusers[j].ID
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
							change.RightID = consolidateRecipients[i].Discipline.llusers[j].ID
							change.Permissions = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCreateNode | $PRemoveNode | $PDeleteVersions | $PCheckout | $PDelete
							taskChangeList = { @taskChangeList, change }
						end
					end
					
					// set up the task specific data
					l = {}
					for j = 1 to Length(consolidateRecipients[i].Discipline.llusers)
						l = List.SetAdd(l, consolidateRecipients[i].Discipline.llusers[j].ID)
					end
					createInfo.request.AssignedTo = l
					//createInfo.request.RecipientID = reviewRecipients[i].Discipline.recipientID // link to contact
					createInfo.request.RecipientID = recipient.recipient_id
					createInfo.request.RoleKey = 'F'
					
					//add documents list to instructions
					l = {}
					for j = 1 to Length(consolidateRecipients[i].Docs)
						l = List.SetAdd(l, consolidateRecipients[i].Docs[j].Name)
					end
					createInfo.request.Instructions = Str.Format('Documents for Comments Consolidation are following:%1%2', Str.CRLF, Str.Join(l, Str.CRLF))
					createInfo.request.reviewDocs = consolidateRecipients[i].Docs //add list of docs for review
					createInfo.request.Discipline = consolidateRecipients[i].Discipline //add discipline to task data
					
					// we use the username to give each task a unique name
					//userinfo = UAPI.GetByID(prgCtx.USession().fSession, recip.lluserid)
					
					// attempt to allocate the transmittal task
					for currentName in transmittal.pMultilingual
						
						names.( currentName.LanguageCode ) = Str.Format( "%1 (%2-F-DDM)", currentName.Name, consolidateRecipients[i].Discipline.Discipline )
					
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
							
							for j = 1 to Length(createInfo.request.AssignedTo)
								$KPOTRANSMITTALEXTENSION.Utils.addTaskToUserTasksTab (prgCtx, createInfo.request.AssignedTo[j], status.node.pID, PO + ' - ' + Supplier)
							end
							
							//TL Task Notification
							//sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, config.SMTPSERVER, config.SMTPPORT)//TODO TEM in every block of delivery we get email settings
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
										._MinorSendFailure(prgCtx, transmittal, recipient.recipient_id, errMsg)
										return rtnval
									end
								end*/
								sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
								
								status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMConsolidateTask'")
								if IsNotError(status) && Length (status) > 0
									templateConsolidate = Assoc.FromRecord(status[1])
								else
									errMsg = 'Could not get Notification Template'
									._MinorSendFailure(prgCtx, transmittal, recipient.recipient_id, errMsg)
								end	
								
								//////////////////////////////////////////////////////////////
								// Set the Subject to the name of the transmittal
								//////////////////////////////////////////////////////////////
								subjectConsolidate = Str.Replace(templateConsolidate.Subject, '%transmittalNumber%', transmittal.pName)
								
								//////////////////////////////////////////////////////////////////////////////////////
								//SEND EMAIL TO ALL THE RECIPIENTS
								/////////////////////////////////////////////////////////////////////////////////////
								emailresult = Assoc.CreateAssoc()
								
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
									for j = 1 to Length(r.FormData.Content.RootSet.Children)
										if r.FormData.Content.RootSet.Children[j].Name == 'Description'
											descriptionID = r.FormData.Content.RootSet.Children[j].ID
										end
									end
									docTitle = r.FormData.DataAssoc.Values[1].(descriptionID).Values[1]
									for j = 1 to Length(createInfo.request.reviewDocs)
										if createInfo.request.reviewDocs[j].Name == docName
											projectName = ''
											supplierName = ''
											PONumber = ''
											document = createInfo.request.reviewDocs[j].Node
											CatID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID(prgCtx, document.pID)
											if IsDefined(CatID)
												attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( prgCtx, document.pID, document.pVersionNum )
												attrData.DBGet()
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
													if attrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.CON]
														CONAttrId = attrData.fDefinitions.( cat ).Children[j].ID
														CON = attrData.fData.( cat ).Values[1].( CONAttrId ).Values[1]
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
												end
											end
											docsHTML += \
												'<tr>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(docName) ? docName : ' ') + '</td>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(docTitle) ? docTitle : ' ') + '</td>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(CON) && CON != '' ? (CON + ' / ') : '') + (IsDefined(PONumber) ? PONumber : ' ') + '</td>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(projectName) ? projectName : ' ') + '</td>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(supplierName) ? supplierName : ' ') + '</td>' + Str.CRLF + \
													'<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">' + (IsDefined(docRevision) ? docRevision : ' ') + '</td>' + Str.CRLF + \
												'</tr>' + Str.CRLF	
											break
										end
									end
								end
								
								docsHTML += '</table>'
								
								bodyConsolidate = Str.Replace(templateConsolidate.Message, '%transmittalNumber%', transmittal.pName)
								bodyConsolidate = Str.Replace(bodyConsolidate, '%taskLink%', Str.Format('<a href="%1?func=ll&objId=%2&objAction=BrowseTask">%3</a>', config.URL, task.pID, task.pName))
								bodyConsolidate = Str.Replace(bodyConsolidate, '%documents%', docsHTML)
								
								//emails_List = {consolidateRecipients[i].Discipline.SharedMail}
								emails_List = {}
								for k = 1 to Length(consolidateRecipients[i].Discipline.llusers)
									emails_List = List.SetAdd(emails_List, consolidateRecipients[i].Discipline.llusers[k].MailAddress)
								end
								if IsDefined(consolidateRecipients[i].Discipline.SharedMail) && consolidateRecipients[i].Discipline.SharedMail != 'NULL'
									emails_List = List.SetAdd(emails_List, consolidateRecipients[i].Discipline.SharedMail)
								end
								
								subject = subjectConsolidate
								subject += ' (' + PON + ', ' + ProjectNameAtt + ')'// + IssueReason + ')'
								message = bodyConsolidate
								
								transAuditRec = assoc{ \
									"NodeID" : transmittal.pID, \
									"NodeName" : transmittal.pName, \
									"Discipline": consolidateRecipients[i].Discipline.Discipline, \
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
								
								if !( IsFeature( emailresult, 'OK' ) && emailresult.OK )
									errMsg = emailresult.errmsg
									transAuditRec.Status = errMsg
									._MinorSendFailure( prgCtx, transmittal, recipient.recipient_id, errMsg )
								end
								
								//start TEM 31/03/2023 extended history
								transAuditRec.extendedData = Assoc.CreateAssoc()
								transAuditRec.extendedData.TaskID = task.pID
								transAuditRec.extendedData.isActual = 1
								transAuditRec.extendedData.Role = 'F'
								transAuditRec.extendedData.Event = 0 //new
								transAuditRec.extendedData.Recipients = RecArray.Create({'DisciplineID','UserID'})
								for valExt in consolidateRecipients[i].Discipline.llusers
									RecArray.AddRecord(transAuditRec.extendedData.Recipients, {consolidateRecipients[i].Discipline.recipientID,valExt.ID})
								end
								transAuditRec.extendedData.Docs = RecArray.Create({'DocID','RevisionID'})
								for valExt in consolidateRecipients[i].Docs
									for valTransDoc in transmittalDocuments.documents
										if ( valTransDoc.pORIGINALID == valExt.Node.pID)
											RecArray.AddRecord(transAuditRec.extendedData.Docs, {valExt.Node.pID,valTransDoc.extID})
											break
										end
									end
								end
								//end TEM 31/03/2023 extended history
								
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
							end
							
							//TL End Task Notification
							._SendSuccess( prgCtx, transmittal, recipient.recipient_id )
						else // task could not be created
							ok = FALSE
							rtnval = status
							._MinorSendFailure( prgCtx, transmittal, recipient.recipient_id, rtnval.ErrMsg )
						end // if task created
					else
						ok = False
						rtnval = status
						._MinorSendFailure( prgCtx, transmittal, recipient.recipient_id, rtnval.ErrMsg )
					end
				else // task could not be allocated
					ok = FALSE
					rtnval = status
					._MinorSendFailure( prgCtx, transmittal, recipient.recipient_id, status.ErrMsg )
				end // if task allocated
			end //End Consolidate Tasks
			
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
			
			if (ok)
				//////////////////////////////////////////////////////////////
				// Setup the Mail Session
				//////////////////////////////////////////////////////////////
				//sessionSMTP = KERNEL::MailUtils.GetSMTPSession(prgCtx, config.SMTPSERVER, config.SMTPPORT) //TODO TEM in every block of delivery we get email settings
				sessionSMTP = KERNEL::MailUtils.GetSMTPSession( prgCtx, 
													config.smtpServer, 
													config.smtpPort, 
													config.smtpssl, 
													config.smtpauth, 
													config.smtpUsername, 
													config.smtpPassword,
													config.smtpTimeout,
													config.SMTPHELOHostName )
				rtnval = sessionSMTP
				if ( rtnval.ok == FALSE )
					
					errMsg = [TRANSMITTAL_ERRMSG.CouldNotConnectToMailServer] + " - " + rtnval.errMsg
					._MajorSendFailure( prgCtx, transmittal, errMsg )
					
					echo( '......SMTP Error: ' + rtnval.errMsg )
				end
				
				if( rtnval.ok )
					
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
							._MajorSendFailure(prgCtx, transmittal, errMsg)
							return rtnval
						end
					end*/
					sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
					
					//////////////////////////////////////////////////////////////
					// Set the Subject to the name of the transmittal
					//////////////////////////////////////////////////////////////
					placeholderData.prgCtx = prgCtx
					placeholderData.transData = transData
					placeholderData.transListData = transListData
					placeholderData.transmittalName = transmittal.pName
					
					if( IsDefined( $CRT ) && IsFeature( transData, "project_id" ) && IsDefined( transData.project_id ) && transData.project_id > 0 )
						
						query = "SELECT PROJECT FROM CRT_PROJECT WHERE PROJECTID=:A1"
						status = CAPI.Exec( prgCtx.fDBConnect.fConnection, query, transData.project_id )
						
						if( IsNotError( status ) && Length( status ) > 0 )
							
							placeholderData.transmittalProject = status[1].PROJECT
						
						end
					end
					subject = $Transmittal.EmailUtils.GetSubject(transmittal,placeholderData)
					
					if ( Length( infoRecipients ) > 0 )
					
						String acksection = "", header = "", footer = "", links = ""
						RecArray attachments
						Assoc attachment, email_body
						
						message = TRANSMITTAL::DeliveryMethod::EmailMethods._GetMessage(transmittal)
						header 	= $Transmittal.EmailUtils.GetHeader(prgCtx,transmittalListNode.pID,transmittal.pID,placeholderData,TRUE)
						footer 	= $Transmittal.EmailUtils.GetFooter(prgCtx,transmittalListNode.pID,transmittal.pID,TRUE )
						
						//TEM add DCC footer 04/01/2024
						status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'TRMDCCFooter'")
						if IsNotError(status) && Length (status) > 0
							Assoc templateDCCFooter = Assoc.FromRecord(status[1])
							footer = footer + "<div>" + templateDCCFooter.Message + "</div>"
						end
						
						//start TEM 06/04/2023 edited email notification for info and update audit
						
						/*if ( transListData.document_links == 1 )
							links = TRANSMITTAL::DeliveryMethod::EmailMethods._GetLinks(prgCtx, transmittal, config.URL)
						end
						
						status = TRANSMITTAL::DeliveryMethod::EmailMethods::EmailCoverSheet._AddAttachments( transmittal )
						if ( status.OK )
							attachments = status.Attachments
							rtnval.recipients = Assoc.CreateAssoc()
							
							$Transmittal.Utils.Log(4,Str.Format("Zip And Email: Send recipient specific start, nodeid: %1",transmittal.pID))
							//////////////////////////////////////////////////////////
							// For each recipient
							//////////////////////////////////////////////////////////
							
							emails_List = {}
							String infoDisciplines = ""
							for j = 1 to Length( infoRecipients )
								
								for k = 1 to Length(infoRecipients[j].Discipline.llusers)
									emails_List = List.SetAdd(emails_List, infoRecipients[j].Discipline.llusers[k].MailAddress)
								end
								if IsDefined(infoRecipients[j].Discipline.SharedMail) && infoRecipients[j].Discipline.SharedMail != 'NULL'
									emails_List = List.SetAdd(emails_List, infoRecipients[j].Discipline.SharedMail)
								end 
								infoDisciplines += infoRecipients[j].Discipline.Discipline + ", "
								
								// set up compound permissions ----------------
								._fillNewRigtsAssoc(infoRecipients[j].Docs, infoRecipients[j].Discipline.llusers, compoundCurrentRightsAssoc, compoundNewRightsAssoc, 
								($PSee | $PSeeContents))
								// --------------------------------------------
							end 
							
							//////////////////////////////////////////////////////////////////////////////////////
							//SEND EMAIL TO ALL THE RECIPIENTS
							/////////////////////////////////////////////////////////////////////////////////////
							emailresult = Assoc.CreateAssoc()
							email_body = TRANSMITTAL::DeliveryMethod::EmailMethods._GetBody(header, message, links, ackSection, footer)
							subject = Str.Format('Transmittal %1 Sent for Information', subject)
							subject += ' (' + PON + ', ' + ProjectNameAtt + ')'// + IssueReason + ')'
							
							transAuditRec = assoc{ \
								"NodeID" : transmittal.pID, \
								"NodeName" : transmittal.pName, \
								"Discipline": infoDisciplines[:-2], \
								"To" : ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.', \ 
								"From" : sender, \
								"Performer" : prgCtx.fUSession.fUserName, \
								"Status": "successfully sent" \
							}
							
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
							
							if IsFeature(emailresult, 'OK') && emailresult.OK
								Assoc email_body_details = Assoc.CreateAssoc()
								email_body_details.header = header
								email_body_details.message = message
								email_body_details.footer = footer
								._SendSuccess(prgCtx, transmittal, recipient.recipient_id)
							else
								errMsg = emailresult.errmsg
								transAuditRec.Status = errMsg
								._MinorSendFailure(prgCtx, transmittal, recipient.recipient_id,errMsg )
							end
							
							$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
							$Transmittal.Utils.Log(4,Str.Format("Zip And Email: Send recipient specific finish, nodeid: %1",transmittal.pID))
							
							status = lltransmittal.NodeRightsUpdate( transmittal, transChangeList )
							if ( !status.OK )
								ok = false
								errMsg = 	[TRANSMITTAL_ERRMSG.CouldNotApplyPermissionsToTransmittal]
								._MajorSendFailure( prgCtx, transmittal, errMsg )
							end
						else
							rtnval.OK = false
							rtnval.ErrMsg = attachment.ErrMsg
							errMsg = status.ErrMsg
							._MajorSendFailure(prgCtx, transmittal, errMsg)
							
						end // if attachment*/
							
						
						//end TEM 06/04/2023 edited email notification for info
						
						status = TRANSMITTAL::DeliveryMethod::EmailMethods::EmailCoverSheet._AddAttachments( transmittal )

						if ( status.OK )
							attachments = status.Attachments
							rtnval.recipients = Assoc.CreateAssoc() //TODO TEM I don't think this line is needed.
							$Transmittal.Utils.Log(4,Str.Format("Zip And Email: Send recipient specific start, nodeid: %1",transmittal.pID))
							
							subject = Str.Format('Transmittal %1 Sent for Information', subject)
							subject += ' (' + PON + ', ' + ProjectNameAtt + ')'// + IssueReason + ')'
							
							for j = 1 to Length( infoRecipients )
								
								emails_List = {}
								String infoDisciplines = ""
								for k = 1 to Length(infoRecipients[j].Discipline.llusers)
									emails_List = List.SetAdd(emails_List, infoRecipients[j].Discipline.llusers[k].MailAddress)
								end
								if IsDefined(infoRecipients[j].Discipline.SharedMail) && infoRecipients[j].Discipline.SharedMail != 'NULL'
									emails_List = List.SetAdd(emails_List, infoRecipients[j].Discipline.SharedMail)
								end 
								infoDisciplines = infoRecipients[j].Discipline.Discipline
														
								// set up compound permissions ----------------
								._fillNewRigtsAssoc(infoRecipients[j].Docs, infoRecipients[j].Discipline.llusers, compoundCurrentRightsAssoc, compoundNewRightsAssoc, 
								($PSee | $PSeeContents))
								// --------------------------------------------
								
								if ( transListData.document_links == 1 )
									links = $KPOTransmittalExtension.TransUpdateUtils.GetInfoLinks( prgCtx, transmittal, config.URL, infoRecipients[j].Docs )
								end
								
								emailresult = Assoc.CreateAssoc()
								email_body = TRANSMITTAL::DeliveryMethod::EmailMethods._GetBody(header, message, links, ackSection, footer)
								
								transAuditRec = assoc{ \
														"NodeID" : transmittal.pID, \
														"NodeName" : transmittal.pName, \
														"Discipline": infoDisciplines, \
														"To" : ( Length( emails_List ) > 0 ) ? Str.Join( emails_List, '; ' ) : 'Email isn''t assign.', \ 
														"From" : sender, \
														"Performer" : prgCtx.fUSession.fUserName, \
														"Status": "successfully sent" \
													}
													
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
						
								if IsFeature(emailresult, 'OK') && emailresult.OK
									Assoc email_body_details = Assoc.CreateAssoc()
									email_body_details.header = header
									email_body_details.message = message
									email_body_details.footer = footer
									._SendSuccess(prgCtx, transmittal, recipient.recipient_id)
								else
									errMsg = emailresult.errmsg
									transAuditRec.Status = errMsg
									._MinorSendFailure(prgCtx, transmittal, recipient.recipient_id,errMsg )
								end
						
								transAuditRec.extendedData = Assoc.CreateAssoc()
								transAuditRec.extendedData.TaskID = 0
								transAuditRec.extendedData.isActual = 1
								transAuditRec.extendedData.Role = 'I'
								transAuditRec.extendedData.Event = 0 //new
								transAuditRec.extendedData.Recipients = RecArray.Create({'DisciplineID','UserID'})
								for valExt in infoRecipients[j].Discipline.llusers
									RecArray.AddRecord(transAuditRec.extendedData.Recipients, {infoRecipients[j].Discipline.recipientID,valExt.ID})
								end
								transAuditRec.extendedData.Docs = RecArray.Create({'DocID','RevisionID'})
								for valExt in infoRecipients[j].Docs
									for valTransDoc in transmittalDocuments.documents
										if ( valTransDoc.pORIGINALID == valExt.Node.pID)
											RecArray.AddRecord(transAuditRec.extendedData.Docs, {valExt.Node.pID,valTransDoc.extID})
											break
										end
									end
								end
								
								$KPOTransmittalExtension.AuditUtils.putToAudit( prgCtx, transAuditRec )
								$Transmittal.Utils.Log(4,Str.Format("Zip And Email: Send recipient specific finish, nodeid: %1",transmittal.pID))
							end
							
							status = lltransmittal.NodeRightsUpdate( transmittal, transChangeList )
							if ( !status.OK )
								ok = false
								errMsg = 	[TRANSMITTAL_ERRMSG.CouldNotApplyPermissionsToTransmittal]
								._MajorSendFailure( prgCtx, transmittal, errMsg )
							end
							
						else
							rtnval.OK = false
							rtnval.ErrMsg = attachment.ErrMsg
							errMsg = status.ErrMsg
							._MajorSendFailure(prgCtx, transmittal, errMsg)
						end	
						
						TRANSMITTAL::DeliveryMethod::EmailMethods._CleanAttachments( attachments )
						
					end // if recipients length
				
				else
					errMsg = [TRANSMITTAL_ERRMSG.CouldNotConnectToMailServer]
					._MajorSendFailure(prgCtx, transmittal, errMsg)
				end
			end
			
			if (ok)
				/////////////////////////////////////////////////////////////////
				// Apply permissions to all compound
				/////////////////////////////////////////////////////////////////
				for doc in docs
					List compoundNewRightsList = {}
					List compoundRightKey
					for compoundRightKey in Assoc.Keys(compoundNewRightsAssoc)
						if compoundRightKey[1] == doc.Node.pID
							compoundNewRightsList = {@compoundNewRightsList, compoundNewRightsAssoc.(compoundRightKey)}
						end
					end
					status = llcompound.NodeRightsUpdate( doc.Node, compoundNewRightsList )
					if ( !status.OK )
						ok = FALSE
						errMsg = "Could not apply permissions to compound " + doc.Name
						._MajorSendFailure( prgCtx, transmittal, errMsg )
					end
					//update permissions for all children
					List docChildren = ._GetListAllSubNodeIDs(prgCtx, doc.Node.pID)
					Integer docChildrenID
					for docChildrenID in docChildren
						docOriginal = DAPI.GetNodeByID(dapiCtx.fSession, docChildrenID)
						if isError(docOriginal) 
							ok = FALSE
							errMsg = "Could not apply permissions to document ID=" + Str.String(docChildrenID) + ". " + Str.String(docOriginal)
							._MajorSendFailure( prgCtx, transmittal, errMsg )
						end
						status = lldocument.NodeRightsUpdate( docOriginal, compoundNewRightsList )
						if ( !status.OK )
							ok = FALSE
							errMsg = "Could not apply permissions to document " + docOriginal.pName + "(" + Str.String(docChildrenID) + ")"
							._MajorSendFailure( prgCtx, transmittal, errMsg )
						end
					end
				end
			end
			
			if ( IsUndefined( rtnval.OK ) )
				rtnval.OK = ok
				rtnval.ErrMsg = errMsg
			end
			
			return .returnRes( prgCtx, rtnval, cacheId, cacheResult, events )
		end
	endscript
	
	function assoc returnRes( object prgCtx, assoc rtnval, integer cacheId, assoc cacheResult, assoc events )
		
		if(rtnval.ErrMsg == '')
			RecArray.AddRecord( events.DDMTasks, {.fKey, Date.Now(), [TRANSMITTAL_HTMLLABEL.TaskSendfinish] } )
		else
			RecArray.AddRecord( events.DDMTasks, { .fKey, Date.Now(), rtnval.ErrMsg } )
		end
		if cacheResult.ok and IsDefined(cacheResult.ObjectValue) AND IsFeature(cacheResult.ObjectValue, 'Events')
			cacheResult.ObjectValue.Events = events
			$LLIApi.CacheUtil.Update( prgCtx, cacheId, cacheResult.ObjectValue )
		end
		return rtnval
	end
	
	override function void __Init()
		
		if ( .fEnabled )
			
			$Transmittal.DeliveryMethodSubsystem.RegisterItem( this, .fKey )
			
		end
	end
	
	function string getErrorAsString(assoc err)
		
		string res = ''
		dynamic e
		for e in err.errorList
			res += Str.format("%1;", e.errMsg)
		end
		
		return res
	end
	
	function void _fillNewRigtsAssoc(list docs, list llusers, assoc currentRightsAssoc, assoc newRightsAssoc, Integer permissionMask)
		Dynamic compound
		Integer j, k
		Boolean found
		for compound in docs
			for j = 1 to Length(llusers)
				if Assoc.IsKey(newRightsAssoc, {compound.Node.pID, llusers[j].ID})
					//compare perms and change
					//if newRightsAssoc.({compound.Node.pID, llusers[j].ID}).Permissions < permissionMask
						newRightsAssoc.({compound.Node.pID, llusers[j].ID}).Permissions = newRightsAssoc.({compound.Node.pID, llusers[j].ID}).Permissions | permissionMask
					//end
				else
					
					found = FALSE
					for k = 1 to length(currentRightsAssoc.(compound.Node.pID).Rights)
						if currentRightsAssoc.(compound.Node.pID).Rights[k].RightID == llusers[j].ID
							//we already have some permissions and we need check it
							//if currentRightsAssoc.(compound.Node.pID).Rights[k].Permissions < permissionMask
								// we need to replace old permissions to new more powerful ones
								newRightsAssoc.({compound.Node.pID, llusers[j].ID}) = Assoc.CreateAssoc()
								newRightsAssoc.({compound.Node.pID, llusers[j].ID}).Type = $LLIApi.UpdateRightAddReplace
								newRightsAssoc.({compound.Node.pID, llusers[j].ID}).PermType = currentRightsAssoc.(compound.Node.pID).Rights[k].PermType
								newRightsAssoc.({compound.Node.pID, llusers[j].ID}).RightID = llusers[j].ID
								newRightsAssoc.({compound.Node.pID, llusers[j].ID}).Permissions = currentRightsAssoc.(compound.Node.pID).Rights[k].Permissions | permissionMask //TODO TEM maybe replace old permissions?
							//else
								// do nothing, we already have permissions
							//end
							found = TRUE
							break								
						end
					end
					if (!found)
						//we have not permissions and need add new
						newRightsAssoc.({compound.Node.pID, llusers[j].ID}) = Assoc.CreateAssoc()
						newRightsAssoc.({compound.Node.pID, llusers[j].ID}).Type = $LLIAPI.UpdateRightAddReplace
						newRightsAssoc.({compound.Node.pID, llusers[j].ID}).PermType = DAPI.PERMTYPE_ACL
						newRightsAssoc.({compound.Node.pID, llusers[j].ID}).RightID = llusers[j].ID
						newRightsAssoc.({compound.Node.pID, llusers[j].ID}).Permissions = permissionMask
					end
				
					 
				end
			end
		end
				
	end
	
	function List _GetListAllSubNodeIDs( Object prgCtx, Integer id)
		
		Object		dbConnect		=	prgCtx.fDbConnect
		CAPICONNECT	LLConnect		=	dbConnect.fConnection
		List 		ret				= 	{}
		Dynamic		dbResults, item
		//String		query			=	"select t.DataID from DTreeAncestors t where t.AncestorID = :A1 and t.DataID <> :A2 and t.DataID > 0"
		
		string query	=	"select t.DataID from DTreeAncestors t " + \
							"inner join DTreeCore c on c.DataID = t.DataID and c.Deleted = 0 " + \
							"where t.AncestorID = %1 and t.DataID <> %1 and t.DataID > 0 " + \
							"and c.OwnerID = -2000 and c.SubType = 144"
		query = str.format( query, id ) 
		if ( dbConnect.StartTrans() )
			//dbResults = CAPI.Exec( LLConnect, query, id, id )\
			dbResults = CAPI.Exec( LLConnect, query )
			dbConnect.EndTrans( IsNotError( dbResults ) )
		end
		
		if ( IsNotError( dbResults ) && Length( dbResults ) > 0 )
			for item in dbResults
				/*node = DAPI.GetNodeByID( Ses, DAPI.BY_DATAID, item.DataID )
				if ( IsNotError( node ) && IsDefined( node ) )
					Ret = {@Ret, node}
				end
				*/
				Ret = {@Ret, item.DataID}
			end
		else
			Ret = {}
		end
		
		return Ret
	end
end