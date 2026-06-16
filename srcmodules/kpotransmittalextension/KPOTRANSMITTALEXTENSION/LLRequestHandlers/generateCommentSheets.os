package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object generateCommentSheets inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx		 = .PrgSession(),
					lltransmittal = $LLIAPI.LLNodeSubsystem.GetItem( $TypeTransmittal ),
					llcompound = $LLIAPI.LLNodeSubsystem.GetItem( $TypeCompoundDoc ),
					wb
		Assoc		ret, commentsData, styleProps
		Dynamic		status, docCategory, cat, style
		DAPINODE	transmittal, docOriginal, revisionDocument, template
		DAPIVERSION	templateVers
		List		documents
		Integer		i, j, k,commentsCount, revisionObjId, revisionDocumentId, titleAttrId, dictionaryValue, templateID,
					supplierAttrId, supplierNumberAttrId
		String		supplierNumber, supplier, titleEn, titleRu, separator, dictionaryTableName, uuid, filePath,
					currentPrimaryKey, versionDisplay, sqlStr, commensOriginatorName
		Record		r
		
		ret.ok = true 
		
		if !IsFeature( request, 'id' )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok" : false, "errMsg" : "There is no parameter 'id' in request" } ) )
		end
		
		status = DAPI.GetNodeByID( prgCtx.fDsession.fSession, Str.StringToInteger( request.id ) )
		if IsError(status)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok" : false, "errMsg" : "Could not get Transmittal Data" } ) )
		end
		
		transmittal = status
		
		status = lltransmittal.GetDocuments( transmittal )
		if !status.ok
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( status ) )
		end
		
		documents = status.documents
		
		sqlStr = "select * from Nickname where Nickname = 'COMMENTSSHEET'"
		status = CAPI.Exec(prgCtx.fDbConnect.fConnection, sqlStr)
		if IsError(status)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok" : false, "errMsg" : "Could not get Comments Sheet Template ID" } ) )
		end
		
		templateID = status[1].ID
		
		template = DAPI.GetNodeByID(prgCtx.fDSession.fSession, templateID)
		if isError(template)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok" : false, "errMsg" : "Could not get Comments Sheet Template by ID" } ) )
		end
		
		templateVers = DAPI.GetVersion(template, DAPI.VERSION_GET_CURRENT)
		if isError(templateVers)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok" : false, "errMsg" : "Could not get Comments Sheet Template version" } ) )
		end
		
		for i = 1 to Length(documents)
			
			commentsData = Assoc.CreateAssoc()
			
			status = DAPI.GetNodeByID(prgCtx.fDsession.fSession, documents[i].pORIGINALID) 
			if IsError(status)
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( assoc{ "ok" : false, "errMsg" : "Could not get Original document" } ) )
			end
			
			docOriginal = status
			commentsData.KPODocumentNumber = docOriginal.pName
			
			status = llcompound.NodeCategoriesGet(docOriginal)
			if !status.ok
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( status ) )
			end
			
			docCategory = status
			for cat in Assoc.Keys( docCategory.AttrData.fDefinitions )
				for j = 1 to Length( docCategory.AttrData.fDefinitions.( cat ).Children )
					if docCategory.AttrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.TitleEnglish]
						titleAttrId = docCategory.AttrData.fDefinitions.( cat ).Children[j].ID
						titleEn = docCategory.AttrData.fData.( cat ).Values[1].( titleAttrId ).Values[1]
					end
					if docCategory.AttrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.TitleRussian]
						titleAttrId = docCategory.AttrData.fDefinitions.( cat ).Children[j].ID
						titleRu = docCategory.AttrData.fData.( cat ).Values[1].( titleAttrId ).Values[1]
					end
					if docCategory.AttrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.SupplierDocumentNumber]
						supplierNumberAttrId = docCategory.AttrData.fDefinitions.( cat ).Children[j].ID
						supplierNumber = docCategory.AttrData.fData.( cat ).Values[1].( supplierNumberAttrId ).Values[1]
					end
					if docCategory.AttrData.fDefinitions.( cat ).Children[j].DisplayName == [TRANSMITTALEXTENSION_ATTRNAME.SupplierName]
						supplierAttrId = docCategory.AttrData.fDefinitions.( cat ).Children[j].ID
						dictionaryTableName = docCategory.AttrData.fDefinitions.( cat ).Children[j].DictionaryTableName	
						currentPrimaryKey = docCategory.AttrData.fDefinitions.( cat ).Children[j].CurrentPrimaryKey	
						//tableFieldName = docCategory.AttrData.fDefinitions.( cat ).Children[j].TableFieldName
						dictionaryValue = docCategory.AttrData.fData.( cat ).Values[1].( supplierAttrId ).Values[1]
						status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(prgCtx, [TRANSMITTALEXTENSION_ATTRDICT.SupplierAtrDescription], dictionaryTableName, currentPrimaryKey, dictionaryValue)
						if status.ok
							supplier = status.value
						end
					end
				end
			end
			
			if (IsDefined(titleEn) && IsDefined(titleRu))
				separator = ' / '
			else
				separator = ''
			end
			
			commentsData.Title = (IsDefined(titleEn) ? titleEn : '') + separator + (IsDefined(titleRu) ? titleRu : '')
			commentsData.ContractorNumber = supplierNumber
			commentsData.Contractor = supplier
			
			if ( isDefined( documents[i].pMajor ) && isDefined( documents[i].pMinor ) )
				if docOriginal.pSubType == 136 
					sqlStr = 'select * from DTree where OwnerID = :A1 and ParentID = :A2 and Major = :A3 and Minor = :A4'
					status = CAPI.Exec(prgCtx.fDbConnect.fConnection, sqlStr, docOriginal.pID, -docOriginal.pID, documents[i].pMajor, documents[i].pMinor)
					if (!IsError(status) && Length(status) == 1) 
						versionDisplay = status[1].Name
						revisionObjId = status[1].DataID
					else
						ret.ok = false
						ret.errMsg = Str.Format('SQL ERROR: Could not retrieve revision name [%1, :A1 = %2, :A2 = %3, :A3 = %4, :A4 = %5]', sqlStr, docOriginal.pID, -docOriginal.pID, documents[i].pMajor, documents[i].pMinor)
						break
					end
				end
			else
				status = DAPI.GetVersion( docOriginal, documents[i].pVersionNum )
				if ( isError( status ) )
					ret.ok = false
					ret.errMsg = Str.Format(
									[TRANSMITTAL_ERRMSG.CouldNotLinkVersion1OfDocument2],
									documents[i].pOriginalID,
									documents[i].pVersionNum )
				else
					versionDisplay = Str.Format( "%1.%2", status.pVerMajor, status.pVerMinor )
				end
			end
			
			commentsData.Revision = versionDisplay
			commentsData.CommentsIssueDate = Date.DateToString(Date.Now(), '%d/%m/%Y %H:%M')
			
			status = UAPI.GetByID(prgCtx.fUsession.fSession, prgCtx.fUSession.fUserId) 
			commentsData.FocalPoint = (IsDefined(status[1].FirstName) ? status[1].FirstName : 'N/A') + ' ' + (IsDefined(status[1].LastName) ? status[1].LastName : 'N/A')
			
			sqlStr = 'select * from trans_recip_response where trans_id = :A1 and document_id in (-1, :A2) and ISNULL(comment_accepted, 1) <> 0' 
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, request.id, documents[i].pID) 
			if IsError(status)
				ret.ok = false
				ret.errMsg = Str.Format('SQL ERROR: Could not retrieve comment [%1, :A1 = %2, :A2 = %3]', sqlStr, request.id, documents[i].pID)
				break
			else
				if Length(status) > 0
					commentsData.Comments = $KPOTRANSMITTALEXTENSION.Utils.CheckCommens(prgCtx, status)
					//commentsData.Comments = status
				else
					/*on behalf Zhukov D*/
					continue
				end
			end
			
			if Length(commentsData.Comments) > 0
				uuid = KPOEXCELUTILS::Root::Utils.newUUID()
				filePath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
				status = DAPI.FetchVersion(templateVers, filePath)
				if isError(status)
					ret.ok = FALSE
					ret.errMsg = 'Could not download Comments Sheet Template'
					break
				end
				
				wb = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelWorkbook)
				status = wb.openFile(filePath)
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end
				
				status = wb.setCellValue(0, 4, 1, commentsData.Contractor)
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end
				
				status = wb.setCellValue(0, 5, 1, commentsData.KPODocumentNumber)
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end
				
				status = wb.setCellValue(0, 6, 1, commentsData.Title)
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end
				
				status = wb.setCellValue(0, 7, 1, commentsData.ContractorNumber)
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end
				
				status = wb.setCellValue(0, 8, 1, commentsData.Revision)
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end
				
				status = wb.setCellValue(0, 9, 1, commentsData.CommentsIssueDate)
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end
				
				status = wb.setCellValue(0, 10, 1, commentsData.FocalPoint)
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end
				
				j = 0
				for r in commentsData.Comments
					
					status = wb.setCellValue(0, 12 + j, 0, r.discipline)
					if !status.ok
						ret = status
						OS.Delete(wb)
						File.Delete(File.StringToFile(filePath))
						break
					end	
					
					if IsDefined(r.comments_originator_id)
						status = UAPI.GetByID(prgCtx.fUsession.fSession, r.comments_originator_id) 
						if IsError(status)
							ret.ok = false
							ret.errMsg = 'Cold not get Comment Originator Name'
							break
						end
						commensOriginatorName = (IsDefined(status[1].FirstName) ? status[1].FirstName : 'N/A') + ' ' + (IsDefined(status[1].LastName) ? status[1].LastName : 'N/A')
					else
						commensOriginatorName = ' '
					end
					
					status = wb.setCellValue(0, 12 + j, 1, commensOriginatorName)
					if !status.ok
						ret = status
						OS.Delete(wb)
						File.Delete(File.StringToFile(filePath))
						break
					end	
					
					status = wb.setCellValue(0, 12 + j, 2, r.reference)
					if !status.ok
						ret = status
						OS.Delete(wb)
						File.Delete(File.StringToFile(filePath))
						break
					end	
					
					status = wb.setCellValue(0, 12 + j, 3, r.response)
					if !status.ok
						ret = status
						OS.Delete(wb)
						File.Delete(File.StringToFile(filePath))
						break
					end
					
					j += 1
					
				end
				
				if !ret.ok
					break
				end
				
				styleProps = Assoc{ "border": Assoc{ "around": 1, "color": "BLACK" }, "align": "left", "wrap": true }
				status = wb.createCellStyle(styleProps)
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end	
				
				style = status.style
				commentsCount = j
				
				for j = 0 to commentsCount - 1
					for k = 0 to 3
						status = wb.setCellStyle(0, 12 + j, k, style)
						if !status.ok
							ret = status
							OS.Delete(wb)
							File.Delete(File.StringToFile(filePath))
							break
						end	
					end
					if !ret.ok
						break
					end
				end
				
				if !ret.ok
					break
				end
				
				status = wb.saveWorkbookToFile(filePath)
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end	
			end	
			
			sqlStr = 'select * from DTreeCore where ParentID = :A1'
			status = CAPI.Exec(prgCtx.fDbConnect.fConnection, sqlStr, revisionObjId)
			if (IsError(status) || Length(status) == 0) 
				ret.ok = false
				ret.errMsg = Str.Format('SQL ERROR: Could not retrieve revision document [%1, :A1 = %2]', sqlStr, revisionObjId)
				break
			end
				
			revisionDocumentId = status[1].DataID
			status = $KPOTRANSMITTALEXTENSION.Utils.unmarkReleaseNode(prgCtx, revisionDocumentId)
			revisionDocument = DAPI.GetNodeByID(prgCtx.fDSession.fSession, revisionDocumentId)
			if IsError(revisionDocument)
				ret.ok = false
				ret.errMsg = 'Could not get revision document Node'
				status = $KPOTRANSMITTALEXTENSION.Utils.markReleaseNode(prgCtx, revisionDocumentId)
				break
			end
			if Length(commentsData.Comments) > 0
				status = $KPOTRANSMITTALEXTENSION.Utils.UploadFile(prgCtx, filePath, Str.Format('%1 Comments Sheet', commentsData.KPODocumentNumber), revisionDocument, 'xlsx')
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					status = $KPOTRANSMITTALEXTENSION.Utils.markReleaseNode(prgCtx, revisionDocumentId)
					break
				end	
			else
				status = DAPI.GetNode(Str.Format('%1 Comments Sheet.xlsx', commentsData.KPODocumentNumber), revisionDocument)
				if !IsError(status)
					status = DAPI.DeleteNode(status)
				end
			end
			status = $KPOTRANSMITTALEXTENSION.Utils.markReleaseNode(prgCtx, revisionDocumentId)	
			
			if Length(commentsData.Comments) > 0
				status = $KPOTRANSMITTALEXTENSION.Utils.UploadFile(prgCtx, filePath, Str.Format('%1 Comments Sheet', commentsData.KPODocumentNumber), docOriginal, 'xlsx')
				if !status.ok
					ret = status
					OS.Delete(wb)
					File.Delete(File.StringToFile(filePath))
					break
				end
			else
				status = DAPI.GetNode(Str.Format('%1 Comments Sheet.xlsx', commentsData.KPODocumentNumber), docOriginal)
				if !IsError(status)
					status = DAPI.DeleteNode(status)
				end
			end 
			
			if Length(commentsData.Comments) > 0
				OS.Delete(wb)
				File.Delete(File.StringToFile(filePath))
			end
		
		end
		
			
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
