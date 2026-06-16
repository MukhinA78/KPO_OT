package KPODOCEXTENSION::Utils

public object BulkUtils inherits KPODOCEXTENSION::KpodocextensionRoot
	
	private function assoc processBulkuploadPackage(object prgCtx, integer packageId, boolean isCheckOnly, boolean new = false)
		
		DAPINODE pkgNode = DAPI.getNodeByID(prgCtx.DSession().fSession, packageId)
		if(isError(pkgNode))
			return prgCtx.DSession().checkError(pkgNode)
		end
		
		//search for csv
		dynamic status = .getCSVFromPackage(prgCtx, pkgNode)
		if !status.ok
			return status
		end
		DAPINODE csvNode = status.csvNode
		
		//download csv
		DAPIVERSION csvVers = DAPI.GetVersion(csvNode, DAPI.VERSION_GET_CURRENT)
		if isError(csvVers)
			status = prgCtx.DSession().checkError(csvVers)
			status.errMsg = .getErrorAsString(status)
			return status
		end
		string uuid = KPOEXCELUTILS::Root::Utils.newUUID()
		string fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
		status = DAPI.FetchVersion(csvVers, fmpath)
		if isError(status)
			status = prgCtx.DSession().checkError(csvVers)
			status.errMsg = .getErrorAsString(status)
			return status
		end
		
		//process bulk upload
		assoc res
		if new
			 res = .processBulkuploadFileNew(prgCtx, fmpath, pkgNode, isCheckOnly)	
		else
			 res = .processBulkuploadFile(prgCtx, fmpath, pkgNode, isCheckOnly)	
		end
		File.Delete(fmpath)
		if !(new)
			if not isCheckOnly and res.errorCount == 0
				if res.holdPackage
					string templateName = Str.Lower(csvNode.pName)
					templateName = Str.ReplaceAll(templateName, 'template', 't2mplate')
					assoc resAssoc = $LLIAPI.LLNodeSubsystem.GetItem(csvNode.pSubType).NodeRename(csvNode, templateName)
					if resAssoc.ok
						resAssoc = .getCSVFromPackage(prgCtx, pkgNode)
						if !resAssoc.ok
							res.holdPackage = false
						end
					else
						res.holdPackage = false
					end
				end
				if not res.holdPackage
					status = .movePackageTo(prgCtx, pkgNode, 'Processed', res)
					if !status.ok
						return status
					end
				end
			end
		end
		return res
	end
	
	function assoc getCSVFromPackage(object prgCtx, DAPINode pkgNode)
		
		assoc res
		string sqlStr = " select [DataID] from DTree where [ParentID]=%1 and Deleted=0 and lower(Name) like ('%%template%%.xlsx') order by [Name]"
		sqlStr = str.format( sqlStr, pkgNode.pID) 
		res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr)
		DAPINODE csvNode
		if( !res.ok )
			return res
		end
		if( res.ok && Length( res.data ) > 0 )
			csvNode = DAPI.getNodeById(prgCtx.DSession().fSession, res.data[1].DataID )
			res.ok = true
			res.csvNode = csvNode
			return res
		else
			res.ok = false
			res.errMsg = "Could not find xlsx file"
			return res
		end
		/*
		list l = DAPI.ListSubNodes(pkgNode, " lower(Name) like '%template%.xlsx'")
		//list l = DAPI.ListSubNodes(pkgNode, " lower(Name) like ('%template%.xlsx') order by [Name]")
		if(isError(l))
			return prgCtx.DSession().checkError(l)
		end
		
		if(length(l)==0)
			res.ok = false
			res.errMsg = "Could not find xlsx file"
			return res
		end
		
		res.ok = true
		res.csvNode = l[1]
		return res
		*/
	end
	
	function string getErrorAsString(assoc err)
		
		string res = ''
		dynamic e
		for e in err.errorList
			res += Str.format("%1;", e.errMsg)
		end
		
		return res
	end
	
	private function assoc movePackageTo(object prgCtx, DAPINODE pkgNode, string folderName, assoc pkgStatus)
		
		assoc res
		list attrNames = pkgStatus.attrs
		list recStatus = pkgStatus.processStatus
		string uuid = KPOEXCELUTILS::Root::Utils.newUUID()
		string fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
		file f = File.Open(fmpath, File.WriteMode)
		if(isError(f))
			dynamic d = f
			res.ok = false
			res.errMsg = Error.ErrorToString(d)
			return res
		end
		File.Write(f, Str.Catenate(attrNames,",") + 'STATUS')
		attrNames = {@attrNames, 'status'}
		dynamic row
		dynamic attrName
		for row in recStatus
			string s = ''
			for attrName in attrNames
				if Str.lower(attrName) != 'status'
					s += Str.format('%1,', row.(attrName))
				else
					if(row.(attrName).ok)
						s += 'ok,'
					else
						s += Str.format("%1,", row.(attrName).errMsg)
					end
				end
			end
			File.Write(f,s)
		end
		File.close(f)
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem($TypeDocument)
		if IsNotError(llNode) and IsDefined(llNode) 
			res = llNode.NodeAlloc(pkgNode, Str.format("status %1.txt", Date.DateToString(Date.now(), '%Y-%m-%d %H-%M-%S')))
			if res.ok
				res = llNode.NodeCreate(res.node, pkgNode)
				if(!res.ok)
					return res
				end
				DAPIVERSION vers = DAPI.AllocVersion(prgCtx.DSession().fSession)
				DAPI.AddVersion(res.node, vers, '', fmpath)
			end
		end
		File.delete(fmpath)
		string query
		query = "select DataID from DTreeCore "+\
				" where ParentID=( "+\
				" select dtp1.ParentID "+\
				" from DTree dt "+\
				" inner join DTreeCore dtp1 on dtp1.DataID=dt.ParentID "+\
				" where dt.DataID=:p) and lower(Name)=:p"
		dynamic dbr
		dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query, pkgNode.pId, Str.lower(folderName))
		if(isError(dbr))
			return prgCtx.fDBConnect.checkError()
		end
		if(length(dbr)==0)
			res.ok = true
			return res
		end
		llNode = $LLIAPI.LLNodeSubsystem.GetItem(pkgNode.pSubtype)
		DAPINODE dstNode = DAPI.getNodeByID(prgCtx.DSession().fSession,dbr[1].DataID)
		if(isError(dstNode))
			return prgCtx.DSession().checkError(dstNode)
		end
		
		query = "select * from DTreeCore D " + \
				"inner join DTreeAncestors A on D.DataID = A.DataID " + \ 
				"where A.AncestorID = :A1 and D.SubType = 144 and D.Deleted = 0 and not D.Name like 'status%.txt' " + \
					"and not lower(D.Name) like '%template%.xlsx' and not lower(D.Name) like '%t2mplate%.xlsx'"
		dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query, pkgNode.pId)
		if(isError(dbr))
			return prgCtx.fDBConnect.checkError()
		end
		
		string newPkgName = Str.format("%1 %2", pkgNode.pName, Date.DateToString(Date.Now(), '%d-%b-%Y %H-%M'))
		if(length(dbr)==0)
			res = llnode.NodeMove(pkgNode, dstNode, newPkgName)
			return res
		else
			DAPINODE packagesNode = DAPI.GetNodeByID(prgCtx.DSession().fSession, pkgNode.pParentID)
			String packageName = pkgNode.pName
			res = llnode.NodeMove(pkgNode, dstNode, newPkgName)
			res = llnode.NodeCopy(pkgNode, packagesNode, DAPI.COPY_DST_PERMS, packageName)
			DAPINODE newPackageNode = res.newNode	
		
			//Send notification
			Assoc sessionSMTP 
			CAPICONNECT	capiConn	= prgCtx.fDBConnect.fConnection	// capi connection variable
			Assoc config = $LLAgent.Utils.ConfigLoad( capiConn, 100 )	
			//String sender = config.DftMsgFromAddress
			String sender = $KPONOTIFICATIONS.Utils.getFieldFromForNotify()
			RecArray status
			Assoc template
			String subject
			String body
			String docsHTML = ''
			Record r
			RecArray User
			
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
				status = CAPI.Exec(capiConn, "select * from SSEmailTemplates where TemplateID = 'DocumentsUnprocessed'")
				if IsNotError(status) && Length (status) > 0
					template = Assoc.FromRecord(status[1])
				else
					res.ok = false
					res.errMsg = 'Could not get Notification Template'
					return res
				end	
				
				subject = Str.Replace(template.Subject, '%Package%', newPackageNode.pName)
				
				for r in dbr
					docsHTML += r.Name + '<br />'
				end
				
				User = UAPI.GetUserByID(prgCtx.fUSession.fSession, prgCtx.fUSession.fUserId)
				
				body = Str.Replace(template.Message, '%PackageLink%', '<a href="' + config.URL + '/open/' + Str.String(newPackageNode.pID) + '">' + newPackageNode.pName + '</a>')
				body = Str.Replace(body, '%documents%', docsHTML)
										
				Dynamic emailresult = KERNEL::MailUtils.SendMail(
			      		  prgCtx,
			      		  sessionSMTP.mailSession,\
			              { User[1].MailAddress },\
			              sender,\
			              subject,\
			              body,\
			              undefined,\
			              'text/html',\
			              undefined,\
			              undefined,\
			              undefined,\
			              undefined )							
				
				if !(IsFeature(emailresult, 'OK') && emailresult.OK)
					res.ok = false
					res.errMsg = emailresult.errmsg
					return res
				end
			end
			
			return res
		end
		
		return res
	end
	
	function assoc processBulkuploadFile(object prgCtx, string filePath, DAPINODE pkgNode, boolean checkMode)
		
		assoc res
		assoc status
		object fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
		status = fileReader.openFile(filePath)
		if !status.ok
			return status
		end
		
		status = fileReader.readNextRow()
		if !status.ok
			return status
		end
		if isUndefined(status.row)
			res.ok = false
			res.errMsg = 'Empty File'
			return res
		end
		list l = status.row
		string docTypeCode = l[1]
		
		boolean setMode = (Str.Lower(l[2]) == 'set')
		boolean holdPackage = (Str.Lower(l[2]) == 'hold')
		res.docType = docTypeCode
		res.setMode = setMode
		res.holdPackage = holdPackage
		
		status = KPODOCEXTENSION::Utils::DocUtils.getDocInfoByDocCode(prgCtx, docTypeCode, false, false)
		if !status.ok
			return status
		end
		assoc docTypeInfo = status
		assoc docTypeAttrMap = status.docTypeAttrMap
		assoc templateInfo = status.templateInfo
		string docPathTemplate = templateInfo.Attr_Path
		string docTypeName = templateInfo.Attr_Description
		res.docTypeName = docTypeName
		
		// Ã�Â¡Ã‘â€¡Ã�Â¸Ã‘â€šÃ‘â€¹Ã�Â²Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â¸Ã�Â¼Ã�ÂµÃ�Â½Ã�Â° Ã�ÂºÃ�Â¾Ã�Â»Ã�Â¾Ã�Â½Ã�Â¾Ã�Âº
		status = fileReader.readNextRow()
		if !status.ok
			fileReader.closeFile()
			OS.Delete(fileReader)
			return status
		end
		if isUndefined(status.row)
			res.ok = false
			res.errMsg = 'No column names'
			fileReader.closeFile()
			OS.Delete(fileReader)
			return res
		end
		list recordAttrNames = status.row
		
		// Ã�Â¡Ã‘â€¡Ã�Â¸Ã‘â€šÃ‘â€¹Ã�Â²Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â´Ã�Â°Ã�Â½Ã�Â½Ã‘â€¹Ã�Âµ Ã�ÂºÃ�Â¾Ã�Â»Ã�Â¾Ã�Â½Ã�Â¾Ã�Âº
		status = fileReader.readNextRow()
		if !status.ok
			fileReader.closeFile()
			OS.Delete(fileReader)
			return status
		end
		
		list processStatus = {}
		boolean ok
		integer row = 3
		integer errCount = 0
		string cDocNumber = ''
		string cRevision = ''
		string cGroupKey = ''
		assoc  cGroup
		boolean isNewGroup
		boolean isRegisterNewDoc
		assoc groupMap
		assoc newDocuments
		assoc newDocumentsRevisions
		integer rowNum = 0
		integer setCount = 0
		
		while isDefined(status.row)
			
			rowNum += 1
			assoc docType = docTypeInfo
			ok = true
			l = status.row
			
			// Ã�ï¿½Ã‘â€šÃ‘â‚¬Ã�Â¸Ã�Â±Ã‘Æ’Ã‘â€šÃ‘â€¹ Ã�Â¾Ã‘â€šÃ�Â´Ã�ÂµÃ�Â»Ã‘Å’Ã�Â½Ã�Â¾Ã�Â¹ Ã‘ï¿½Ã‘â€šÃ‘â‚¬Ã�Â¾Ã�ÂºÃ�Â¸
			assoc rec = KPODOCEXTENSION::Utils::DocUtils.getAttrValuesMap(recordAttrNames, l, docTypeAttrMap)
			rec.status = Assoc.CreateAssoc()
			processStatus = {@processStatus, rec}
			
			// Ã�Å¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã‘ï¿½Ã�ÂµÃ�Â¼ Ã�Â½Ã�Â°Ã�Â»Ã�Â¸Ã‘â€¡Ã�Â¸Ã�Âµ Ã�Â¾Ã�Â±Ã‘ï¿½Ã�Â·Ã�Â°Ã‘â€šÃ�ÂµÃ�Â»Ã‘Å’Ã�Â½Ã‘â€¹Ã‘â€¦ Ã�Â°Ã‘â€šÃ‘â‚¬Ã�Â¸Ã�Â±Ã‘Æ’Ã‘â€šÃ�Â¾Ã�Â²
			string docPath = KPODOCEXTENSION::Utils::DocUtils.replaceTags(docPathTemplate, rec, docTypeAttrMap, prgCtx)
			if isUndefined(docPath)
				ok = false
				rec.status.errMsg = "Problem to get document path. Check required attributes."
			end
			
			// Ã�Å¸Ã�Â¾Ã�Â»Ã‘Æ’Ã‘â€¡Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â¸Ã�Â· Ã‘Ë†Ã�Â°Ã�Â±Ã�Â»Ã�Â¾Ã�Â½Ã�Â° Ã�Â·Ã�Â°Ã�Â³Ã�Â¾Ã�Â»Ã�Â¾Ã�Â²Ã�Â¾Ã�Âº Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€šÃ�Â°
			if IsFeature(rec, [KPODOCEXTENSION_ATTRNAME.CompleteNumber])
				rec.TITLE = rec.([KPODOCEXTENSION_ATTRNAME.CompleteNumber])
				if IsFeature(rec, 'Book Name')
					string bookName = rec.('Book Name')
					if IsDefined(bookName) and Length(bookName) > 0
						rec.TITLE = Str.format("%1:%2 %3", rec.TITLE, rec.TITLE, bookName)
					end
				end
			else
				rec.TITLE = rec.([KPODOCEXTENSION_ATTRNAME.SupplierDocnumber])
			end
			if IsUndefined(rec.TITLE)
				rec.TITLE = Str.Format("%1_%2_%3", Date.Systime(), pkgNode.pName, rowNum)
			end
			
			// Ã�Å¸Ã�Â¾Ã�Â»Ã‘Æ’Ã‘â€¡Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â¸Ã�Â· Ã‘Ë†Ã�Â°Ã�Â±Ã�Â»Ã�Â¾Ã�Â½Ã�Â° Ã�Â¿Ã‘Æ’Ã‘â€šÃ‘Å’ Ã�Âº Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€šÃ‘Æ’
			string docUniqKey = isDefined(rec.OBJECT_ID) ? Str.format("%1", rec.OBJECT_ID) : Str.format("%1:%2", docPath, rec.TITLE)
			if isDefined(rec.OBJECT_ID)
				if type(rec.OBJECT_ID) == StringType
					rec.OBJECT_ID = Str.StringToInteger(rec.OBJECT_ID)
				end
				rec.DocumentPath = undefined
			else
				rec.DocumentPath = docUniqKey
			end
			
			// Ã�Å¸Ã�Â¾Ã�Â»Ã‘Æ’Ã‘â€¡Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â¸Ã�Â· Ã‘Ë†Ã�Â°Ã�Â±Ã�Â»Ã�Â¾Ã�Â½Ã�Â° Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã‘Å½ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€šÃ�Â°
			string revision = undefined
			if IsFeature(rec, [KPODOCEXTENSION_ATTRNAME.Revision]) and IsDefined(rec.([KPODOCEXTENSION_ATTRNAME.Revision]))
				revision = rec.([KPODOCEXTENSION_ATTRNAME.Revision])
				if IsFeature(rec, [KPODOCEXTENSION_ATTRNAME.RevisionNumber]) and IsDefined(rec.([KPODOCEXTENSION_ATTRNAME.RevisionNumber]))
					revision += rec.([KPODOCEXTENSION_ATTRNAME.RevisionNumber])
				end
			end
			string revisionCode = revision
			
			// Ã�Å¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã‘ï¿½Ã�ÂµÃ�Â¼ Ã�Â² Ã‘Ë†Ã�Â°Ã�Â±Ã�Â»Ã�Â¾Ã�Â½Ã�Âµ Ã�ÂºÃ�Â¾Ã‘â‚¬Ã‘â‚¬Ã�ÂµÃ�ÂºÃ‘â€šÃ�Â½Ã‘â€¹Ã�Â¹ Ã‘â€žÃ�Â¾Ã‘â‚¬Ã�Â¼Ã�Â°Ã‘â€š Ã‘ï¿½Ã�Â¸Ã�ÂºÃ�Â²Ã�ÂµÃ�Â½Ã‘ï¿½Ã�Â°
			string seqNum = undefined
			if IsFeature(rec, [KPODOCEXTENSION_ATTRNAME.SequenceNumber]) and IsDefined(rec.([KPODOCEXTENSION_ATTRNAME.SequenceNumber]))
				seqNum = rec.([KPODOCEXTENSION_ATTRNAME.SequenceNumber])
				if docTypeCode in {"CON1", "VEN"}
					if Length(seqNum) != 5 or Str.Spn(Str.Upper(seqNum[1]), 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') != 1
						ok = false
						rec.status.errMsg = "Invalid sequence number. It should be in format 'X0001' where 'X' - is any letter, '0001' - any number."
					end
					if Length(seqNum) != 5 or IsUndefined(Str.StringToInteger(seqNum[2:]))
						ok = false
						rec.status.errMsg = "Invalid sequence number. It should be in format 'X0001' where 'X' - is any letter, '0001' - any number."
					end
				else
					if Length(seqNum) != 5 or IsUndefined(Str.StringToInteger(seqNum))
						ok = false
						rec.status.errMsg = "Invalid sequence number. It should be in format '00001' where '00001' - any number."
					end
				end
			end
			
			// Ã�â€™Ã‘â€¹Ã‘â€¡Ã�Â¸Ã‘ï¿½Ã�Â»Ã�ÂµÃ�Â½Ã�Â¸Ã‘ï¿½ Ã�Â½Ã�Â°Ã‘â€¡Ã�Â°Ã�Â»Ã�Â° Ã�Â½Ã�Â¾Ã�Â²Ã�Â¾Ã�Â¹ Ã�Â³Ã‘â‚¬Ã‘Æ’Ã�Â¿Ã�Â¿Ã‘â€¹ Ã�Â·Ã�Â°Ã�Â¿Ã�Â¸Ã‘ï¿½Ã�ÂµÃ�Â¹ Ã�Â² Ã‘â€žÃ�Â°Ã�Â¹Ã�Â»Ã�Âµ
			isNewGroup = (docUniqKey != cDocNumber) or (revisionCode != cRevision)
			if isNewGroup
				cDocNumber = docUniqKey
				cRevision = revisionCode
				cGroupKey = Str.format("%1_%2", docUniqKey, cRevision)
				cGroup = Assoc.CreateAssoc()
				cGroup.rowNum = rowNum
			end
			if !isNewGroup and !cGroup.status.ok
				ok = false
				rec.status.errMsg = Str.format("See error in %1 row", cGroup.rowNum)
			end
			
			// Ã�Å¾Ã�Â¿Ã‘â‚¬Ã�ÂµÃ�Â´Ã�ÂµÃ�Â»Ã‘ï¿½Ã�ÂµÃ�Â¼ Ã‘â‚¬Ã�ÂµÃ�Â¶Ã�Â¸Ã�Â¼: set revision, create revision
			if ok
				if isNewGroup
					setMode = (Str.Lower(rec.mode) == 'set')
					cGroup.setMode = setMode
				else
					//Ã�Â´Ã�Â»Ã‘ï¿½ Ã�Â²Ã‘ï¿½Ã�ÂµÃ‘â€¦ Ã‘ï¿½Ã‘â€šÃ‘â‚¬Ã�Â¾Ã�Âº Ã�Â³Ã‘â‚¬Ã‘Æ’Ã�Â¿Ã�Â¿Ã‘â€¹ Ã‘â‚¬Ã�ÂµÃ�Â¶Ã�Â¸Ã�Â¼ Ã�Â¾Ã�Â¿Ã‘â‚¬Ã�ÂµÃ�Â´Ã�ÂµÃ�Â»Ã‘ï¿½Ã�ÂµÃ‘â€šÃ‘ï¿½Ã‘ï¿½ Ã�Â¿Ã�ÂµÃ‘â‚¬Ã�Â²Ã�Â¾Ã�Â¹ Ã‘ï¿½Ã‘â€šÃ‘â‚¬Ã�Â¾Ã�ÂºÃ�Â¾Ã�Â¹
					setMode = cGroup.setMode //groupMap.(cGroup).setMode
				end
				if cGroup.setMode
					setCount = setCount + 1
				end
			end
			if ok
				if isDefined(rec.OBJECT_ID) and (type(rec.OBJECT_ID) == StringType) and IsUndefined(Str.stringToInteger(rec.OBJECT_ID))
					ok = false
					rec.status.errMsg = "OBJECT_ID must be a number."
				end
			end
			
			// Ã�Å¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã‘ï¿½Ã�ÂµÃ�Â¼ Ã�Â½Ã�Â°Ã�Â»Ã�Â¸Ã‘â€¡Ã�Â¸Ã�Âµ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€šÃ�Â°
			DAPINODE docNode = undefined
			if ok and isNewGroup
				
				// Ã�Å¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã�ÂºÃ�Â°, Ã�Â½Ã�Âµ Ã‘ï¿½Ã�Â¾Ã�Â·Ã�Â´Ã�Â°Ã�Â½ Ã�Â»Ã�Â¸ Ã‘ï¿½Ã‘â€šÃ�Â¾Ã‘â€š Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€š Ã‘â‚¬Ã�Â°Ã�Â½Ã�ÂµÃ�Âµ Ã‘ï¿½Ã‘â€šÃ�Â¸Ã�Â¼ Ã�Â¶Ã�Âµ Ã�Â¿Ã�Â°Ã�ÂºÃ�ÂµÃ‘â€šÃ�Â¾Ã�Â¼. Ã�â€¢Ã‘ï¿½Ã�Â»Ã�Â¸ Ã‘ï¿½Ã‘â€šÃ�Â¾ Ã�Â½Ã�Âµ Ã‘â‚¬Ã�ÂµÃ�Â¶Ã�Â¸Ã�Â¼ Ã�Â¿Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã�ÂºÃ�Â¸ Ã�Â¿Ã�Â°Ã�ÂºÃ�ÂµÃ‘â€šÃ�Â°, Ã‘â€šÃ�Â¾ Ã�Â²Ã‘ï¿½Ã�ÂµÃ�Â³Ã�Â´Ã�Â° Ã�Â¸Ã‘â€°Ã�ÂµÃ�Â¼ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€š Ã�Â² Ã‘ï¿½Ã�Â¸Ã‘ï¿½Ã‘â€šÃ�ÂµÃ�Â¼Ã�Âµ
				if !newDocuments.(docUniqKey) //Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€š Ã�Â½Ã�Âµ Ã‘ï¿½Ã�Â¾Ã�Â·Ã�Â´Ã�Â°Ã�Â½ Ã‘ï¿½Ã‘â€šÃ�Â¸Ã�Â¼ Ã�Â¿Ã�Â°Ã�ÂºÃ�ÂµÃ‘â€šÃ�Â¾Ã�Â¼
					
					if isDefined(rec.OBJECT_ID)
						status = KPODOCEXTENSION::Utils::DocUtils.getNodeByID(prgCtx, rec.OBJECT_ID)
					else
						status = KPODOCEXTENSION::Utils::DocUtils.getNodeByPath(prgCtx, templateInfo.Attr_RootID, docUniqKey)
					end
					if !status.ok
						if status.isNotRegistered and !setMode and isNewGroup /*and isDefined(revisionCode)*/ //Ã�ÂµÃ‘ï¿½Ã�Â»Ã�Â¸ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€š Ã�Â½Ã�Âµ Ã�Â·Ã�Â°Ã‘â‚¬Ã�ÂµÃ�Â³Ã�Â¸Ã‘ï¿½Ã‘â€šÃ‘â‚¬Ã�Â¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�Â°Ã�Â½ Ã�Â² Ã‘ï¿½Ã�Â¸Ã‘ï¿½Ã‘â€šÃ�ÂµÃ�Â¼Ã�Âµ Ã�Â¸ Ã‘Æ’ Ã�Â½Ã�Â°Ã‘ï¿½ Ã‘ï¿½Ã�Â¾Ã�Â·Ã�Â´Ã�Â°Ã�Â½Ã�Â¸Ã�Âµ Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã�Â¸ Ã�Â¸ Ã‘ï¿½Ã‘â€šÃ�Â¾ Ã�Â¿Ã�ÂµÃ‘â‚¬Ã�Â²Ã�Â°Ã‘ï¿½ Ã‘ï¿½Ã‘â€šÃ‘â‚¬Ã�Â¾Ã�ÂºÃ�Â° Ã�Â³Ã‘â‚¬Ã‘Æ’Ã�Â¿Ã�Â¿Ã‘â€¹
							isRegisterNewDoc = true //Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€š Ã�Â½Ã�Â°Ã�Â´Ã�Â¾ Ã�Â·Ã�Â°Ã‘â‚¬Ã�ÂµÃ�Â³Ã�Â¸Ã‘ï¿½Ã‘â€šÃ‘â‚¬Ã�Â¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�Â°Ã‘â€šÃ‘Å’
							docNode = undefined
							if checkMode //Ã�ÂµÃ‘ï¿½Ã�Â»Ã�Â¸ Ã‘ï¿½Ã‘â€šÃ�Â¾ Ã�Â½Ã�Âµ Ã‘â‚¬Ã�ÂµÃ�Â¶Ã�Â¸Ã�Â¼ Ã�Â¿Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã�ÂºÃ�Â¸, Ã‘â€šÃ�Â¾ Ã�Â½Ã�Âµ Ã�Â·Ã�Â°Ã�Â¿Ã�Â¾Ã�Â¼Ã�Â¸Ã�Â½Ã�Â°Ã�ÂµÃ�Â¼ Ã‘â€¡Ã‘â€šÃ�Â¾ Ã�Â±Ã‘â€¹Ã�Â»Ã�Â¾ Ã‘ï¿½Ã�Â¾Ã�Â´Ã�Â°Ã�Â½Ã�Â¾ Ã�Â¿Ã�Â°Ã�ÂºÃ�ÂµÃ‘â€šÃ�Â¾Ã�Â¼ Ã�Â² Ã�Â¿Ã�Â°Ã�Â¼Ã‘ï¿½Ã‘â€šÃ�Â¸ Ã�Â° Ã�Â²Ã‘ï¿½Ã�ÂµÃ�Â³Ã�Â´Ã�Â° Ã�Â¸Ã‘â€°Ã�ÂµÃ�Â¼ Ã�Â² Ã‘ï¿½Ã�Â¸Ã‘ï¿½Ã‘â€šÃ�ÂµÃ�Â¼Ã�Âµ 
								newDocuments.(docUniqKey) = true
								newDocumentsRevisions.(cGroupKey) = true
							end
						else //Ã�ÂµÃ‘ï¿½Ã�Â»Ã�Â¸ Ã�Â¾Ã‘Ë†Ã�Â¸Ã�Â±Ã�ÂºÃ�Â° Ã�Â¿Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã�ÂºÃ�Â¸ Ã�Â¸Ã�Â»Ã�Â¸ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€š Ã�Â½Ã�Âµ Ã�Â·Ã�Â°Ã‘â‚¬Ã�ÂµÃ�Â³Ã�Â¸Ã‘ï¿½Ã‘â€šÃ‘â‚¬Ã�Â¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�Â°Ã�Â½
							ok = false
							rec.status = status
						end
					else
						docNode = status.node
						cGroup.docNode = docNode
						isRegisterNewDoc = false
					end
				else
					isRegisterNewDoc = false
				end
			end
			if ok and !isNewGroup
				docNode = cGroup.docNode
			end
			rec.docNode = docNode
			
			// Ã�Â¤Ã�Â°Ã�Â¹Ã�Â» Ã�Â¼Ã�Â¾Ã�Â¶Ã�ÂµÃ‘â€š Ã�Â±Ã‘â€¹Ã‘â€šÃ‘Å’ Ã�Â½Ã�Âµ Ã�Â¿Ã�ÂµÃ‘â‚¬Ã�ÂµÃ�Â´Ã�Â°Ã�Â½
			string fileName = rec.FILE_NAME
			if fileName == ''
				fileName = undefined
			end
			
			// Ã�Å¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã‘ï¿½Ã�ÂµÃ�Â¼ Ã�Â½Ã�Â°Ã�Â»Ã�Â¸Ã‘â€¡Ã�Â¸Ã�Âµ Ã‘â€žÃ�Â°Ã�Â¹Ã�Â»Ã�Â° (Ã�Â² Ã�Â¿Ã�Â°Ã�ÂºÃ�ÂµÃ‘â€šÃ�Âµ Ã‘â€žÃ�Â°Ã�Â¹Ã�Â» Ã�Â¼Ã�Â¾Ã�Â¶Ã�ÂµÃ‘â€š Ã�Â±Ã‘â€¹Ã‘â€šÃ‘Å’ Ã�Â²Ã�Â»Ã�Â¾Ã�Â¶Ã�ÂµÃ�Â½ Ã�Â² Ã‘ï¿½Ã‘â€šÃ‘â‚¬Ã‘Æ’Ã�ÂºÃ‘â€šÃ‘Æ’Ã‘â‚¬Ã‘Æ’ Ã�Â¿Ã�Â°Ã�Â¿Ã�Â¾Ã�Âº)
			dapinode fileNode = undefined
			if ok and isDefined(fileName) //and isDefined(revisionCode)
				list pathToFile = Str.Elements(fileName, '\')
				dapinode pChainNode = pkgNode
				string pChainElem
				for pChainElem in pathToFile
					status = KPODOCEXTENSION::Utils::DocUtils.getNodeByName(prgCtx, pChainElem, pChainNode)
					if !status.ok or isUndefined(status.node)
						ok = false
						rec.status.ok = false
						rec.status.errMsg = Str.format("File '%1' not found in package", fileName)
						break
					else
						pChainNode = status.node
					end
				end
				fileNode = pChainNode
			end
			
			/*
			if ok and isDefined(revisionCode) and isDefined(rec.revision) and (Str.trim(rec.revision) != '') and (rec.revision != rec.revision_code)
				ok = false
				rec.status.ok = false
				rec.status.errMsg = Str.format('Field "Revision" does not match field "REVISION_CODE"')
			end */
			/*
			if ok and !setMode and (isUndefined(rec.("Revision Date")) or (type(rec.("Revision Date")) == StringType and Str.trim(rec.("Revision Date")) == ""))
				ok = false
				rec.status = Assoc.createAssoc()
				rec.status.ok = false
				rec.status.errMsg = Str.format('You should fill "Revision Date"')
			end */
			
			// Check revision
			if ok and isDefined(revisionCode) and isNewGroup
				if checkMode and !setMode and newDocuments.(docUniqKey) and isDefined(groupMap.(cGroupKey))
					ok = false
					rec.status.ok = false
					rec.status.errMsg = Str.format("Revision '%1' is already created by this file for the document '%2'", cRevision, cDocNumber)
				elseif checkMode and !setMode and !newDocuments.(docUniqKey) and isDefined(groupMap.(cGroupKey))
					ok = false
					rec.status.ok = false
					rec.status.errMsg = Str.format("Revision '%1' is already created by this file for the document '%2'", cRevision, cDocNumber)
				elseif checkMode and !SetMode and newDocuments.(docUniqKey) and isUndefined(groupMap.(cGroupKey))
				
				//elseif checkMode && !SetMode && isDefined(groupMap.(cGroupKey))
				//	ok = false
				//	rec.status.ok = false
				//	rec.status.errMsg = Str.format("Revision '%1' is already created by this file  for the document '%2'",cRevision,cDocNumber)
				
				elseif checkMode and SetMode and newDocuments.(docUniqKey) and isDefined(groupMap.(cGroupKey)) //Ã�ÂµÃ‘ï¿½Ã�Â»Ã�Â¸
				elseif checkMode and SetMode and !newDocuments.(docUniqKey) and isDefined(groupMap.(cGroupKey)) //Ã�ÂµÃ‘ï¿½Ã�Â»Ã�Â¸
				elseif checkMode and SetMode and newDocuments.(docUniqKey) and isUndefined(groupMap.(cGroupKey))
					ok = false
					rec.status.ok = false
					rec.status.errMsg = Str.format("Revision '%1' does not exist for the document '%2'", cRevision, cDocNumber)
				else
					if !isRegisterNewDoc //Ã�ÂµÃ‘ï¿½Ã�Â»Ã�Â¸ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€š Ã‘â€šÃ�Â¾Ã�Â»Ã‘Å’Ã�ÂºÃ�Â¾ Ã‘ï¿½Ã�Â¾Ã�Â·Ã�Â´Ã�Â°Ã�ÂµÃ‘â€šÃ‘ï¿½Ã‘ï¿½, Ã‘â€šÃ�Â¾ Ã�Â¿Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã‘ï¿½Ã‘â€šÃ‘Å’ Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã‘Å½ Ã�Â½Ã�Âµ Ã�Â½Ã�Â°Ã�Â´Ã�Â¾, Ã‘â€š.Ã�Âº. Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã�Â¸ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€šÃ�Â° Ã�Â½Ã�ÂµÃ‘â€š
						status = KPODOCEXTENSION::Utils::DocUtils.checkRevision(prgCtx, docNode, revisionCode, setMode)
						if !status.ok
							ok = false
							rec.status = status
						else
							//-!!!-
							//--------------------------------------------------------------------------------
							/*
							if !status.isRevisionExists and !CheckMode
								status = $LLIAPI.ReleasePkg.ReleaseCreate(docNode, $TypeRelease, revisionCode)
								if !status.ok
									ok = false
									rec.status = status
								end
							end */
							//--------------------------------------------------------------------------------
						end
					end
				end
			end
			
			// Check node reservation
			/*
			boolean docNodeReserved
			cGroup.docNodeReserved = false
			if ok && isNewGroup
				docNodeReserved = (!isRegisterNewDoc && !prgCtx.USession().HasByPassPerm() && isDefined(docNode) && docNode.pReserved != DAPI.NODE_NOT_RESERVED)
				cGroup.docNodeReserved = docNodeReserved
			end
			if(ok && isNewGroup && docNodeReserved && (docNode.pReservedBy in userGroupsList) > 0)
				docNodeReserved = false
				cGroup.docNodeReserved = docNodeReserved
			end
			if ok && isNewGroup && cGroup.docNodeReserved && !setMode
				ok = false
				rec.status = Assoc.CreateAssoc()
				rec.status.ok = false
				rec.status.errMsg = "The document is reserved by project. Adding revision is not allowed."
			end */
			
			// Check attributes in the new group
			if ok and isNewGroup //and isDefined(revisionCode)
				status = KPODOCEXTENSION::Utils::DocUtils.checkAttrData(prgCtx, rec, docTypeAttrMap)
				if(!status.ok)
					ok = false
					rec.status = status
				end
			end
			
			// Ã�Å¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã‘ï¿½Ã�ÂµÃ�Â¼ Ã�Â½Ã�Â°Ã�Â»Ã�Â¸Ã‘â€¡Ã�Â¸Ã�Âµ Ã�Â²Ã�Â¾Ã‘â‚¬Ã�ÂºÃ�Â¿Ã�Â°Ã�ÂºÃ�Â° Ã�Â¸ Ã�ÂºÃ�Â½Ã�Â¸Ã�Â³Ã�Â¸ Ã�ÂµÃ‘ï¿½Ã�Â»Ã�Â¸ Ã�Â·Ã�Â°Ã�Â´Ã�Â°Ã�Â½Ã�Â° Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã‘ï¿½ Ã�Â¸ Ã‘ï¿½Ã‘â€šÃ�Â¾ Ã�Â¿Ã�ÂµÃ‘â‚¬Ã�Â²Ã‘â€¹Ã�Â¹ Ã‘ï¿½Ã�Â»Ã�ÂµÃ�Â¼Ã�ÂµÃ�Â½Ã‘â€š Ã�Â² Ã�Â³Ã‘â‚¬Ã‘Æ’Ã�Â¿Ã�Â¿Ã�Âµ Ã�Â·Ã�Â°Ã�Â¿Ã�Â¸Ã‘ï¿½Ã�ÂµÃ�Â¹
			//dynamic nWorkPack, nWorkBook
			string workPack = undefined
			string workBook = undefined
			integer workPackID = undefined
			integer workBookID = undefined
			if ok and isNewGroup and isDefined(revisionCode) and IsFeature(rec, 'Work Pack')
				workPack = rec.('Work Pack')
				workBook = rec.('Work Book')
				if IsUndefined(workPack) or workPack == ''
					ok = false
					rec.status = assoc{'ok': false, 'errMsg': 'Not found workpack number in bulk upload template'}
				elseif IsUndefined(workBook) or workBook == ''
					ok = false
					rec.status = assoc{'ok': false, 'errMsg': 'Not found workbook number in bulk upload template'}
				else
					workBook = Str.Format("%1 %2", workPack, workBook)
					string qText = Str.Format(
						"select tr.DataID as WorkPackID, bk.DataID as WorkBookID from DTree tr " + 
						"left join DTree pr on pr.DataID = tr.ParentID " + 
						"left join DTree bk on tr.DataID = bk.ParentID " + 
						"and bk.SubType = %2 and bk.Name = %4 " + 
						"where pr.SubType = %1 and tr.SubType = %2 " + 
						"and tr.Name = %3 and pr.Name != tr.Name", $TypeFolder, $TypeCompoundDoc, Str.SQLString(workPack), Str.SQLString(workBook)
					)
					dynamic dbr = Capi.exec(prgCtx.fDBConnect.fConnection, qText)
					if IsError(dbr)
						ok = false
						rec.status = assoc{'ok': false, 'errMsg': 'Failed to get workpack data by number'}
					elseif Length(dbr) == 0
						ok = false
						rec.status = assoc{'ok': false, 'errMsg': 'Failed to get workpack data by number'}
					elseif Length(dbr) > 1
						ok = false
						rec.status = assoc{'ok': false, 'errMsg': 'Found more than one workpack data by number'}
					else
						workPackID = dbr[1].WorkPackID
						workBookID = dbr[1].WorkBookID
					end
				end
			end
			
			// Ã�Å¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã�ÂºÃ�Â° Ã�ÂºÃ�Â»Ã�Â°Ã‘ï¿½Ã‘ï¿½Ã�Â° Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€šÃ�Â°
			if ok and isNewGroup and !isRegisterNewDoc and !newDocuments.(docUniqKey)
				status = KPODOCEXTENSION::Utils::DocUtils.checkDocumentSubclass(prgCtx, cGroup.docNode, docType)
				if(!status.ok)
					ok = false
					rec.status = status
				end
			end
			
			// Ã�â€�Ã�Â¾Ã�Â·Ã�Â°Ã�Â¿Ã�Â¾Ã�Â»Ã�Â½Ã‘ï¿½Ã�ÂµÃ�Â¼ Ã�Â°Ã�Â²Ã‘â€šÃ�Â¾Ã�Â·Ã�Â°Ã�Â¿Ã�Â¾Ã�Â»Ã�Â½Ã‘ï¿½Ã�ÂµÃ�Â¼Ã‘â€¹Ã�Âµ Ã�Â°Ã‘â€šÃ‘â‚¬Ã�Â¸Ã‘Æ’Ã�Â±Ã‘Æ’Ã‘â€šÃ‘â€¹
			/* -!!!-
			if ok and !SetMode and IsNewGroup
				rec.("ISSUED DATE") = Date.now();
				rec.("ISSUED BY") = prgCtx.fUSession.fUserId
			end */
			
			// Ã�â€¢Ã‘ï¿½Ã�Â»Ã�Â¸ Ã‘â‚¬Ã�ÂµÃ�Â¶Ã�Â¸Ã�Â¼ Ã�Â¿Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã�ÂºÃ�Â¸ Ã�Â¿Ã�Â°Ã�ÂºÃ�ÂµÃ‘â€šÃ�Â°, Ã‘â€šÃ�Â¾ Ã�Â·Ã�Â°Ã�Â¿Ã�Â¾Ã�Â¼Ã�Â¸Ã�Â½Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â²Ã‘ï¿½Ã�Âµ Ã�Â¾Ã�Â±Ã‘Å Ã�ÂµÃ�ÂºÃ‘â€šÃ‘â€¹ Ã�ÂºÃ�Â¾Ã‘â€šÃ�Â¾Ã‘â‚¬Ã‘â€¹Ã�Âµ Ã�Â¾Ã�Â±Ã‘â‚¬Ã�Â°Ã�Â±Ã�Â°Ã‘â€šÃ‘â€¹Ã�Â²Ã�Â°Ã�Â»Ã�Â¸Ã‘ï¿½Ã‘Å’ Ã�Â´Ã�Â°Ã�Â½Ã�Â½Ã‘â€¹Ã�Â¼ Ã�Â¿Ã�Â°Ã�ÂºÃ�ÂµÃ‘â€šÃ�Â¾Ã�Â¼ Ã�Â´Ã�Â»Ã‘ï¿½ Ã‘â€šÃ�Â¾Ã�Â³Ã�Â¾, 
			// Ã‘â€¡Ã‘â€šÃ�Â¾Ã�Â±Ã‘â€¹ Ã�Â¸Ã�Â¼Ã�ÂµÃ‘â€šÃ‘Å’ Ã�Â²Ã�Â¾Ã�Â·Ã�Â¼Ã�Â¾Ã�Â¶Ã�Â½Ã�Â¾Ã‘ï¿½Ã‘â€šÃ‘Å’ Ã�Â¿Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã�ÂºÃ�Â¸ Ã�Â¿Ã�Â¾Ã�Â²Ã‘â€šÃ�Â¾Ã‘â‚¬Ã�Â½Ã�Â¾Ã�Â³Ã�Â¾ Ã‘ï¿½Ã�Â¾Ã�Â·Ã�Â´Ã�Â°Ã�Â½Ã�Â¸Ã‘ï¿½ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€šÃ�Â°/Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã�Â¸ 
			// Ã�â€¢Ã‘ï¿½Ã�Â»Ã�Â¸ Ã‘ï¿½Ã‘â€šÃ�Â¾ Ã�Â±Ã�Â¾Ã�ÂµÃ�Â²Ã�Â¾Ã�Â¹ Ã‘â‚¬Ã�ÂµÃ�Â¶Ã�Â¸Ã�Â¼, Ã‘â€šÃ�Â¾ Ã�Â¿Ã‘â‚¬Ã�Â¾Ã�Â²Ã�ÂµÃ‘â‚¬Ã�ÂºÃ�Â¸ Ã�Â´Ã�Â¾Ã�Â»Ã�Â¶Ã�Â½Ã‘â€¹ Ã�Â¾Ã‘ï¿½Ã‘Æ’Ã‘â€°Ã�ÂµÃ‘ï¿½Ã‘â€šÃ�Â²Ã�Â»Ã‘ï¿½Ã‘â€šÃ‘Å’Ã‘ï¿½Ã‘ï¿½ Ã�Â¿Ã�Â¾ Ã�â€˜Ã�â€�
			if checkMode and isUndefined(groupMap.(cGroupKey))
				groupMap.(cGroupKey) = cGroup
			end
			
			// Process document ------------------------------------------------------------------------------
			//------------------------------------------------------------------------------------------------
			if ok and !checkMode
				
				DAPINODE n
				integer iteration
				boolean move
				
				// I. Ã�Å¸Ã�Â¾Ã�Â¼Ã�ÂµÃ‘â€¡Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â² Ã�Â°Ã‘Æ’Ã�Â´Ã�Â¸Ã‘â€šÃ�Âµ, Ã‘â€¡Ã‘â€šÃ�Â¾ Ã�Â½Ã�Â°Ã‘â€¡Ã�Â°Ã�Â»Ã�Â°Ã‘ï¿½Ã‘Å’ Ã�Â¾Ã�Â±Ã‘â‚¬Ã�Â°Ã�Â±Ã�Â¾Ã‘â€šÃ�ÂºÃ�Â° Ã�Â±Ã�Â°Ã�Â»Ã�ÂºÃ�Â¾Ã�Â¼
				if ok and IsDefined(docNode)
					status = $LLIAPI.AuditSubsystem.Audit(
						$AuditBulkUploadDocProcessStart,		// auditID
						prgCtx,									// prgCtx
						docNode,								// dataID
						docNode.pSubtype,						// subType
						prgCtx.USession().fUserId,				// userID
						Str.string(pkgNode.pId),				// value1
						undefined,								// value2
						undefined,								// valueKey
						undefined,								// when
						undefined,								// extraAuditInfo
						undefined,								// systemInfo
						undefined								// languageCode
					)
					if !status.ok
						ok = false
						rec.status = status
					end
				end
				
				// II. Ã�â€¢Ã‘ï¿½Ã�Â»Ã�Â¸ Ã�Â¿Ã�ÂµÃ‘â‚¬Ã�Â²Ã‘â€¹Ã�Â¹ Ã‘ï¿½Ã�Â»Ã�ÂµÃ�Â¼Ã�ÂµÃ�Â½Ã‘â€š Ã�Â³Ã‘â‚¬Ã‘Æ’Ã�Â¿Ã�Â¿Ã‘â€¹
				if ok and isNewGroup
					// 1. Ã�â€¢Ã‘ï¿½Ã�Â»Ã�Â¸ Ã‘â‚¬Ã�ÂµÃ�Â¶Ã�Â¸Ã�Â¼ Ã‘ï¿½Ã�Â¾Ã�Â·Ã�Â´Ã�Â°Ã�Â½Ã�Â¸Ã‘ï¿½ Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã�Â¸
					if !setMode
						//Ã�Â°. Ã�Â¡Ã�Â¾Ã�Â·Ã�Â´Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â½Ã�Â¾Ã�Â²Ã‘â€¹Ã�Â¹ Ã�ÂºÃ�Â¾Ã‘â‚¬Ã�Â½Ã�ÂµÃ�Â²Ã�Â¾Ã�Â¹ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€š
						if isRegisterNewDoc
							status = KPODOCEXTENSION::Utils::DocUtils.createDocByAttrs(prgCtx, rec, docType)
							if !status.ok
								ok = false
								rec.status = status
							else
								docNode = status.docNode
								cGroup.docNode = docNode
								rec.docNode = docNode
							end
							if ok
								status = $LLIAPI.AuditSubsystem.Audit(
									$AuditBulkUploadDocProcessStart,			// auditID
									prgCtx,										// prgCtx
									docNode,									// dataID
									docNode.pSubtype,							// subType
									prgCtx.USession().fUserId,					// userID
									Str.string(pkgNode.pId),					// value1
									undefined,									// value2
									undefined,									// valueKey
									undefined,									// when
									undefined,									// extraAuditInfo
									undefined,									// systemInfo
									undefined									// languageCode
								)
								if !status.ok
									ok = false
									rec.status = status
								end
							end
						//Ã�Â±. Ã�Å¾Ã�Â±Ã�Â½Ã�Â¾Ã�Â²Ã�Â»Ã‘ï¿½Ã�ÂµÃ�Â¼ Ã�Â°Ã‘â€šÃ‘â‚¬Ã�Â¸Ã�Â±Ã‘Æ’Ã‘â€šÃ‘â€¹ Ã�ÂºÃ�Â¾Ã‘â‚¬Ã�Â½Ã�ÂµÃ�Â²Ã�Â¾Ã�Â³Ã�Â¾ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€šÃ�Â°
						elseif IsDefined(docNode)
							status = KPODOCEXTENSION::Utils::DocUtils.setDocCategoriesByCsvData(prgCtx, docNode, docTypeAttrMap, rec)
							if !status.ok
								ok = false
								rec.status = status
							end
							if ok
								status = $LLIAPI.AuditSubsystem.Audit(
									$AuditBulkUploadUpdateAttributes,			// auditID
									prgCtx,										// prgCtx
									docNode,									// dataID
									docNode.pSubtype,							// subType
									prgCtx.USession().fUserId,					// userID
									revisionCode,								// value1
									Undefined,									// value2
									Undefined,									// valueKey
									Undefined,									// when
									Undefined,									// extraAuditInfo
									Undefined,									// systemInfo
									Undefined									// languageCode
								)
								if !status.ok
									ok = false
									rec.status = status
								end
							end
						end
						
						// early III point  - we need to create release without old documents, because can't  delete it after
						
							if isDefined(fileNode)
								status = KPODOCEXTENSION::Utils::DocUtils.deletePreviousFiles(prgCtx, docNode, {fileNode.pName})
							else
								status = KPODOCEXTENSION::Utils::DocUtils.deletePreviousFiles(prgCtx, docNode, {})
							end
							if !status.ok
								ok = false
								rec.status = status
							end
						
						//Ã�Â². Ã�Â¡Ã�Â¾Ã�Â·Ã�Â´Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â½Ã�Â¾Ã�Â²Ã‘Æ’Ã‘Å½ Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã‘Å½ (Ã�Â°Ã‘â€šÃ‘â‚¬Ã�Â¸Ã�Â±Ã‘Æ’Ã‘â€šÃ‘â€¹ Ã�Â½Ã�Â¾Ã�Â²Ã�Â¾Ã�Â¹ Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã�Â¸ Ã�ÂºÃ�Â¾Ã�Â¿Ã�Â¸Ã‘â‚¬Ã‘Æ’Ã‘Å½Ã‘â€šÃ‘ï¿½Ã‘ï¿½ Ã�Â¸Ã�Â· Ã�ÂºÃ�Â¾Ã‘â‚¬Ã�Â½Ã�ÂµÃ�Â²Ã�Â¾Ã�Â³Ã�Â¾ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€šÃ�Â°)
						if ok and IsDefined(revisionCode) and revisionCode != ''
							status = $LLIAPI.ReleasePkg.ReleaseCreate(docNode, $TypeRelease, revisionCode)
							if !status.ok
								ok = false
								rec.status = status
							end
						end
					end
					
					// 2. CÃ�Â¿Ã�Â¸Ã‘ï¿½Ã�Â¾Ã�Âº Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã�Â¹ Ã‘â€šÃ�ÂµÃ�ÂºÃ‘Æ’Ã‘â€°Ã�ÂµÃ�Â¹ Ã�Â³Ã‘â‚¬Ã‘Æ’Ã�Â¿Ã�Â¿Ã‘â€¹
					if ok
						if isDefined(revisionCode) and revisionCode != ''
							status = KPODOCEXTENSION::Utils::DocUtils.getRevisionNodesByRevisonCode(prgCtx, cGroup.docNode.pId, RevisionCode)
							if status.ok
								cGroup.revisionNodes = status.revisionNodes
							else
								ok = false
								rec.status = status
							end
						else
							cGroup.revisionNodes = {docNode}
						end
					end
					
					// 3. Ã�â€¢Ã‘ï¿½Ã�Â»Ã�Â¸ Ã‘â‚¬Ã�ÂµÃ�Â¶Ã�Â¸Ã�Â¼ Ã‘â‚¬Ã�ÂµÃ�Â´Ã�Â°Ã�ÂºÃ‘â€šÃ�Â¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�Â°Ã�Â½Ã�Â¸Ã‘ï¿½ Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã�Â¸
					if ok and setMode
						for n in cGroup.revisionNodes
							status = KPODOCEXTENSION::Utils::DocUtils.setDocCategoriesByCsvData(prgCtx, n, docTypeAttrMap, rec)
							if !status.ok
								ok = false
								rec.status = status
								break
							end
						end
						if ok and IsDefined(docNode)
							status = $LLIAPI.AuditSubsystem.Audit(
								$AuditBulkUploadUpdateAttributes,			// auditID
								prgCtx,										// prgCtx
								docNode,									// dataID
								docNode.pSubtype,							// subType
								prgCtx.USession().fUserId,					// userID
								revisionCode,								// value1
								Undefined,									// value2
								Undefined,									// valueKey
								Undefined,									// when
								Undefined,									// extraAuditInfo
								Undefined,									// systemInfo
								Undefined									// languageCode
							)
							if !status.ok
								ok = false
								rec.status = status
							end
						end
					end
				end
				
			
				// III point migreated before II
				
				// IV. Ã�â€¢Ã‘ï¿½Ã�Â»Ã�Â¸ Ã‘â€žÃ�Â°Ã�Â¹Ã�Â» Ã�Â·Ã�Â°Ã�Â´Ã�Â°Ã�Â½ Ã�Â¸ Ã�Â¾Ã�Â¿Ã‘â‚¬Ã�ÂµÃ�Â´Ã�ÂµÃ�Â»Ã�ÂµÃ�Â½Ã‘â€¹ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€šÃ‘â€¹ Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã�Â¸
				if ok and isDefined(fileNode) and IsFeature(cGroup, 'revisionNodes') and Length(cGroup.revisionNodes) > 0
					
					// 1. Ã�â€�Ã�Â¾Ã�Â±Ã�Â°Ã�Â²Ã�Â»Ã‘ï¿½Ã�ÂµÃ�Â¼ Ã�Â² Ã�ÂºÃ�Â°Ã�Â¶Ã�Â´Ã‘â€¹Ã�Â¹ Ã�Â´Ã�Â¾Ã�ÂºÃ‘Æ’Ã�Â¼Ã�ÂµÃ�Â½Ã‘â€š Ã‘â‚¬Ã�ÂµÃ�Â²Ã�Â¸Ã�Â·Ã�Â¸Ã�Â¸ Ã‘â€žÃ�Â°Ã�Â¹Ã�Â» Ã�Â²Ã�Â»Ã�Â¾Ã�Â¶Ã�ÂµÃ�Â½Ã�Â¸Ã‘ï¿½
					iteration = 0
					for n in cGroup.revisionNodes
						iteration += 1
						move = (iteration == Length(cGroup.revisionNodes)) ? true : false
						status = KPODOCEXTENSION::Utils::DocUtils.addFileToRevision(prgCtx, n, fileNode, move)
						if !status.ok
							ok = false
							rec.status = status
							break
						end
					end
					
					// 2. Generate cover sheet for create revision mode 
					if !setMode and isNewGroup
						if docTypeCode in {"CON1", "VEN"} //(docTypeCode in {"CON1", "VEN"}) != 0
							status = KPODOCEXTENSION::UTILS::DocUtils.generateCoverSheet(prgCtx, docNode)
							if status.ok
								DAPINODE nCoverSheet = status.node
								for n in cGroup.revisionNodes
									if n.pID != docNode.pID
										status = KPODOCEXTENSION::Utils::DocUtils.addFileToRevision(prgCtx, n, nCoverSheet, false)
										if !status.ok
											ok = false
											rec.status = status
											break
										end
									end
								end
							else
								ok = false
								rec.status = status
							end
						end
					end
					if docTypeCode == "CON3"
						status = KPODOCEXTENSION::UTILS::DocUtils.generateCoverSheetWord_KPO(prgCtx, docNode)
						if status.ok
							DAPINODE nCoverSheet = status.node
							for n in cGroup.revisionNodes
								if n.pID != docNode.pID
									status = KPODOCEXTENSION::Utils::DocUtils.addFileToRevision(prgCtx, n, nCoverSheet, false)
									if !status.ok
										ok = false
										rec.status = status
										break
									end
								end
							end
						else
							ok = false
							rec.status = status
						end
					end
					
					// 3. Bind created revision to workpak
					/*
					if isNewGroup and IsFeature(cGroup, 'revisionNodes') and IsDefined(cGroup.revisionNodes) and IsDefined(workPackID)
						dynamic nWorkBook = undefined
						if IsUndefined(workBookID)
							status = KPODOCEXTENSION::Utils::DocUtils.workpackCreateBook(prgCtx, workBook, workPackID)
							if status.ok
								nWorkBook = status.node
								workBookID = nWorkBook.pID
							else
								ok = false
								rec.status = assoc{'ok': false, 'errMsg': 'Failed to create workbook node'}
							end
						end
						if ok and IsDefined(workBookID)
							for n in cGroup.revisionNodes
								if n.pID != docNode.pID
									status = KPODOCEXTENSION::Utils::DocUtils.workpackCreateGeneration(
										prgCtx, 
										docNode, 
										n.pPARENTID, 
										IsDefined(nWorkBook) ? nWorkBook : workBookID
									)
									if !status.ok
										ok = false
										rec.status = status
										break
									end
								end
							end 
						end
					end */
					
					// 4. Ã�Å¸Ã�Â¾Ã�Â¼Ã�ÂµÃ‘â€¡Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â² Ã�Â°Ã‘Æ’Ã�Â´Ã�Â¸Ã‘â€šÃ�Âµ Ã‘ï¿½Ã�Â¾Ã�Â±Ã‘â€¹Ã‘â€šÃ�Â¸Ã�Âµ Ã‘â‚¬Ã�ÂµÃ�Â´Ã�Â°Ã�ÂºÃ‘â€šÃ�Â¸Ã‘â‚¬Ã�Â¾Ã�Â²Ã�Â°Ã�Â½Ã�Â¸Ã‘ï¿½ Ã�Â²Ã�Â»Ã�Â¾Ã�Â¶Ã�ÂµÃ�Â½Ã�Â¸Ã‘ï¿½
					if !status.ok
						ok = false
						rec.status = status
					end
					if ok and IsDefined(docNode)
						status = $LLIAPI.AuditSubsystem.Audit(
								$AuditBulkUploadUpdateFile,								// auditID
								prgCtx,													// prgCtx
								docNode,												// dataID
								docNode.pSubtype,										// subType
								prgCtx.USession().fUserId,								// userID
								revisionCode,											// value1
								Str.format("%1:%2",fileNode.pId,fileNode.pName),		// value2
								undefined,												// valueKey
								undefined,												// when
								undefined,												// extraAuditInfo
								undefined,												// systemInfo
								undefined												// languageCode
						)
						if(!status.ok)
							ok = false
							rec.status = status
						end
					end
				end
				
				// V. Bind created revision to workpak
				if isNewGroup and IsFeature(cGroup, 'revisionNodes') and IsDefined(cGroup.revisionNodes) and IsDefined(workPackID)
					dynamic nWorkBook = undefined
					if IsUndefined(workBookID)
						status = KPODOCEXTENSION::Utils::DocUtils.workpackCreateBook(prgCtx, workBook, workPackID)
						if status.ok
							nWorkBook = status.node
							workBookID = nWorkBook.pID
						else
							ok = false
							rec.status = assoc{'ok': false, 'errMsg': 'Failed to create workbook node'}
						end
					end
					if ok and IsDefined(workBookID)
						for n in cGroup.revisionNodes
							if n.pID != docNode.pID
								status = KPODOCEXTENSION::Utils::DocUtils.workpackCreateGeneration(
									prgCtx, 
									docNode, 
									n.pPARENTID, 
									IsDefined(nWorkBook) ? nWorkBook : workBookID
								)
								if !status.ok
									ok = false
									rec.status = status
									break
								end
							end
						end 
					end
				end
				
				// VI. Ã�Å¸Ã�Â¾Ã�Â¼Ã�ÂµÃ‘â€¡Ã�Â°Ã�ÂµÃ�Â¼ Ã�Â² Ã�Â°Ã‘Æ’Ã�Â´Ã�Â¸Ã‘â€šÃ�Âµ, Ã‘â€¡Ã‘â€šÃ�Â¾ Ã�Â·Ã�Â°Ã�ÂºÃ�Â¾Ã�Â½Ã‘â€¡Ã�Â¸Ã�Â»Ã�Â°Ã‘ï¿½Ã‘Å’ Ã�Â¾Ã�Â±Ã‘â‚¬Ã�Â°Ã�Â±Ã�Â¾Ã‘â€šÃ�ÂºÃ�Â° Ã�Â±Ã�Â°Ã�Â»Ã�ÂºÃ�Â¾Ã�Â¼
				if ok and IsDefined(docNode)
					status = $LLIAPI.AuditSubsystem.Audit(
							$AuditBulkUploadDocProcessEnd,				// auditID
							prgCtx,										// prgCtx
							docNode,									// dataID
							docNode.pSubtype,							// subType
							prgCtx.USession().fUserId,					// userID
							Str.string(pkgNode.pId),					// value1
							undefined,									// value2
							undefined,									// valueKey
							undefined,									// when
							undefined,									// extraAuditInfo
							undefined,									// systemInfo
							undefined									// languageCode
					)
					if(!status.ok)
						ok = false
						rec.status = status
					end
				end
				
			end
			//------------------------------------------------------------------------------------------------
			//------------------------------------------------------------------------------------------------
			
			if ok
				rec.status.ok = true
			end
			if isNewGroup
				cGroup.status = rec.status
			end
			if !rec.status.ok
				errCount += 1
			end
			
			row += 1
			status = fileReader.readNextRow()
			
			if !status.ok
				fileReader.closeFile()
				OS.Delete(fileReader)
				return status
			end
		end //Ã�ÂºÃ�Â¾Ã�Â½Ã�ÂµÃ‘â€  Ã‘â€ Ã�Â¸Ã�ÂºÃ�Â»Ã�Â° Ã�Â¾Ã�Â±Ã‘â‚¬Ã�Â°Ã�Â±Ã�Â¾Ã‘â€šÃ�ÂºÃ�Â¸ Ã‘ï¿½Ã‘â€šÃ‘â‚¬Ã�Â¾Ã�Âº Ã‘â€žÃ�Â°Ã�Â¹Ã�Â»Ã�Â°
		
		fileReader.closeFile()
		res.ok = true
		res.attrs = recordAttrNames
		res.processStatus = processStatus
		res.errorCount = errCount
		res.documentCount = row-3
		res.setCount = setCount
		res.pkgNode = pkgNode
		OS.Delete(fileReader)
		
		return res
	end
		
	public function assoc addPackageToQueue(object prgCtx, integer packageId, integer documentCount, integer setCount)
		
		assoc res
		string query = 'select PACKAGE_ID from EDPM_BULKPKGS_QUEUE where PACKAGE_ID = :p'
		dynamic dbr = Capi.exec(prgCtx.fDbconnect.fconnection,query,packageId)
		if isError(dbr)
			res.errMsg = 'Could not get data from EDPM_BULKPKGS_QUEUE. SqlError.'
			res.ok = false
			return res
		end
		if length(dbr) > 0 && (dbr[1].status == 'WAITING' || dbr[1].status == 'PROCESSING')
			res.errMsg = 'Package already in queue'
			res.ok = false
			return res
		end
		
		Capi.startTransaction(prgCtx.fDbconnect.fconnection)
		if length(dbr) > 0
			query = "update EDPM_BULKPKGS_QUEUE set STATUS = 'WAITING', USERID = :p, USERNAME = :p, "+\
					" CREATE_DATE = :p, DOCUMENT_COUNT = :p, SET_COUNT = :p, START_DATE = null, END_DATE = null, ERROR_DETAILS = null"+\
					" where PACKAGE_ID = :p"
			dbr = Capi.exec(prgCtx.fDbconnect.fconnection, query, prgCtx.fUsession.fUserID, \
					prgCtx.fUsession.fUserName, Date.now(), documentCount, setCount, packageId)
		else		
			query = "INSERT INTO EDPM_BULKPKGS_QUEUE  ( PACKAGE_ID, USERID, USERNAME, CREATE_DATE, DOCUMENT_COUNT, SET_COUNT, STATUS)"+\
					" VALUES(:p,:p,:p,:p,:p,:p,'WAITING')"
			dbr = Capi.exec(prgCtx.fDbconnect.fconnection, query, packageId, prgCtx.fUsession.fUserID, \
					prgCtx.fUsession.fUserName, Date.now(), documentCount, setCount)
		end
		if isError(dbr)
			res.errMsg = 'Could not add data to EDPM_BULKPKGS_QUEUE. SqlError.'
			res.ok = false
			Capi.EndTransaction(prgCtx.fDbconnect.fconnection,Capi.Rollback)
			return res
		end
		Capi.EndTransaction(prgCtx.fDbconnect.fconnection,Capi.Commit)
		
		res.ok = true
		return res
	end
	
	function assoc processesBulkPkgQueue(object prgCtx = $sscommon.Utils.getAdminPrgCtx() )
		
		assoc res
		assoc status
		string query
		dynamic dbr
		
		integer processedCount = 0
		record r
		record dbrRow
		
		CAPILOGIN login = prgCtx.fDBConnect.fLogin
		integer setCount 
		list timeFromHM
		list timeToHM
		list Now
		
		integer timeFromInt
		integer timeToInt
		integer timeNowInt
		
		string s1 //= '10'			//CAPI.IniGet(login, 'BulkUpload', 'setCount')
		string s2 //= '08:00'		//CAPI.IniGet(login, 'BulkUpload', 'timeFrom')
		string s3 //= '17:00'		//CAPI.IniGet(login, 'BulkUpload', 'timeTo')
			
		if IsDefined(s1) && s1 != ''
			setCount = Str.StringToInteger(CAPI.IniGet(login, 'BulkUpload', 'setCount'))
		end
		if IsDefined(s2) && s2 != ''
			timeFromHM = Str.Elements(CAPI.IniGet(login, 'BulkUpload', 'timeFrom'), ':')
			timeFromInt = Str.StringToInteger(timeFromHM[1][1]==0 ? timeFromHM[1][2] : timeFromHM[1])*60 +  Str.StringToInteger(timeFromHM[2][1]==0 ? timeFromHM[2][2] : timeFromHM[2])
		end
		if IsDefined(s3) && s3 != ''
			timeToHM = Str.Elements(CAPI.IniGet(login, 'BulkUpload', 'timeTo'), ':')
			timeToInt = Str.StringToInteger(timeToHM[1][1]==0 ? timeToHM[1][2] : timeToHM[1])*60 +  Str.StringToInteger(timeToHM[2][1]==0 ? timeToHM[2][2] : timeToHM[2])		
		end
		
		boolean readNextPackage = true
			 
		while readNextPackage
			r = Undefined
			query = "select * from EDPM_BULKPKGS_QUEUE where STATUS = 'WAITING' order by CREATE_DATE"
			dbr = Capi.exec(prgCtx.fDbconnect.fconnection,query)
			if isError(dbr)
				res.errMsg = 'Could not get data from EDPM_BULKPKGS_QUEUE. SqlError.'
				res.ok = false
				return res
			end
			if(length(dbr) == 0)
				readNextPackage = false
				continue
			end
			
			Now = Date.DateToList(Date.Now())
			timeNowInt = Now[4]*60 +  Now[5]
			if IsDefined(setCount) && IsDefined(timeFromInt) && IsDefined(timeToInt)
				for dbrRow in dbr 
					if dbrRow.SET_COUNT < setCount
						r = dbrRow
						break
					else
						if (timeNowInt < timeFromInt || timeNowInt > timeToInt)
							r=dbrRow
							break
						else
							continue
						end
					end
				end
			else
				r = dbr[1]
			end
			if IsUndefined(r)
				readNextPackage = false
				continue
			end
			
			echo('Start processing package ', r.package_id)
			status = KPODOCEXTENSION::Utils::SysUtils.GetAdminPrgCtx(r.username)
			if(!status.ok)
				return status
			end
			object userCtx = status.prgCtx
			
			// Ãƒï¿½Ã…Â¸Ãƒï¿½Ã‚Â¾Ãƒï¿½Ã‚Â¼Ãƒï¿½Ã‚ÂµÃƒâ€˜Ã¢â‚¬Â¡Ãƒï¿½Ã‚Â°Ãƒï¿½Ã‚ÂµÃƒï¿½Ã‚Â¼, Ãƒâ€˜Ã¢â‚¬Â¡Ãƒâ€˜Ã¢â‚¬Å¡Ãƒï¿½Ã‚Â¾ Ãƒï¿½Ã‚Â½Ãƒï¿½Ã‚Â°Ãƒâ€˜Ã¢â‚¬Â¡Ãƒï¿½Ã‚Â°Ãƒï¿½Ã‚Â»Ãƒï¿½Ã‚Â°Ãƒâ€˜Ã¯Â¿Â½Ãƒâ€˜Ã…â€™ Ãƒï¿½Ã‚Â¾Ãƒï¿½Ã‚Â±Ãƒâ€˜Ã¢â€šÂ¬Ãƒï¿½Ã‚Â°Ãƒï¿½Ã‚Â±Ãƒï¿½Ã‚Â¾Ãƒâ€˜Ã¢â‚¬Å¡Ãƒï¿½Ã‚ÂºÃƒï¿½Ã‚Â°
			Capi.startTransaction(prgCtx.fDbconnect.fconnection)
			query = "update EDPM_BULKPKGS_QUEUE set START_DATE = :p, STATUS = 'PROCESSING' where PACKAGE_ID = :p"
			dbr = Capi.exec(prgCtx.fDbconnect.fconnection, query, Date.now(), r.package_id)
			if isError(dbr)
				res.errMsg = 'Could not update status in EDPM_BULKPKGS_QUEUE. SqlError.'
				res.ok = false
				Capi.EndTransaction(prgCtx.fDbconnect.fconnection, Capi.rollback)
				return res
			end
			Capi.EndTransaction(prgCtx.fDbconnect.fconnection, Capi.commit)
			
			// Ãƒï¿½Ã…Â¾Ãƒï¿½Ã‚Â±Ãƒâ€˜Ã¢â€šÂ¬Ãƒï¿½Ã‚Â°Ãƒï¿½Ã‚Â±Ãƒï¿½Ã‚Â°Ãƒâ€˜Ã¢â‚¬Å¡Ãƒâ€˜Ã¢â‚¬Â¹Ãƒï¿½Ã‚Â²Ãƒï¿½Ã‚Â°Ãƒï¿½Ã‚ÂµÃƒï¿½Ã‚Â¼
			Capi.startTransaction(userCtx.fDbconnect.fconnection)
			status = .processBulkuploadPackage(userCtx, r.package_Id, false)
			string statusText
			string errorDetails
			dynamic row
			if(isDefined(status.processStatus))
				for row in status.processStatus
					if isDefined(row.docNode)
						assoc a = Assoc.CreateAssoc()
						a.pId = row.docNode.pId
						a.pName = row.docNode.pName
						row.docNode = a
					end
				end
			end
			if(!status.ok || status.errorCount > 0)
				Capi.EndTransaction(userCtx.fDbconnect.fconnection, Capi.rollback)
				statusText = 'ERROR'
				status.pkgNode = r.package_Id
				errorDetails = Str.ValueToString(status)
				//.sendNotificationPackageProcessed(prgCtx, r, userCtx.usession().fUserId, true)
			else
				Capi.EndTransaction(userCtx.fDbconnect.fconnection, Capi.commit)
				statusText = (status.holdPackage) ? 'WAITING' : 'PROCESSED'
				status.pkgNode = r.package_Id
				errorDetails = Str.ValueToString(status)
				//.sendNotificationPackageProcessed(prgCtx, r, userCtx.usession().fUserId, false)
			end
			
			// Ãƒï¿½Ã‚Â¡Ãƒï¿½Ã‚Â¾Ãƒâ€˜Ã¢â‚¬Â¦Ãƒâ€˜Ã¢â€šÂ¬Ãƒï¿½Ã‚Â°Ãƒï¿½Ã‚Â½Ãƒâ€˜Ã¯Â¿Â½Ãƒï¿½Ã‚ÂµÃƒï¿½Ã‚Â¼ Ãƒâ€˜Ã¯Â¿Â½Ãƒâ€˜Ã¢â‚¬Å¡Ãƒï¿½Ã‚Â°Ãƒâ€˜Ã¢â‚¬Å¡Ãƒâ€˜Ã†â€™Ãƒâ€˜Ã¯Â¿Â½ Ãƒï¿½Ã‚Â¾Ãƒï¿½Ã‚Â±Ãƒâ€˜Ã¢â€šÂ¬Ãƒï¿½Ã‚Â°Ãƒï¿½Ã‚Â±Ãƒï¿½Ã‚Â¾Ãƒâ€˜Ã¢â‚¬Å¡Ãƒï¿½Ã‚ÂºÃƒï¿½Ã‚Â¸
			// Ãƒï¿½Ã…Â¸Ãƒï¿½Ã‚Â¾Ãƒï¿½Ã‚Â¼Ãƒï¿½Ã‚ÂµÃƒâ€˜Ã¢â‚¬Â¡Ãƒï¿½Ã‚Â°Ãƒï¿½Ã‚ÂµÃƒï¿½Ã‚Â¼, Ãƒâ€˜Ã¢â‚¬Â¡Ãƒâ€˜Ã¢â‚¬Å¡Ãƒï¿½Ã‚Â¾ Ãƒï¿½Ã‚Â·Ãƒï¿½Ã‚Â°Ãƒï¿½Ã‚Â²Ãƒï¿½Ã‚ÂµÃƒâ€˜Ã¢â€šÂ¬Ãƒâ€˜Ã‹â€ Ãƒï¿½Ã‚Â¸Ãƒï¿½Ã‚Â»Ãƒï¿½Ã‚Â°Ãƒâ€˜Ã¯Â¿Â½Ãƒâ€˜Ã…â€™ Ãƒï¿½Ã‚Â¾Ãƒï¿½Ã‚Â±Ãƒâ€˜Ã¢â€šÂ¬Ãƒï¿½Ã‚Â°Ãƒï¿½Ã‚Â±Ãƒï¿½Ã‚Â¾Ãƒâ€˜Ã¢â‚¬Å¡Ãƒï¿½Ã‚ÂºÃƒï¿½Ã‚Â°
			Capi.startTransaction(prgCtx.fDbconnect.fconnection)
			query = "update EDPM_BULKPKGS_QUEUE set END_DATE = :p, STATUS = :p, ERROR_DETAILS = :p where PACKAGE_ID = :p"
			dbr = Capi.exec(prgCtx.fDbconnect.fconnection, query, Date.now(), statusText, errorDetails, r.package_id)
			if isError(dbr)
				res.errMsg = 'Could not update status in EDPM_BULKPKGS_QUEUE. SqlError.'
				res.ok = false
				Capi.EndTransaction(prgCtx.fDbconnect.fconnection, Capi.rollback)
				return res
			end
			Capi.EndTransaction(prgCtx.fDbconnect.fconnection, Capi.commit)
			processedCount += 1
			echo('End processing package ', r.package_id)
			
		end
		res.ok = true
		res.processedCount = processedCount
		return res
	end
	
	function void _test()
	
		assoc p = KPODOCEXTENSION::Utils::SysUtils.GetAdminPrgCtx()
		object prgCtx = p.prgCtx
		assoc res = .processesBulkPkgQueue(prgCtx)
		echo(res)
	end
	
	function assoc processBulkuploadFileNew(object prgCtx, string filePath, DAPINODE pkgNode, boolean checkMode)
		
		assoc 		res, tmpfiles, localResult
		assoc 		status
		integer 	count = 1, rowCount = 1
		dynamic 	r, key, val, l, dbres, f, attr, q, ret, SettingsGeneral, DDMDocs, CheckNum, el
		assoc 		header, row
		List		attrs, processStatus, files, ItemFolders, ParseName
		String		query
		object 		fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
		Assoc 		attrMapping = .getAttrMapAssoc(prgCtx, 'creation')	
		
		SettingsGeneral = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
			if ( isError( SettingsGeneral ) || isUnDefined( SettingsGeneral ) ) 
				res.ok = false
				res.errMsg = "Could not get settings from Administration Panel"
				return res				
			end

		status = fileReader.openFile(filePath)
		res.errorCount = 0

		if !status.ok
			return status
		end
//Decompress arhive package

// find ZIP file
		query = Str.Format("Select s.DataID from DTree s  JOIN DVersData dd ON  dd.DocID = s.DataID " + \
				"where s.ParentID = %1 and dd.MimeType in ('application/x-zip-compressed', 'application/x-zip-encoded', 'application/zip')", pkgNode.pID)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if(!dbres[1].DataID )
			res.ok = false
			res.errMsg = "Zip file not fount in the package"
			res.errorCount = 1
			return res
		end
		
//get node	
		DapiNode rarNode = DAPI.getNodeById(prgCtx.DSession().fSession, dbres[1].DataID )
		
		ItemFolders = .DecompressNode(prgCtx, rarNode)
		
		if Length(ItemFolders) > 0
//cycle by folders	
			localResult = .CreateCompoundForZipItems (prgCtx, ItemFolders, pkgNode)
		else
			res.ok = false
			res.errMsg = "could not get data from archive"
			res.errorCount = 1
			return res
		end
//parse excel form
		
		for r in fileReader.data
			row.errors = 0
			if (1 < count)&& (count < SettingsGeneral.DDMDisciplineRow-1)  
				key = r[1]
				val = r[2]
				
				header.(Str.ReplaceAll(key, ' ', '')) = val
			end
			if count == SettingsGeneral.DDMDisciplineRow
				attrs = r
			end
			if count > SettingsGeneral.DDMDisciplineRow
				string newAssocrow	
				Assoc  newAssoc

				for l in r
					newAssocrow = Str.ReplaceAll(attrs[rowCount], ' ', '')
					row.(attrs[rowCount]) = l
					newAssoc.(newAssocrow) = l
					rowCount = rowCount+1
				end

//setting book flag on the line with the book

				if !(newAssoc.RevNo) && !(newAssoc.Contractorbooknumber) 
					row.isBook = true
				else
					row.isBook = false
				end
				
//get files from packages	
					if isDefined(newAssoc.TechnicalNumber)
						//get compound
						if (row.isBook)
							query = Str.Format("select d.DataID from DTree d where d.ParentID = %1 and d.Name like '%2", pkgNode.pID, newAssoc.TechnicalNumber)
							query += "%'"
							dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
						else
							query = Str.Format("select d.DataID from DTree d where d.ParentID = %1 and d.Name = '%2'", pkgNode.pID, newAssoc.TechnicalNumber)
							dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
						end
					
						if (dbres[1].DataID)
							row.idInOT = dbres[1].DataID
							//get  files
							if !(row.isBook)
								query = Str.Format("select d.ParentID, d.DataID, d.Name, dv.FileType from DTree d " + \
													" INNER JOIN DVersData dv ON dv.VersionID = d.DataID " + \
													" where d.ParentID = %1", dbres[1].DataID)
								dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
								
								if (dbres[1].DataID)
									String n
								//loop for files
									for f in dbres
									//set master flag
										ParseName = Str.Elements(f.Name, ' ')
										dynamic findMaster = false
										for el in ParseName
											if Str.Lower(el) == 'signed' || Str.Lower(el) == 'signed.pdf'
												findMaster = true
											end
										end
										//dynamic findMaster = Str.LocateI(f.Name, 'signed')
										if (findMaster)
											tmpfiles.master = 1
											tmpfiles.Name = f.Name
										else
											tmpfiles.master = 0
											 n = newAssoc.DocumentNumber +'.'+ f.FileType
											tmpfiles.Name = n
										end
										tmpfiles.ParentID = f.ParentID
										tmpfiles.DataID = f.DataID
										
											
											if (tmpfiles.master == 1)
												DapiNode fileNode = DAPI.getNodeById(prgCtx.DSession().fSession, tmpfiles.DataID )
												$LLIAPI.LLNodeSubsystem.GetItem(fileNode.pSubType).NodeReposition(fileNode, 0)	
											else
												//recovering documentNumber
												DapiNode fileNode = DAPI.getNodeById(prgCtx.DSession().fSession, tmpfiles.DataID )	
												dynamic rez = $LLIAPI.LLNodeSubsystem.GetItem(fileNode.pSubType).NodeRename(fileNode, n)

											end
										
										Assoc tmpfilesforList = Assoc.Copy(tmpfiles)
	 									files = List.SetAdd(files, tmpfilesforList)
	 									
									end
								end
							else
								query = Str.Format("select d.ParentID, d.DataID, d.Name from DTree d where d.ParentID = %1", row.idInOT)
								dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
									if (dbres[1].DataID)
										DapiNode fileNode = DAPI.getNodeById(prgCtx.DSession().fSession, dbres[1].DataID )
										DapiNode compNode = DAPI.getNodeById(prgCtx.DSession().fSession, row.idInOT )
										object llnode = $LLIAPI.LLNodeSubsystem.GetItem(compNode.pSubType)
										$LLIAPI.LLNodeSubsystem.GetItem(fileNode.pSubType).NodeReposition(fileNode, 0)
									end
							end
						else
							res.errorCount += 1
							res.errMsg = "Document: " + newAssoc.DocumentNumber + " not found in package"
							row.errmsg = "Document: " + newAssoc.DocumentNumber + " not found in package"
							row.errors += 1
							return res
						end
					elseif isDefined(newAssoc.DocumentNumber)
						if (row.isBook)
							query = Str.Format("select d.DataID from DTree d where d.ParentID = %1 and d.Name like '%2", pkgNode.pID, newAssoc.DocumentNumber)
							query += "%'"
							dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
						else
							query = Str.Format("select d.DataID from DTree d where d.ParentID = %1 and d.Name = '%2'", pkgNode.pID, newAssoc.DocumentNumber)
							dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
						end
					
						if (dbres[1].DataID)
							row.idInOT = dbres[1].DataID
							
							if !(row.isBook)
								query = Str.Format("select d.ParentID, d.DataID, d.Name from DTree d where d.ParentID = %1", dbres[1].DataID)
								dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
								
								if (dbres[1].DataID)
									for f in dbres
										
									//set master flag
										ParseName = Str.Elements(f.Name, ' ')
										dynamic findMaster = false
										for el in ParseName
											if Str.Lower(el) == 'signed' || Str.Lower(el) == 'signed.pdf'
												findMaster = true
											end
										end
										//dynamic findMaster = Str.LocateI(f.Name, ' signed')
										if (findMaster)
											tmpfiles.master = 1

										else
											tmpfiles.master = 0
										end
										tmpfiles.ParentID = f.ParentID
										tmpfiles.DataID = f.DataID
										tmpfiles.Name = f.Name
											
											if (tmpfiles.master == 1)
												DapiNode fileNode = DAPI.getNodeById(prgCtx.DSession().fSession, tmpfiles.DataID )
												DapiNode compNode = DAPI.getNodeById(prgCtx.DSession().fSession, tmpfiles.ParentID )
												object llnode = $LLIAPI.LLNodeSubsystem.GetItem(compNode.pSubType)
												$LLIAPI.LLNodeSubsystem.GetItem(fileNode.pSubType).NodeReposition(fileNode, 0)	
											end
										
										Assoc tmpfilesforList = Assoc.Copy(tmpfiles)
	 									files = List.SetAdd(files, tmpfilesforList)
	 									
									end
								end
							else
								query = Str.Format("select d.ParentID, d.DataID, d.Name from DTree d where d.ParentID = %1", row.idInOT)
								dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
									if (dbres[1].DataID)
										DapiNode fileNode = DAPI.getNodeById(prgCtx.DSession().fSession, dbres[1].DataID )
										DapiNode compNode = DAPI.getNodeById(prgCtx.DSession().fSession, row.idInOT )
										object llnode = $LLIAPI.LLNodeSubsystem.GetItem(compNode.pSubType)
										$LLIAPI.LLNodeSubsystem.GetItem(fileNode.pSubType).NodeReposition(fileNode, 0)
									end
							end
						else
							res.errorCount += 1
							res.errMsg = "Document: " + newAssoc.DocumentNumber + " not found in package"
							row.errmsg = "Document: " + newAssoc.DocumentNumber + " not found in package"
							row.errors += 1
							return res
						end
					end
				
				Assoc tempRow = Assoc.Copy(row)
				processStatus = List.SetAdd(processStatus, tempRow)
				rowCount = 1
			end
			
			count = count + 1
		end
		fileReader.closeFile()
		OS.Delete(fileReader)
//END parse excel form		
		
		res.ok = true
		res.attrs = attrs
		res.processStatus = processStatus
		res.documentCount = count - 7
		res.pkgNode = pkgNode
		res.setCount = false
		res.holdPackage = false
		res.headerForm = header
		res.files = files
			
//D.A.Y Start DDM numbers check
//get DDM docs
		DDMDocs = .getListOfDocNumbersFromDDM(prgCtx, header.ProjectName)
//Check numbers from template with DDM		
		if (DDMDocs.ok)
			CheckNum = .CheckDDmNumbers (prgCtx, DDMDocs.docs, processStatus)
			if !(CheckNum.ok)
				res.errMsg = "Following numbers are missing from the DDM: " + CheckNum.errMsg
				res.ok = false
				return res
			end
		else
			res.errMsg = DDMDocs.errMsg
			res.ok = false
			return res
		end
//D.A.Y End DDM numbers check	
		
		Assoc WPName  =  .getWPNameAndCheck(prgCtx, res) 
		Assoc endModify
		if  !(WPName.ok)
			res.ok = false
			res.errMsg = WPName.errMsg
			res.errorCount = 1
			return res
		end

//creating  entities in BD

		for r in res.processStatus
			endModify = .ModifyPackages(prgCtx, r, WPName, res.files, res.headerForm)
			if !(endModify.ok)
				attrMapping = .getAttrMapAssoc(prgCtx, 'creation')
				res.ok = false
				res.errMsg = "Failed addition of a package to the WP Packages table : " + r.(attrMapping.DocNumContractor)
				res.errorCount = 1
				return res
			end
		end
		return res 
	end
	
	function assoc CheckDDmNumbers(object prgCtx, Dynamic DDM, List template)
		
		assoc 		res
		Dynamic		templateUnit, DDMUnit
		List		notFoundNumbers
		String		errMsg
		String		DocNum = 'Document Number'
		Integer		flag
		For templateUnit in template
			for DDMUnit in DDM
				if DDMUnit == templateUnit.(DocNum)
					flag = 1
					break
				end
			end
			if flag != 1
				notFoundNumbers = List.SetAdd(notFoundNumbers, templateUnit.(DocNum))
				errMsg += templateUnit.(DocNum) +', '
			end
			flag = 0
		end
		errMsg = errMsg[:length(errMsg)-2]
		if Length(notFoundNumbers)>0
			res.ok = false
			res.errMsg = errMsg
			return res
		end
		res.ok = true
		return res 
	end
	
	public function assoc getDDMFile(object prgCtx, String ProjectName)
		
		assoc 		res
		Dynamic 	status, SettingsGeneral, dbres, attr
		DAPINODE	csvNode
		List		l, Docs
		String		query, fmpath, uuid
		object 		fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		DAPIVERSION	csvVers
		Integer		row, countAttrs
		res.ok 	= 	true
		
		if IsFeature(settings, 'DDMFolderID') and IsDefined(settings.DDMFolderID)
			query = "select DataID from DTree where ParentID = " + settings.DDMFolderID +" and Name like '%" + ProjectName+ "%'"
			dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		end
		if (dbres[1].DataID)
			csvNode = DAPI.getNodeByID(prgCtx.DSession().fSession, dbres[1].DataID)
			if isError(csvNode)
				res.ok = false
				res.errMsg = "csvNode not found"
				return res
			end
		else
			res.ok = false
			res.errMsg = "DDM not found"
		end
		//res.ok = true
		res.DDM = csvNode
		res.DDMID = dbres[1].DataID
		return res 
	end		
	
	
	function assoc getListOfDocNumbersFromDDM(object prgCtx, String ProjectName)
		
		assoc 		res
		Dynamic 	status, SettingsGeneral, dbres, attr
		DAPINODE	csvNode
		List		l, Docs
		String		query, fmpath, uuid
		object 		fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		DAPIVERSION	csvVers
		Integer		row, countAttrs
		res.ok 	= 	true
		
		SettingsGeneral = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
			if ( isError( SettingsGeneral ) || isUnDefined( SettingsGeneral ) ) 
				res.ok = false
				res.errMsg = "Could not get settings from Administration Panel"
				return res				
			end
		
			status = .getDDMFile(prgCtx, ProjectName)
			if !(status.ok)
				res.ok = false
				res.errMsg = status.errMsg
				return res
			end
			csvNode = status.DDM
			//download csv
			csvVers = DAPI.GetVersion(csvNode, DAPI.VERSION_GET_CURRENT)
			if isError(csvVers)
				res.ok = false
				res.errMsg = "csvVers not found"
				return res
			end
			
			uuid = KPOEXCELUTILS::Root::Utils.newUUID()
			fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
			status = DAPI.FetchVersion(csvVers, fmpath)
			
			if isError(status)
				res.ok = false
				res.errMsg = "problem with uuid"
				return res
			end
			
			//read excel
			fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
			status = fileReader.openFile(fmpath)
			if !status.ok
				OS.Delete(fileReader)
				File.Delete(File.StringToFile(fmpath))
				res.ok = false
				res.errMsg = "can't read DDM"
				return res
			end
			
			status = fileReader.readNextRow()
			if !status.ok
				res.ok = false
				res.errMsg = "can't read rows in DDM"
				return res
			end
			if isUndefined(status.row)
				fileReader.closeFile()
				OS.Delete(fileReader)
				File.Delete(File.StringToFile(fmpath))
				res.ok = false
				res.errMsg = "Empty File"
				return res
			end
			row = 1
			while isDefined(status.row)
				row += 1
				status = fileReader.readNextRow()
				if !status.ok
					fileReader.closeFile()
					OS.Delete(fileReader)
					break
				end
				if row > SettingsGeneral.DDMDisciplineRow
					countAttrs = 1
					for attr in status.row
						if countAttrs == 2
							Docs = List.SetAdd(Docs, attr)  //supplier Document Number
							break
						end
						countAttrs = countAttrs + 1
					end
				end
			end //end of column reading

		//res.ok = true
		res.docs = Docs
		return res 
	end
	
	function assoc getWPNameAndCheck (object prgCtx, Assoc data)
		
		Assoc 		res, attrMapping, localRes
		String		parseName
		String 		WPName, query
		Dynamic 	DBRes
		res.ok = true
		attrMapping = .getAttrMapAssoc(prgCtx, 'creation')

//nam nuzhno imya peredachi, dlya etogo berem 1 stroku iz excel and otbrasivaem cifry, nevazhno kniga eto ili net
		//parseName = data.processStatus[1].(attrMapping.DocNumContractor)
		parseName = data.headerForm.Transmittal
		if isDefined(parseName)
			/*if (data.processStatus[1].isBook)
				//v knigax pochemu to 2 tire
				parseName = parseName[:length(parseName)-7]
			else
				parseName = parseName[:length(parseName)-6]
			end*/
			//cheking existing wp
			query = Str.Format("select * from WPTransmittals where transName = '%1' and isUpload is null", parseName)
			dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
			
			if Length(dbres) > 0
				res.ok = false
				res.errMsg = "There is already Transmittal with the same name for which work has not yet been completed"
			else
				localRes = .createTransmittal(prgCtx, parseName)
				if (localRes.ok)
					res.ok = true
					res.transID = localRes.transID
					res.name = parseName
				else
					res.ok = false
					res.errMsg = "The problem with creating transmittals (BulkUtils 1481, function: '.createTransmittal' )"
				end
			end	
			
		else
			res.ok = false
			res.WPName = false
			res.errMsg = "Cant't parsing Document Number from excel, please check it"
		end
		return res
	end

	function assoc getAttrMapAssoc (object prgCtx, String action)
		
		Assoc 		res
		String		query
		Dynamic		dbres, attrBD
		
		if action == 'creation'
			query = "select * from Attr_Mapping am where am.creation is not null"
			dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
			if Length(dbres)>0
				for attrBD in dbres
					res.(attrBD.bdname) = attrBD.displayname
				end
			end
		elseif action == 'all'
				query = "select distinct am.displayname, am.bdname from Attr_Mapping am"
					dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
					if Length(dbres)>0
						for attrBD in dbres
							res.(attrBD.bdname) = attrBD.displayname
						end
					end
				end
		
		return res
	end
	
	function assoc getAttrMapTypeAssoc (object prgCtx, String action)
		
		Assoc 		res
		String		query
		Dynamic		dbres, attrBD
		
		if action == 'creation'
			query = "select * from Attr_Mapping am where am.creation is not null"
			dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
			if Length(dbres)>0
				for attrBD in dbres
					res.(attrBD.displayname) = attrBD.typeAttr
				end
			end
		elseif action == 'all'
				query = "select distinct am.displayname, am.bdname from Attr_Mapping am"
					dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
					if Length(dbres)>0
						for attrBD in dbres
							res.(attrBD.displayname) = attrBD.typeAttr
						end
					end
				end
		
		return res
	end
	
	function assoc createTransmittal (object prgCtx, String name)
		
		Assoc 		res
		String		query
		Dynamic		dbres, attr, key 
		Integer		seq	= .getSequenceWP(prgCtx, 'trans')
		res.ok = false
		
		query = Str.Format("insert into WPTransmittals values(%1, '%2', null, null)", seq, name)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if isNotError(dbres)
			res.ok = true
			query = Str.Format("select id from WPTransmittals where transName = '%1' and isUpload is null", name)
			dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
			if Length(dbres) > 0
				res.transID = dbres[1].id
			end
		else
			res.ok = false
			return res
		end

		return res
	end
	
	function assoc ModifyPackages (object prgCtx, Assoc data, Assoc WPName, list files, Assoc header )
		
		dynamic		attr, dbres
		Assoc 		res, newdata, endFiles
		integer 	idBook
		String 		query
		Integer		seq	= .getSequenceWP(prgCtx, 'package')
		Assoc 		attrMapping = .getAttrMapAssoc(prgCtx, 'creation')
		Assoc 		attrTypeMapping = .getAttrMapTypeAssoc(prgCtx, 'creation')
		
		res.ok = false
	
		query = .getInsertQueryPackages( data, attrMapping, attrTypeMapping, seq , WPName.transID, header )
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if dbres == 1
			res.ok = true
		end
//Filling files to db for this package
		endFiles = .insertFiles(prgCtx, data, seq, files)
	
		return res
	end
	
	
	function assoc insertFiles (object prgCtx, Assoc data, Integer PsckageId, List files)
		
		Assoc 		res
		String		query
		Dynamic		dbres, filerow, attr
		
		for filerow in files
			if data.idInOT == filerow.ParentID
				Integer		seq	= .getSequenceWP(prgCtx, 'files')
				query = "insert into WPFiles values ("
				query += Str.ValueToString(seq) + ", "
				for attr in filerow
					if isDefined(attr)
						query += Str.ValueToString(attr) + ", "
					else
						query += "NULL, "
					end
				end
				query += Str.ValueToString(PsckageId) + ")"
				dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
			end
		end

		return res
	end

	function getSequenceWP (object prgCtx, String type)
		
		Integer		seq
		String		query
		Dynamic		dbres
		
		query = Str.Format("select max(seq) as seq from WP_sequence ws where ws.type = '%1'", type)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if isDefined(dbres[1].seq)
			seq = dbres[1].seq +1
			query = Str.Format("insert into WP_sequence values (%1, '%2')", seq,  type)
			dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
			if dbres == 1
				return seq
			end
		else
			seq = 1
			query = Str.Format("insert into WP_sequence values (%1, '%2')", seq,  type)
			dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		end

		return seq
	end
	
	function getInsertQueryPackages (Assoc data, Assoc attrMapping, Assoc attrTypeMapping, Integer seq, integer transID, Assoc header )
		
		String 		query
		dynamic		attr
		dynamic		key

		if !isFeature(data, "errmsg")
			data.errmsg = undefined
		end
		if (data.isBook)
			data.isBook = 1
		else	
			data.isBook = 0
		end
			
		
	//merge data and headerData
		for key in Assoc.keys(header)
			data.(key) = header.(key)
		end
		data.idTransmittal = transID
	
		query = 'insert into WPPackages( id, '
				for attr in Assoc.keys(attrMapping)
					if attr != 'link'
						query +=  attr + ', '
					end
				end
				query += 'isActive, errors, errmsg) values ('+ Str.valuetostring(seq)+ ', '
				 for attr in attrMapping
				 	if attr != 'Link'
					 	if isDefined(data.(attr))	
					 		if attrTypeMapping.(attr) == "text"
					 			//query +=  "N'"+data.(attr) + "', "
					 			query +=  Str.SQLString(data.(attr)) + ", "
					 		else	
					 		 	query +=  Str.ValueToString(data.(attr)) + ", "
					 		end
					 	else
					 		query +=   'Null, '
					 	end
					 end
				 end
				if (data.errmsg)
					query +=  "1," + Str.valuetostring(data.errors) + ", '" + data.errmsg + "' )"
				else
					query +=  "1," + Str.valuetostring(data.errors) + ", Null )"
				end
		return query
	end
	
	function assoc  GetNameAndMineType (String filePath, boolean folder)
		
		Assoc 		res
		dynamic		attr
		
		List ParseName = Str.Elements(filePath, '\')
		if(folder)
			res.file_filename = ParseName[Length(ParseName)-1]
		else
			res.file_filename = ParseName[Length(ParseName)]
		end
		/*integer index = Str.Locate(filePath, '.pdf')

			if isDefined(index)
				res.file_content_type = 'application/pdf'
			else
				res.file_content_type = 'drawing/dwg'
			end*/
		//TEM fixing of getting mimetype
		String extension = Str.Elements( filePath, "." )[ length( Str.Elements( filePath, "." ) ) ]
		Dynamic mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( Str.Lower( extension ) )
		res.file_content_type = Str.Trim( mimeType )
		
		res.file = 	filePath
				
				
		return res
	end
	
	function  getDataForBulkNextStep ( Object prgCtx, String fullname, integer IdTrans )
		
		Assoc	res
		Dynamic	rec, dbres
		List	columns = {}
		List	gridData = {}
		
		//add structure
		columns = List.SetAdd( columns, Assoc{
					"editable":false,
					"icon":"data:image/png;base64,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",
					"id":"DocNumKPO",
					"name":"Document No",
					"renderType":"text",
					"show":true,
					"showHeaderIcon":false,
					"showHeaderText": true,
					"width":215
		})
		columns = List.SetAdd( columns, Assoc{
					"editable":false,
					"icon":"data:image/png;base64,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",
					"id":"DocRevKPO",
					"name":"KPO Rev No",
					"renderType":"text",
					"show":true,
					"showHeaderIcon":false,
					"showHeaderText": true,
					"width":100
		})
		
		columns = List.SetAdd( columns, Assoc{
					"editable":false,
					"icon":"data:image/png;base64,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",
					"id":"DocTitleEn",
					"name":"Document Title English",
					"renderType":"text",
					"show":true,
					"showHeaderIcon":false,
					"showHeaderText": true,
					"width":"580"
		})
		
		columns = List.SetAdd( columns, Assoc{
					"editable":false,
					"icon":"data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAACAAAAAdCAIAAABE/PnQAAAABGdBTUEAALGPC/xhBQAAACBjSFJNAAB6JgAAgIQAAPoAAACA6AAAdTAAAOpgAAA6mAAAF3CculE8AAAABmJLR0QA/wD/AP+gvaeTAAAAB3RJTUUH5QwRACAMOzqV4wAABtJJREFUSMdtVltQVecVXuvf537hXLnJ5XA9CISAhmpjCNEmMenFSazWqRi1dbR1On1pX33vU2c6fWhratM0FTJ21Gmj6TQxaim2REcjEQHhAAdBATnncO7Xvc/+Vx82nGwO+ffL//D/61vr+79v7YWZTIaIAAARAUC9Z8ASUnwmPjka+mI27gtmVzL5DAIYNaZSY3ljSUun+4Wmkq1mjYUDV99VB8ECQGEhIgKm86n7oTuDi9cWknMapnHpS93GMqNgAqB0Pr2aDYayAZnkOmvjnqo3ulw7jBojJw4bFyJiOp3eHN0fn/773IcTkdEqc+3Osp52Z5fbUGYQjAITAEDmclbOBLMrD1dH7gRuPUsvPu/c/nb9YY+1gYgINqarBkBAQPgicHtg+k95yn+ndv+uit12nYOACNa/9WMICIBRMfzf5Rv/WviHUTC94z3V6e4u5kMNwJDdDQz/ZfL3TkPpUe8pr72NAGhT4eoloAAA45HRft8fE2LsxNafbyvdoeaKFZhhKExHJwd859zGsp+2/aLF3k5ERdERUXm6QkL+uO9h+H67s/N02y9LdPb+6XNz8RmGrBgAABJS7JK/HxCPeU/XWDwyyUVsFi2GLJJbHZh+792J3ww/G/RYG461nBa5eNk/kJKShTzYmpgAb68MzcQfvVV3qNHWIpP8tSkT0ZoEASUuXn180RebiOYi533v3lz6xGtv3ec5+Cg6ei80jIBrxBARIkbFyL8XP222tX6zopeAF0VUY6wlhPi/Z4NDy9eVUpJi4sL0+58+ubKz/OU6a9PNp58kpLhiCKYY6lF4dCWz3FPxLZNgLpJBwUGFPUNhJj750dwFUc4VMs3I6Yuz5+8Fhnsq9iymFnzRCQZsjSKZ5LHwiEPnbHV08HXeEZAhU+eupv5vMx+EskFUPSYAGASD01Da7uyyaK1j4REOHJUTqXzyccJfa6236RwAay7PytmZ+KRMchE/Ehc/mrswFRlXS4WAdEy3v76vy93t0LuqzXVz8ZlMPg0ADAETUjwmRqrNHg3TKlFkLl97euW3o7+6vTJU4F0p69bSjVvPbsLGwhiw16v37d6yFwC0TFttqY3kwkkpgYAMEdNSUuSiXe9ARIWhoeXPPp6/HM1FLky/fz90RyFaQMEXnbgyf1GSRVQhcOI7y1/eV3dQYIKiCJvOkePZdD6FiAwIJC4RkZbplGTvBocv+ftz+SxDFhOj/VPnxiMPNEwTzoUu+s+vZoNq0jjxVkfHoabjJs26Ogh0TCeTLHIRCJhSlEIuAoyFRz70vZcQ42sdG1koG/jr1NnxyIOr85emohuo58S3mGuOeE+69KVKe1BuSSQJKOiYjgA0BGDSWHRMF8mFCWgmPhXOhTZ4HdlyevEPY79O51Nq5onIprf3NZ/wWBr4ujGJiJDC2VW9YDBrLADECHiJzmbXOxdTC3me31u979WqbxdJEwGjYkTiEqxTT0A6Qf/9+r7nXS+oWxsCSlxaSj9x6l0WrZWAGBGZNGaPpWE+4Y/kwmaN5QeNxxQ9FGEUyWZv9fd6K18rPoYYzgafJB/XWRsNGuOakwUUOlzbY2JkKjoGCCaN+VDT8d4txZdV5PAdZS9913NAYNri7g84EX2YkhIdru1fOZkD3+p4rsK05T9Ln6XEJAGZNZYfNv2op3LP5obKibfY2w81HjdrLequBQiIGBdjQ0vXqy2eZlvrmpOVdmbXOXor987Gpm4HhhCQEzdrrIebTuyq2K3G4MQrTdV9zSfdxjJOfAM6AQIOrwwuJPy7K9+wam1KZFZ4tF2Vr3jtbVfnL/njPgEFTtyiLTnSfPLF8l4Fg4BKdPbDzSfqS5oLoix4QkBhKjbxz/nL7c6uHeU9heJYYVqxaEoONh4FgA98Z5+mFxQMq7bkiPfUzrIeTlzHdAca+rrc3RuYWY8+n/SfnzqrFwwHGt8xaUyFyUU4c+ZMoQiXwV1qKB9eGZwIP6iy1LgNZQRkEAwt9rbVXLDT1f1m7dsMmfphERkiTERG/zz5u0Q+8eOWn7XY2zYId/PYMhK6OzB9TpTFN2veeqlij13vZIhJKcGQ6QVDITUEBgCRXGho6fq1px+bteaj3p8859xWrKuiwQsBEXE+6b88OzAW/rLSVPViRW+bo7PcWKkXDIrDOckZORNIL49HHny+MhRIL3e6uvc39tWYPXzzkFBUQQEjk0/fC35+a/nG48SsgILbUObUu01aMwCkpGQ4Fwxlg0S8ocTbW/n6ttJvGISvmey+oqjw1OqN8rOdjj0aC385E5sMZQMZOQ0ARsFUaqxosrV0OLc12baatRZOXH0XVBPq/wGVfZpxarSMcwAAACV0RVh0ZGF0ZTpjcmVhdGUAMjAyMS0xMi0xN1QwMDozMjoxMi0wNTowMFeduBcAAAAldEVYdGRhdGU6bW9kaWZ5ADIwMjEtMTItMTdUMDA6MzI6MTItMDU6MDAmwACrAAAAAElFTkSuQmCC",
					"id":"DateModif",
					"name":"Master date of modifing",
					"renderType":"text",
					"show":true,
					"showHeaderIcon":false,
					"showHeaderText": true,
					"width":"100"
		})
		
		columns = List.SetAdd( columns, Assoc{
					"editable":false,
					"icon":"data:image/png;base64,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",
					"id":"idInOT",
					"name":"idInOT",
					"renderType":"integer",
					"show":false,
					"showHeaderIcon":false,
					"showHeaderText": true,
					"width":undefined
		})
		columns = List.SetAdd( columns, Assoc{
					"editable":false,
					"icon":"data:image/png;base64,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",
					"id":"link",
					"name":"Link",
					"renderType":"button",
					"show":true,
					"showHeaderIcon":false,
					"showHeaderText": true,
					"width":150
		})
		
		columns = List.SetAdd( columns, Assoc{
					"editable":false,
					"icon":"data:image/png;base64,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",
					"id":"OpenBravaMaster",
					"name":"Open Master in Brava",
					"renderType":"OpenBravaMaster",
					"show":true,
					"showHeaderIcon":false,
					"showHeaderText": true,
					"width":150
		})
					
		columns = List.SetAdd( columns, Assoc{
					"editable":false,
					"icon":"data:image/png;base64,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",
					"id":"EditCoverSheet",
					"name":"Edit Cover Sheet",
					"renderType":"EditCoverSheet",
					"show":true,
					"showHeaderIcon":false,
					"showHeaderText": true,
					"width":150
		})
		
		columns = List.SetAdd( columns, Assoc{
					"editable":false,
					"icon":"data:image/png;base64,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",
					"id":"MasterID",
					"name":"MasterID",
					"renderType":"integer",
					"show":false,
					"showHeaderIcon":false,
					"showHeaderText": true,
					"width":undefined
		})
		
		columns = List.SetAdd( columns, Assoc{
					"editable":false,
					"icon":"data:image/png;base64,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",
					"id":"CoverSheetID",
					"name":"CoverSheetID",
					"renderType":"integer",
					"show":false,
					"showHeaderIcon":false,
					"showHeaderText": true,
					"width":undefined
		})
		
		//get DDM ID
		
					
		String sqlStr = "WITH " + \
						"CatMap(CatID, AttrName, AttrID) AS " + \
						"(select M.CatID, M.AttrName, CAST(SUBSTRING(M.RegionName, LEN('Attr_' + CAST(M.CatID as varchar) + '_') + 1, LEN(M.RegionName) - LEN('Attr_' + CAST(M.CatID as varchar) + '_')) as numeric) as AttrID " + \
						"from CatRegionMap M) " + \
						"select " + \
						"C.DataID as idInOT, " + \
						"A1.ValLong as DocTitleEn, " + \
						"A2.ValStr as DocNumKPO, " + \
						"ISNULL(CAST((case " + \
						"when A3.AttrType = 600 then (select Dict1.Attr_Code from KPO_Docs_Revisions Dict1 where Dict1.Attr_RecordID = A3.ValInt) " + \
						"else A3.ValStr end) as varchar),'') + ISNULL(CAST(A4.ValInt as varchar),'') as DocRevKPO, " + \
						"('/otcs/cs.exe?func=ll&objId=' + CAST(C.DataID as varchar) + '&objAction=browse') as link " + \
						", 'Unpackaged' as CheckValue " + \
						", case when M.DataID is not null then ('/otcs/cs.exe?func=brava.bravaviewer&viewer=html&nodeid=' + CAST(M.DataID as varchar) + '&vernum=0&OpenInNewWin=_blank&NewWinParam=resizable') else '' end as OpenBravaMaster " + \
						", case when CS.DataID is not null then ('/otcs/cs.exe?func=Edit.Edit&nodeid=' + CAST(CS.DataID as varchar) + '&uiType=2&nexturl=%2Fotcs%2Fcs.exe%3Ffunc%3Dcsui.closewindow') else '' end as EditCoverSheet " + \
						", M.DataID as MasterID " + \
						", CS.DataID as CoverSheetID " + \
						", CAST(M.ModifyDate as varchar) DateModif " + \
						"from DTreeCore C " + \
						"inner join (select ll.ID, max(ll.VerNum) as v from LLAttrData ll group by ll.ID) mrev on C.DataID = mrev.ID " + \
						"inner join LLAttrData A on C.DataID = A.ID and A.AttrID = 1 and A.VerNum = mrev.v " + \
						"inner join DTreeCore D on D.DataID = A.DefID and D.SubType = 131 and D.Name in ('EDPM Contractor Documents (KPO numbering)','EDPM Contractor Documents (Supplier numbering)') " + \
						"left join CatMap M1 on D.DataID = M1.CatID and M1.AttrName = 'Title (English)' " + \
						"left join LLAttrData A1 on A.ID = A1.ID and A1.DefID = D.DataID and A1.AttrID = M1.AttrID and A1.VerNum = mrev.v " + \
						"left join CatMap M2 on D.DataID = M2.CatID and M2.AttrName = 'Complete Number' " + \
						"left join LLAttrData A2 on A.ID = A2.ID and A2.DefID = D.DataID and A2.AttrID = M2.AttrID and A2.VerNum = mrev.v " + \
						"left join CatMap M3 on D.DataID = M3.CatID and M3.AttrName = 'Revision' " + \
						"left join LLAttrData A3 on A.ID = A3.ID and A3.DefID = D.DataID and A3.AttrID = M3.AttrID and A3.VerNum = mrev.v " + \
						"left join CatMap M4 on D.DataID = M4.CatID and M4.AttrName = 'Revision Number' " + \
						"left join LLAttrData A4 on A.ID = A4.ID and A4.DefID = D.DataID and A4.AttrID = M4.AttrID and A4.VerNum = mrev.v " + \
						"left join CatMap M5 on D.DataID = M5.CatID and M5.AttrName = 'Supplier Transmittal Number' " + \
						"left join LLAttrData A5 on A.ID = A5.ID and A5.DefID = D.DataID and A5.AttrID = M5.AttrID and A5.VerNum = mrev.v " + \
						"left join CatMap M6 on D.DataID = M6.CatID and M6.AttrName = 'Supplier Document Number' " + \
						"left join LLAttrData A6 on A.ID = A6.ID and A6.DefID = D.DataID and A6.AttrID = M6.AttrID and A6.VerNum = mrev.v " + \
						"inner join DTreeCore P on P.DataID = C.ParentID " + \
						"left join DTreeCore M on M.ParentID = C.OwnerID and M.Deleted = 0 and M.Ordering = 0 and M.SubType = 144 " + \
						"left join DTreeCore CS on CS.ParentID = C.OwnerID and CS.Deleted = 0 and CS.SubType = 144 and CS.Name like '%' + LTRIM(RTRIM(ISNULL(C.Name,''))) + ' Cover Sheet%' " + \
						"inner JOIN WPPackages wpk ON wpk.DocNumContractor = A6.ValStr and wpk.idTransmittal = " + Str.ValueToString(IdTrans) + \
						" Where C.SubType=136 and C.Deleted=0 and P.SubType=138 " + \
						"and UPPER(A5.ValStr) = UPPER('" + fullname + "')"
		
						
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, sqlStr)
		
		if (dbres)
			for rec in dbres
				gridData = List.SetAdd( gridData, Assoc.FromRecord(rec) )
			end
			res = assoc{ "ok":true, "data" : assoc{ "columns" : columns, "gridData" : gridData, "CheckValue" : "Unpackaged" } }
		else
			res = assoc{ "ok":true, "data" : assoc{ "columns" : columns, "gridData" : {}, "CheckValue" : "Unpackaged" } }
		end
		
		return res
		
	end
	
	function  getColumsForBulkUpload (Object prgCtx, String action, String fullname)
		
		List 		res
		String 		query
		Dynamic		dbres, column, col
		

		query = Str.Format("select displayname, bdname, typeAttr, width, isHide from Attr_Mapping WHERE %1 = 1", action)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if (dbres)
			for col in dbres
				assoc column = Assoc.CreateAssoc()
				
				column.name = col.displayname
				column.id = col.bdname
				if col.isHide == 1
					column.show	= false
				else
					column.show	= true
				end
				column.editable	= false
				column.width = col.width
				column.showHeaderText = true
				column.showHeaderIcon = false
				column.renderType = col.typeAttr
				column.icon = "data:image/png;base64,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"\
						
				res = 	List.SetAdd(res, column)
			end
		else
			//res.ok = false	
			return res
		end
		
		return res
	end
	
	function  getGridDataForBulkUpload (Object prgCtx, String fullname, assoc header, Dynamic url)
		
		List 		res, errorList
		String 		query
		Dynamic		dbres, column, row, key, attr, catAttrRow, localRes
		DAPINODE    node
		Assoc		catData
		Object 		llNode
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		
		query = Str.Format("select * from WPPackages where idTransmittal = (select id from WPTransmittals where transName = '%1' and isUpload is null)", fullname)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if (dbres)
			for row in dbres
				Assoc		rows
				for key in header
					if key == 'link'
						query = Str.Format('Select wpf.DataID from WPFiles wpf where wpf.ParentID = %1 and wpf.master = 1', row.idInOT)
						localRes = Capi.exec(prgCtx.fDBConnect.fConnection, query)
						if Length(localRes)>0
							rows.(key) = Str.Format('%1?func=Edit.Edit&nodeid=%2&ReadOnly=True', url, localRes[1].DataID ) + "&nexturl=%2Fotcs%2Fcs.exe%3Ffunc%3Dcsui.closewindow"
						else
							query = Str.Format('Select d.DataID from DTree d where d.ParentID = %1', row.idInOT)
							localRes = Capi.exec(prgCtx.fDBConnect.fConnection, query)
							rows.(key) = Str.Format('%1?func=Edit.Edit&nodeid=%2&ReadOnly=True', url, localRes[1].DataID ) + "&nexturl=%2Fotcs%2Fcs.exe%3Ffunc%3Dcsui.closewindow"
						end
					else
						rows.(key) = row.(key)
					end
				end
				res = List.SetAdd(res, rows)
			end
			//Adding data from category
			for row in res
			 	node = DAPI.getNodeById(prgCtx.DSession().fSession, row.idInOT )
			//nado obrabotat' oshibku kogna doc udalen and ID nedostupen
			if (node) 	
			 	llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
			else
				return undefined
			end
				catData = llnode.NodeCategoriesGet(node)
				if catData.ok
				   if (row.DocClass == 'CON1')
				   	Assoc catAttr	=	$SSCOMMON.Utils.GetAttrDefAndValues(catData.AttrData, settings.EDPMSupplierNumberingID )
				   	for catAttrRow in catAttr
				   		if catAttrRow.ID == settings.CompleteNumberID
				   			row.DocNumKPO = catAttrRow.Values[1]
				   		end
				   		if catAttrRow.ID == settings.SequenceNumberID
				   			row.SequenceNumber = catAttrRow.Values[1]
				   		end
				   		if catAttrRow.ID == settings.Revisionid
				   			row.DocRevKPO = catAttrRow.Values[1]
				   		end
				   	end
				   end
				   if (row.DocClass == 'CON3')
				   	Assoc catAttr	=	$SSCOMMON.Utils.GetAttrDefAndValues(catData.AttrData, settings.EDPM_KPONumberingID )
				   	for catAttrRow in catAttr
				   		if catAttrRow.ID == settings.CompleteNumberKPOID
				   			row.DocNumKPO = catAttrRow.Values[1]
				   		end
				   		if catAttrRow.ID == settings.SequenceNumberKPOID
				   			row.SequenceNumber = catAttrRow.Values[1]
				   		end
				   		if catAttrRow.ID == settings.RevisionKPOID
				   			row.DocRevKPO = catAttrRow.Values[1]
				   		end
				   	end
				   end
				end
			end
		else
			//res.ok = false	
			return res
		end
		return res
	end
	
	
	function  DecompressNode (Object prgCtx, Dapinode ZipNode)
		
		List 	ItemFolders

		//get version
		
				DAPIVERSION zipVers = DAPI.GetVersion(ZipNode, DAPI.VERSION_GET_CURRENT)
		//get uuid
		
				string uuid = KPOEXCELUTILS::Root::Utils.newUUID()
				
		//creating adress for file
		
				string fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
				
		//linking file with adress
		
				Dynamic zipFile = DAPI.FetchVersion(zipVers, fmpath)
				
		//creating containers for unpacking		
		
				String		packageFolderName = Str.Format( '%1%2_%3~unpack%4', $Kernel.FileUtils.GetTempDirWithName( "transport" ), Date.MicroTick(), System.ThreadIndex(), File.Separator() )
				//String		packageFilename	= Str.Format( '%1%2_%3~get', $Kernel.FileUtils.GetTempDirWithName( "transport" ), Date.MicroTick(), System.ThreadIndex() )
		
		//unpacking
		
			Dynamic checkVal = Compression::CompressionPkg.DecompressFiles( packageFolderName, fmpath )
			ItemFolders = File.FileList( packageFolderName )
			ItemFolders = File.FileList( ItemFolders[1] )
		
		return ItemFolders
	end
	
	function Assoc CreateCompoundForZipItems (Object prgCtx, List ItemFolders, Dapinode pkgNode)
		
		Assoc   res, fileinfo, nodeAss, localResult
		Dynamic transportItemFolder, fileadress, dbRes, folderNode, CkeckDbRes


		//List		folder
		Boolean folder
		String  query, Checkquery
		Object  llNode = $LLIApi.LLNodeSubsystem.GetItem( pkgNode.pSubtype )
		Dynamic settings = $KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )


		for transportItemFolder in ItemFolders

			//folder = File.FileList( transportItemFolder)
			/*if ( Length( folder ) > 1 )
			 * 
			 * fileinfo = .GetNameAndMineType( transportItemFolder, TRUE )
			 * 
			 * else
			 * 
			 * fileinfo = .GetNameAndMineType( transportItemFolder, FALSE )
			 * 
			end*/
			folder = File.IsDir( transportItemFolder )
			fileinfo = .GetNameAndMineType( transportItemFolder, folder )

			localResult = llnode.NodeAlloc( pkgNode, fileinfo.file_filename, undefined, undefined )
			fileinfo.InheritNode = pkgNode

			if IsFeature( settings, 'WPCompNCID' ) and isDefined( settings.WPCompNCID )

				localResult = $SSCOMMON.Utils.CreateCompoundDoc(
								prgCtx,
								Str.StringToInteger( settings.WPCompNCID ),
								pkgNode.pID,
								fileinfo.file_filename )

			else

				query = "select d.DataID from DTree d where d.Name = 'NoCatCompoundTemplate' and d.SubType = 136"
				dbRes = CAPI.exec( prgCtx.fDBConnect.fConnection, query )


				if ( dbRes[1].DataID )

					if ( localResult.ok )

						localResult = $SSCOMMON.Utils.CreateCompoundDoc(
										prgCtx,
										dbRes[1].DataID,
										pkgNode.pID,
										fileinfo.file_filename )

					end

				else

					res.ok = FALSE
					res.errMsg = "Could not find compound template for creation"
					res.errorCount = 1

					return res

				end

			end


			if ( localResult.ok )

				folderNode = localResult.node
				//cycle by files

				//if ( Length( folder ) > 1 )

				if folder

					for fileadress in File.FileList( transportItemFolder)

						fileinfo = .GetNameAndMineType( fileadress, FALSE )
						nodeAss = $KPOFIN.Utils.CreateNode( prgCtx, folderNode, fileinfo.file_filename, fileInfo )

					end

				else

					nodeAss = $KPOFIN.Utils.CreateNode( prgCtx, folderNode, fileinfo.file_filename, fileInfo )

				end

			end

		end

		res.ok = TRUE
		return res
	end
	
	function assoc  setFlagFinishWP ( Object prgCtx, List nodes, Integer VDRID = 0 )
		
		Assoc 		res
		Dynamic		node = nodes[1]
		String		book, query
		Dynamic		dbRes
		
		if ( isFeature(node, "TechNum") && isDefined(node.TechNum) )
			query = Str.Format("select idTransmittal from WPPackages where TechNum = '%1' and idInOT = %2", node.TechNum, node.idInOT) //TEM issues with russian letters in sql request
		else
			query = Str.Format("select idTransmittal from WPPackages where DocNumContractor = '%1' and idInOT = %2", node.DocNumContractor, node.idInOT)
		end
		
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if Length(dbres) == 1
			if VDRID > 0
				query = Str.Format("update WPTransmittals set isUpload = 1, VDRID = %2 where id = %1", dbres[1].idTransmittal, Str.String(VDRID) )
			else
				query = Str.Format("update WPTransmittals set isUpload = 1 where id = %1", dbres[1].idTransmittal )
			end
			
			dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
			if (dbres == 1)
				res.ok = true
			else	
				res.ok = false
			end
		else
			res.ok = false
		end
		return res
	end
	
	function Assoc SetAttrValue(Dynamic attrData, Integer categoryID, Integer attrID, Dynamic attrValue)
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		Dynamic		catDefList, attrValueToSet
		//Loop over node categories
		for catDefList in Assoc.Keys( attrData.fDefinitions )
			
			// Check if category is right category to update
			if ( categoryID in catDefList)
				
				// Loop over category attributes
				for attrValueToSet in attrData.fData.( catDefList ).Values[ 1 ]
					
					// if found right attribute
					if (attrValueToSet.ID == attrID)
						attrValueToSet.Values = { attrValue }
						break
					end
				end
			end
		end
		
		retVal.ok = true
		return retVal
	end
	
	function Assoc SetDocClassInDBTable(Object prgCtx, Dynamic DocClass, Dynamic DocRevContractor, Dynamic BookNumContractor, Dynamic idInOT)

		
		Assoc 		retVal = Assoc.CreateAssoc()
		String 		query
		Dynamic		dbres
		retVal.ok = false
		retVal.errMsg = UNDEFINED

		query = Str.Format("update WPPackages set DocClass = '%1' where idInOT = %2 and isActive = 1", DocClass, idInOT)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)

		retVal.ok = true
		return retVal
	end
	
	function Assoc RenameMasterDoc(Object prgCtx, Assoc data, Assoc Node, String newName = undefined)

		
		Assoc 		retVal = Assoc.CreateAssoc()
		String 		query
		Dynamic		dbres
		String		CompleteNumber = "Complete Number"
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		
		query = Str.Format("Select * from DTree d where d.ParentID = %1 and d.Ordering = 0", node.idInOT)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)	
		if Length(dbres)==1

			DAPINODE masterNode = DAPI.getNodeByID(prgCtx.DSession().fSession, dbres[1].DataID)
			if (newName)	
				assoc resAssoc = $LLIAPI.LLNodeSubsystem.GetItem(dbres[1].SubType).NodeRename(masterNode, newName)
			else
				assoc resAssoc = $LLIAPI.LLNodeSubsystem.GetItem(dbres[1].SubType).NodeRename(masterNode, data.(CompleteNumber))
			end
			retVal.ok = true
		else
			retVal.ok = false
			retVal.errMsg = "The master document could not be found to rename it, or more than one was found"
		end
	

		retVal.ok = true
		return retVal
	end
	
	function Assoc MoveFilesToFinedComp (Object prgCtx, DAPINODE source, DAPINODE target, Boolean move)

		
		Assoc 		retVal = Assoc.CreateAssoc()
		String 		query
		Dynamic		dbres, doc
		DAPINODE	docNode
		Object 		llnode
		Assoc		res
		//object 		llnodeComp = $LLIAPI.LLNodeSubsystem.GetItem(target.pSubType)
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		
		query = Str.Format("Select DataID, Name, Ordering from DTree where ParentID = %1", source.pID)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if Length(dbres)>0	
			for doc in dbres
				docNode = DAPI.getNodeById(prgCtx.DSession().fSession, doc.DataID )
				llnode = $LLIAPI.LLNodeSubsystem.GetItem(docNode.pSubType)
				if (move)
					res = llnode.NodeMove(docNode, target, doc.Name)
					if (res.ok)
						/*if (doc.Name == target.pName)
							$LLIAPI.LLNodeSubsystem.GetItem(docNode.pSubType).NodeReposition(docNode, 0)
						end*/
						//TEM fix master doc for book
						if (doc.Ordering == 0)
							$LLIAPI.LLNodeSubsystem.GetItem(docNode.pSubType).NodeReposition(docNode, 0)
						end
					else
						retVal.errMsg = res.errMsg	
					end
				else
					res = llnode.NodeCopy(docNode, target, DAPI.COPY_DST_PERMS, doc.Name)
					if (res.ok)
						/*if (doc.Name == target.pName)
							$LLIAPI.LLNodeSubsystem.GetItem(docNode.pSubType).NodeReposition(res.newNode, 0)
						end*/
						if (doc.Ordering == 0)
							$LLIAPI.LLNodeSubsystem.GetItem(docNode.pSubType).NodeReposition(res.newNode, 0)
						end
					else
						retVal.errMsg = res.errMsg	
					end
				end
			end
			retVal.ok = true
		end
		return retVal
	end
	
	function Assoc WorkpackProcess (Object prgCtx, Assoc data, Assoc node, Dapinode singleNode, Dapinode singleRevision, string bookName)

		
		Assoc 		retVal = Assoc.CreateAssoc()
		String 		query
		Dynamic		dbres, doc
		DAPINODE	docNode, WPMain, WPBooK
		Object 		llnode
		Assoc		res, localResult
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		String		workPack = "Work Pack"
		String 		BookPart = "BOOK Number with Revision"
		String		DocType = "Document Type"
		//object 		llnodeComp = $LLIAPI.LLNodeSubsystem.GetItem(target.pSubType)
		retVal.ok = false
		retVal.errMsg = UNDEFINED
	//esli eto kniga
		if (node.DocClass == "CON3") && data.(DocType) != 'TNO' && data.(DocType) != 'SOW'
		// naxodim osnovnoy Work Pack (WPMain)
			localResult = .finedNode(prgCtx, settings.WPFolderID, node.DocNumKPO)
			if !(localResult.ok)
				//Esli ne nashli sozdaen ego (WPMain)	
				localResult = $SSCOMMON.Utils.CreateCompoundDoc(prgCtx, Str.stringtoInteger(settings.WPCompNCCLID), Str.stringtoInteger(settings.WPFolderID), node.DocNumKPO)
				if (localResult.ok)
					WPMain = localResult.node
				else
					retVal.errMsg = "Failed to create main node of Work Pack"
					return retVal
				end
			else
			 WPMain = DAPI.getNodeByID(prgCtx.DSession().fSession, localResult.idNode)
			end
				if (bookName)&& data.DocumentType != 'TNO' && data.DocumentType != 'SOW'
				//Zatem sozdaem compound dlya chasti knigi esli eto chast'	
					localResult = $SSCOMMON.Utils.CreateCompoundDoc(prgCtx, Str.stringtoInteger(settings.WPCompNCCLID), WPMain.pID, bookName)
					if (localResult.ok)
						WPBooK = localResult.node
					//add link to singleNode	
						localResult = .CreateAlias(prgCtx, singleNode, WPBooK )
						retVal.ok = true
					else
						retVal.errMsg = "Failed to create node for part of Book"
						return retVal
					end
				else
				//esli chast' knigi ne ukazana srazu delaem link	
					localResult = .CreateAlias(prgCtx, singleNode, WPMain )
					retVal.ok = true
				end
				//dynamic stat = DAPI.getNodeByID(prgCtx.DSession().fSession, localResult.node.pID)
		else
	//esli eto ne kniga a document		
		// proveryaem est' li u documenta prinadlezhnost' k Work Pack
			if isDefined(data.(workPack))
				localResult = .finedNode(prgCtx, settings.WPFolderID, data.(workPack))
				if (localResult.ok)
					WPMain = DAPI.getNodeByID(prgCtx.DSession().fSession, localResult.idNode)
				//esli ukazan Work Pack i on nashelsya v sisteme to proveryaem est' li chast' knigi
					if isDefined(data.(BookPart))
						string BookPartName = data.(workPack)+ " " + data.(BookPart)
						localResult = .finedNode(prgCtx, WPMain.pID, BookPartName)
					elseif isDefined(bookName)
						localResult = .finedNode(prgCtx, WPMain.pID, BookName)
					else
						localResult.ok = false
					end
					if (localResult.ok)
						WPBooK = DAPI.getNodeByID(prgCtx.DSession().fSession, localResult.idNode)
						localResult = $CMBASE.Utils.CreateGeneration(prgCtx, singleNode, singleRevision, WPBooK)
						if !localResult.ok
							retVal.ok = false
							retVal.errMsg = Str.Format('Failed Create Generation: %1', res.errMsg)
							return retVal
						end
						
						dapinode singleGener = localResult.generation
						String name = node.DocNumKPO + " ("+ Str.ValueToString(node.DocRevKPO) +")"
						$LLIAPI.LLNodeSubsystem.GetItem(singleGener.pSubType).NodeRename(singleGener, name)
					end
				end
			end
		retVal.ok = true
		end
		return retVal
	end
	
	function Assoc AddLinkToCon1 (Object prgCtx, Assoc data, Assoc node, Dapinode child)

		Assoc 		retVal = Assoc.CreateAssoc()
		String 		query
		Dynamic		dbres, result, catId, cat
		DAPINODE	parent
		integer		parentID
		Object		attrDataObj, llnode
		Assoc		localResult
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		query = Str.Format("Select * from LLAttrData ll " + \
							" INNER JOIN DTree d ON d.DataID = ll.ID " + \
							" where ll.ValStr = '%1' and ll.AttrID = %2 " + \
							" and d.ExAtt1 is null " + \
							" and d.SubType = 136 ", node.BookNumContractor, settings.SupplierDocumentNumberID)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if Length(dbres)>0
			retval.ok = true
			parentID = dbres[1].DataID
		else
			retval.ok = false
			retval.idNode = undefined
		end
		
		parent = DAPI.getNodeById(prgCtx.DSession().fSession, parentID )
		
		llnode = $LLIAPI.LLNodeSubsystem.GetItem(parent.pSubType)
		attrDataObj = $LLIApi.AttrData.New( prgCtx, parent.pID, parent.pVersionNum )
		result = attrDataObj.DBGet()
			echo( "DBGet: ", result )
		for cat in Assoc.keys(attrDataObj.fData)
			 catId = cat[1]
		end
		if (catId == settings.EDPMSupplierNumberingID)
			localResult = .CreateAlias(prgCtx, child, parent )
		end
		if (localResult.ok)
			retVal.ok = true
		end
		
		return retVal
	end
	
	
	function Assoc CreateAlias( Object prgCtx, DAPINODE originalNode, Dynamic parentNode )
			
		Integer		result
		Assoc		retval
		DAPINODE	aliasNode
		
		if Isdefined( originalNode ) && Isdefined( parentNode )
			aliasNode = DAPI.AllocNode( prgCtx.DapiSess() )
			
			aliasNode.pName = originalNode.pName
			result = DAPI.AliasNode( originalNode, parentNode, aliasNode )
			if IsError( result )
				retval.ok = FALSE
				retval.errMsg = result
			else
				retval.ok = TRUE
				List childs = DAPI.ListSubNodes(parentNode)
				$LLIAPI.LLNodeSubsystem.GetItem(aliasNode.pSubType).NodeReposition(aliasNode, Length(childs))
				
				
			end
		end
			
		return( retval )
	end
		
	function Assoc finedNode ( Object prgCtx, dynamic Parent, Dynamic NodeName )
			
			
		Assoc		retval
		String		query
		Dynamic		dbres	
		
		query = Str.Format("select * from DTree d where d.ParentID = %1 and d.Name = '%2'", Parent, NodeName)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if Length(dbres)>0
			retval.ok = true
			retval.idNode = dbres[1].DataID
		else
			retval.ok = false
			retval.idNode = undefined
		end
		
		return( retval )
	end
	
	function Assoc checkNodeOnUpload ( Object prgCtx,  Dapinode Node)
			
			
		Assoc		retval
		String		query
		Dynamic		dbres	
		
		query = Str.Format("Select * from [dbo].[WPPackages] wp " + \
						"inner join [dbo].[WPTransmittals] tr ON tr.id = wp.idTransmittal " + \
						"where wp.idInOT = %1 " + \
						"and isUpload is null ", Node.pID)
		dbres = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if Length(dbres)>0
			retval.ok = true
			retval.idNode = dbres[1].ID
		else
			retval.ok = false
			retval.idNode = undefined
		end
		
		return( retval )
	end
	
	function Assoc GenerateCoverSheetForBulk (Object prgCtx, String RevCode, Dapinode Compound, String DocClass, String CSName = Undefined )

		
		Assoc 		retVal = Assoc.CreateAssoc()
		Assoc 		releaseNodes, status
		Dynamic 	n
		
		
		if isDefined(RevCode) and RevCode != ''
			status = KPODOCEXTENSION::Utils::DocUtils.getRevisionNodesByRevisonCode(prgCtx, Compound.pId, RevCode)
			if status.ok
				releaseNodes.nodes = status.revisionNodes
			else
				retVal.ok = false
				retVal.errMsg = 'can not get release node'
				return retVal
			end
		else
			releaseNodes.nodes = {Compound}
		end
		if DocClass in {"CON1", "VEN"}

			status = KPODOCEXTENSION::UTILS::DocUtils.generateCoverSheet(prgCtx, Compound)
			if status.ok
				DAPINODE nCoverSheet = status.node
				for n in releaseNodes.nodes
					if n.pID != Compound.pID
						status = KPODOCEXTENSION::Utils::DocUtils.addFileToRevision(prgCtx, n, nCoverSheet, false)
						if !status.ok
							retVal.ok = false
							retVal.errMsg = 'error adding Cover Sheet to release'
							return retVal
						end
					end
				end
			else
				retVal.ok = false
				retVal.errMsg = 'error generating CoverSheet'
				return retVal
			end
		end
		if DocClass == "CON3"
			status = KPODOCEXTENSION::UTILS::DocUtils.generateCoverSheetWord_KPO(prgCtx, Compound, CSName)
			if status.ok
				DAPINODE nCoverSheet = status.node
				for n in releaseNodes.nodes
					if n.pID != Compound.pID
						status = KPODOCEXTENSION::Utils::DocUtils.addFileToRevision(prgCtx, n, nCoverSheet, false)
						if !status.ok
							retVal.ok = false
							retVal.errMsg = 'error adding Cover Sheet to release'
							return retVal
						end
					end
				end
			else
				retVal.ok = false
				retVal.errMsg = 'error generating CoverSheet'
				return retVal
			end
		end
	
		retVal.ok = true
		return retVal
	end
	
	function Assoc ChangeContractorFolderStatus( Object prgCtx, Integer packageId )
		
		Assoc		rtnVal = Assoc{"ok":True, "errMsg":""}
		Object		dapiCtx = prgCtx.DSession()
		Dynamic		result, key
		DAPINODE	node
		Object		attrData
		Assoc		settings
		Boolean		found = False
		
		result = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOEDPM', 'DPGSettings' )
		
		if isError(result)
			rtnVal.ok = False
			rtnVal.errMsg = Str.Format("Error getting settings KPOEDPM-DPGSettings (packageID %1)", Str.ValueToString(packageId))
			return rtnVal
		end
		
		if Type(result) == Assoc.AssocType
			settings = result
		else
			rtnVal.ok = False
			rtnVal.errMsg = Str.Format("Incorrect settings KPOEDPM-DPGSettings (packageID %1)", Str.ValueToString(packageId))
			return rtnVal
		end
		
		if isFeature(settings,"CatAttr" ) && isDefined( settings.CatAttr ) && Length( settings.CatAttr ) > 0 \
			&& isFeature( settings, "selectCat_ID" ) && isDefined( settings.selectCat_ID ) && Length( settings.selectCat_ID ) > 0 \
			&& isFeature( settings, "StatusUploaded" ) && isDefined( settings.StatusUploaded ) && Length( settings.StatusUploaded ) > 0
			
			node = DAPI.GetNodeByID(dapiCtx.fSession, packageId)
			
			Object attrData = $LLIAPI.AttrData.New(prgCtx, node.pID, node.pVersionNum)
			attrData.DBGet()
			
			for key in Assoc.Keys(attrData.fData)
				
				if key[1] == Str.StringToInteger(settings.selectCat_ID)
					found = True
					break
				end
				
			end
			
			if found
				result = attrData.ValueSet({key,{1,1,Str.StringToInteger(settings.CatAttr),1}},settings.StatusUploaded)
				
				if !(result.OK)
					rtnVal.ok = False
					rtnVal.errMsg = Str.Format("Can't set attribute in category %2 (packageID %1). Error: %3", Str.ValueToString(packageId, settings.selectCat_ID), result.ErrMsg)
					return rtnVal
				end
			else
				rtnVal.ok = False
				rtnVal.errMsg = Str.Format("Can't find category %2 (packageID %1)", Str.ValueToString(packageId), settings.selectCat_ID)
				return rtnVal
			end
			
			attrData.DBPut()
			
		else
			rtnVal.ok = False
			rtnVal.errMsg = Str.Format("Check settings KPOEDPM-DPGSettings (packageID %1)", Str.ValueToString(packageId))
			return rtnVal
		end
		
		return rtnVal
		
	end
	
	function void _test_ChangeContractorFolderStatus()
		
		Assoc		res
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		
		res = .ChangeContractorFolderStatus(prgCtx, 9747363)
		
		echo(res)
		
	end
end
