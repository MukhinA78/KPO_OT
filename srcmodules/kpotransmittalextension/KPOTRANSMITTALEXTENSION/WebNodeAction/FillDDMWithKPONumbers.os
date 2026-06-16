package KPOTRANSMITTALEXTENSION::WebNodeAction

public object FillDDMWithKPONumbers inherits KPOTRANSMITTALEXTENSION::WebNodeAction::WebNodeAction
	
	override boolean fEnabled = True
	override String fWebScript = 'FillDDMWithKPONumbers.html'
	
	override function list _Nodetypes()
		
		return { $TypeDocument }
	end
	
	override function assoc _SubclassExecute(object webNode, record request)
		
		Assoc response = ._NewResponse()
		Object prgCtx = request.prgCtx
		DAPINODE node = request.node
		Dynamic status
		
		
		List logData = {}
		List updateData = {}
		Assoc settings
		DAPIVERSION csvVers
		Object fileReader
		String uuid
		String fmpath
		List DDM = {}
		List l = {}
		Integer row = 0
		Integer index, idx, i, j, k, y, max
		Integer idxHeaderRow, idxDoc, idxECMStatus, idxIssueDateFact , idxRevisionReviewDate
		Integer	idxPlannedProgress, idxCurrentProgress, idxKPORTV, idxRTVDate, idxCurrentUser
		Assoc logItem, updateItem
		String sqlStr
		List KPONumbers, descriptions
		Record r
		List KPONumberParts, KPONumberPartsDDM
		List KPONumbersParts, KPONumbersPartsDDM
		List indexes = {}
		List temp = {}
		Assoc attrStatus
		
		response.ok = True
		
		status = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
		if ( isNotError( status ) && isDefined( status ) ) 
			settings = status
			idxHeaderRow = settings.DDMDisciplineRow
			idxDoc = settings.DDMDocColumn
			idxECMStatus = settings.ECMStatus
			idxIssueDateFact = settings.IssueDateFact
			idxRevisionReviewDate = settings.RevisionReviewDate
			idxPlannedProgress = settings.PlannedProgress
			idxCurrentProgress = settings.CurrentProgress
			idxKPORTV = settings.KPORTV
			idxRTVDate = settings.RTVDate
			idxCurrentUser = settings.CurrentUser
		else
			response.ok = False
			response.errMsg = 'Could not get settings from Administration Panel'
		end
		
		if (response.ok)
			csvVers = DAPI.GetVersion(node, DAPI.VERSION_GET_CURRENT)
			if isError(csvVers)
				status = prgCtx.DSession().checkError(csvVers)
				response.errMsg = .getErrorAsString(status)
				response.ok = False
			end
		end

		if (response.ok)
			uuid = KPOEXCELUTILS::Root::Utils.newUUID()
			fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
			status = DAPI.FetchVersion(csvVers, fmpath)
			if isError(status)
				status = prgCtx.DSession().checkError(csvVers)
				response.errMsg =.getErrorAsString(status)
				response.ok = False
			end
		end

		if (response.ok)
			//read excel
			fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
			status = fileReader.openFile(fmpath)
			if !status.ok
				response.ok = status.ok
				response.errMsg = status.errMsg
				OS.Delete(fileReader)
				File.Delete(File.StringToFile(fmpath))
			end
		end
		
		if (response.ok)
			status = fileReader.readNextRow()
			if !status.ok
				response.ok = status.ok
				response.errMsg = status.errMsg
			end
			if isUndefined(status.row)
				response.ok = False
				response.errMsg = 'Empty File'
				fileReader.closeFile()
				OS.Delete(fileReader)
				File.Delete(File.StringToFile(fmpath))
			end
		end
		
		if (response.ok)
			//read column names
			l = status.row
			DDM = List.SetAdd(DDM, l)
		end
		
		if (response.ok)
			//read colums data
			status = fileReader.readNextRow()
			if !status.ok
				response.ok = status.ok
				response.errMsg = status.errMsg
				fileReader.closeFile()
				OS.Delete(fileReader)
				File.Delete(File.StringToFile(fmpath))
			end
			
			while response.ok && isDefined(status.row)
			
				l = status.row
				l = List.SetAdd(l, row)
				DDM = List.SetAdd(DDM, l)
				
				row += 1
				status = fileReader.readNextRow()
				
				if !status.ok
					response.ok = status.ok
					response.errMsg = status.errMsg
					fileReader.closeFile()
					OS.Delete(fileReader)
				end
			end //end of column reading
			
			fileReader.closeFile()
			OS.Delete(fileReader)
		end
		
		if (response.ok)
			//check documents
			//open doc for writing data
			idx = 0
			for i = idxHeaderRow + 1 to Length(DDM)
				logItem = Assoc.CreateAssoc()
				if IsUndefined(DDM[i][idxDoc-1])
					logItem.SupplierNumber = DDM[i][idxDoc-1]
					logItem.KPONumber = DDM[i][idxDoc] 
					logItem.Status = 'Missed'
					logItem.Description = 'There is no Supplier Number in DDM'
					logItem.row = i
					idx +=1
					logData = List.SetAdd(logData, logItem)
					continue
				end
			
				sqlStr = "select L.ValStr as SupplierNumber, D.Name as KPONumber, D.DataID " + \
						 "from LLAttrData L inner join DTreeCore D on D.DataID = L.ID " + \
						 "inner join LLClassify C on C.ID = D.DataID and C.Status <> 'rejected'" + \
						 "inner join DTreeCore DT on C.CID = DT.DataID " + \
						 "inner join Nickname N on N.ID = DT.DataID " + \ 
						 "inner join DTreeCore DTC on DTC.DataID = L.DefID " + \  
						 "where L.AttrID = 14 and DTC.SubType = 131 and DTC.Name in ('EDPM Contractor Documents (KPO numbering)', 'EDPM Contractor Documents (Supplier numbering)') " + \  
	 					 "and D.SubType = 136 and D.OwnerID = -2000 and D.Deleted = 0 and N.Nickname <> 'WP' and L.ValStr = :A1 and D.Name <> L.ValStr"
				
				updateItem = Assoc.CreateAssoc()
				status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDM[i][idxDoc-1])
				if IsError(status)
					logItem.SupplierNumber = DDM[i][idxDoc-1]
					logItem.KPONumber = ''
					logItem.Status = 'Error'
					logItem.Description = Str.Format('Error execution: [%1] (A1 = %2)', sqlStr, DDM[i][idxDoc-1])
					logItem.row = i
				elseif (Length(status) > 1)
					
					for r in status
						KPONumberParts = Str.Elements(r.KPONumber, ' ')
						if Length(KPONumberParts) > 1
							temp = {}
							temp = List.SetAdd(temp, KPONumberParts[1])
							temp = List.SetAdd(temp, KPONumberParts[2] + ' ' + KPONumberParts[3])
							temp = List.SetAdd(temp, KPONumberParts[4] + ' ' + KPONumberParts[5] + ' ' + KPONumberParts[6] + ' ' + KPONumberParts[7])
							temp = List.SetAdd(temp, r.KPONumber)
							KPONumbersParts = List.SetAdd(KPONumbersParts, temp)
						end
					end
					
					temp = {}
					indexes = {}
					for j = 1 to Length(KPONumbersParts)
						for k = 1 to Length(status)
							KPONumberParts = Str.Elements(status[k].KPONumber, ' ')
							if Length(KPONumberParts) > 1
								temp = {}
								temp = List.SetAdd(temp, KPONumberParts[1])
								temp = List.SetAdd(temp, KPONumberParts[2] + ' ' + KPONumberParts[3])
								temp = List.SetAdd(temp, KPONumberParts[4] + ' ' + KPONumberParts[5] + ' ' + KPONumberParts[6] + ' ' + KPONumberParts[7])
								if (KPONumbersParts[j][1] == temp[1]) && (KPONumbersParts[j][3] == temp[3]) && (KPONumbersParts[j][2] != temp[2])
									indexes = List.SetAdd(indexes, k)
								end
							end
						end
					end
					
					if Length(indexes) > 1
						max = status[indexes[1]].DataID
						index = indexes[1]
						for k = 1 to Length(status)
							if (status[k].DataID > max) && (k in indexes)
								max = status[k].DataID
								index = k
							end
						end
						indexes = List.SetRemove(indexes, index)
						for k = 1 to Length(indexes)
							RecArray.DropRecord(status, indexes[k])
							for y = 1 to Length(indexes)
								index = indexes[k] 
								if indexes[y] > index
									indexes[y] -= 1	
								end
							end
						end
					end
					
					if (Length(status) == 1)
						
						KPONumberPartsDDM = Str.Elements(DDM[i][idxDoc], ' ')
						if Length(KPONumberPartsDDM) > 1
							temp = {}
							temp = List.SetAdd(temp, KPONumberPartsDDM[1])
							temp = List.SetAdd(temp, KPONumberPartsDDM[2] + ' ' + KPONumberPartsDDM[3])
							temp = List.SetAdd(temp, KPONumberPartsDDM[4] + ' ' + KPONumberPartsDDM[5] + ' ' + KPONumberPartsDDM[6] + ' ' + KPONumberPartsDDM[7])
							temp = List.SetAdd(temp, DDM[i][idxDoc])
							KPONumbersPartsDDM = List.SetAdd(KPONumbersPartsDDM, temp)
						end
						
						
						logItem.SupplierNumber = DDM[i][idxDoc-1]
						logItem.KPONumber = status[1].KPONumber
						if (DDM[i][idxDoc] == status[1].KPONumber)
							logItem.Status = 'OK'
							logItem.Description = 'Document checked and exists.'
							//Add additional data from document category
							attrStatus = .getDocumentAttributes(prgCtx, status[1].DataID)
							if !attrStatus.ok
								logItem.Description = logItem.Description + ' ' + attrStatus.errMsg
							else
								updateItem.index = i
								updateItem.KPONumber = status[1].KPONumber
								updateItem.ECMStatus = attrStatus.ECMStatus
								updateItem.IssueDateFact = attrStatus.IssueDateFact
								updateItem.RevisionReviewDate = attrStatus.RevisionReviewDate
								updateItem.PlannedProgress = attrStatus.PlannedProgress
								updateItem.CurrentProgress = attrStatus.CurrentProgress
								updateItem.KPORTV = attrStatus.KPORTV
								updateItem.RTVDate = attrStatus.RTVDate
								updateItem.CurrentUser = attrStatus.CurrentUser
								logItem.Description = logItem.Description + ' Attributes updated.'
								updateData = List.SetAdd(updateData, updateItem)
							end
						elseif (DDM[i][idxDoc] != status[1].KPONumber)
								dynamic tmp
								for tmp in KPONumbersParts
									if tmp[4] == KPONumbersPartsDDM[1][4]
										if (tmp[1] == KPONumbersPartsDDM[1][1])&& (tmp[3] == KPONumbersPartsDDM[1][3])
											
											logItem.Status = 'OK'
											logItem.Description = 'Document checked and exists.'
											//Add additional data from document category
											attrStatus = .getDocumentAttributes(prgCtx, status[1].DataID)
											if !attrStatus.ok
												logItem.Description = logItem.Description + ' ' + attrStatus.errMsg
											else
												updateItem.index = i
												updateItem.KPONumber = status[1].KPONumber
												updateItem.ECMStatus = attrStatus.ECMStatus
												updateItem.IssueDateFact = attrStatus.IssueDateFact
												updateItem.RevisionReviewDate = attrStatus.RevisionReviewDate
												updateItem.PlannedProgress = attrStatus.PlannedProgress
												updateItem.CurrentProgress = attrStatus.CurrentProgress
												updateItem.KPORTV = attrStatus.KPORTV
												updateItem.RTVDate = attrStatus.RTVDate
												updateItem.CurrentUser = attrStatus.CurrentUser
												logItem.Description = logItem.Description + ' Attributes updated.'
												updateData = List.SetAdd(updateData, updateItem)
											end
										else
											continue
										end
									end
								end		
						elseif (IsUndefined(DDM[i][idxDoc]) || DDM[i][idxDoc] == '')
							logItem.Status = 'OK'
							logItem.Description = 'Document added.'
							updateItem.index = i
							updateItem.KPONumber = status[1].KPONumber
							//Add additional data from document category
							attrStatus = .getDocumentAttributes(prgCtx, status[1].DataID)
							if !attrStatus.ok
								logItem.Description = logItem.Description + ' ' + attrStatus.errMsg
							else
								updateItem.ECMStatus = attrStatus.ECMStatus
								updateItem.IssueDateFact = attrStatus.IssueDateFact
								updateItem.RevisionReviewDate = attrStatus.RevisionReviewDate
								updateItem.PlannedProgress = attrStatus.PlannedProgress
								updateItem.CurrentProgress = attrStatus.CurrentProgress
								updateItem.KPORTV = attrStatus.KPORTV
								updateItem.RTVDate = attrStatus.RTVDate
								updateItem.CurrentUser = attrStatus.CurrentUser
								logItem.Description = logItem.Description + ' Attributes updated.'
							end
							updateData = List.SetAdd(updateData, updateItem)
						else
							logItem.KPONumber = DDM[i][idxDoc]
							logItem.Status = 'Error'
							logItem.Description = Str.Format('Document "%1" in DDM not match document <a href="/otcs/cs.exe/open/%2" target="_blank">%3</a> in system', DDM[i][idxDoc], status[1].DataID, status[1].KPONumber)
						end 
						logItem.row = i
					elseif Length(status) > 1					
						logItem.SupplierNumber = DDM[i][idxDoc-1]
						logItem.Status = 'Multiple Documets for Supplier Number'
						KPONumbers = {}
						descriptions = {}
						for r in status 
							KPONumbers = List.SetAdd(KPONumbers, r.KPONumber)
							descriptions = List.SetAdd(descriptions, Str.Format('<a href="/otcs/cs.exe/open/%1" target="_blank">%2</a>', r.DataID, r.KPONumber))
						end
						logItem.KPONumber = Str.Join(KPONumbers, ' </br> ')
						logItem.Description = 'Check the following links to resolve </br> ' + Str.Join(descriptions, ' </br> ')
						logItem.row = i
					end
				elseif (Length(status) == 1)
					logItem.SupplierNumber = DDM[i][idxDoc-1]
					logItem.KPONumber = status[1].KPONumber
					if (DDM[i][idxDoc] == status[1].KPONumber)
						logItem.Status = 'OK'
						logItem.Description = 'Document checked and exists.'
						//Add additional data from document category
						attrStatus = .getDocumentAttributes(prgCtx, status[1].DataID)
						if !attrStatus.ok
							logItem.Description = logItem.Description + ' ' + attrStatus.errMsg
						else
							updateItem.index = i
							updateItem.KPONumber = status[1].KPONumber
							updateItem.ECMStatus = attrStatus.ECMStatus
							updateItem.IssueDateFact = attrStatus.IssueDateFact
							updateItem.RevisionReviewDate = attrStatus.RevisionReviewDate
							updateItem.PlannedProgress = attrStatus.PlannedProgress
							updateItem.CurrentProgress = attrStatus.CurrentProgress
							updateItem.KPORTV = attrStatus.KPORTV
							updateItem.RTVDate = attrStatus.RTVDate
							updateItem.CurrentUser = attrStatus.CurrentUser
							logItem.Description = logItem.Description + ' Attributes updated.'
							updateData = List.SetAdd(updateData, updateItem)
						end
					elseif (IsUndefined(DDM[i][idxDoc]) || DDM[i][idxDoc] == '')
						logItem.Status = 'OK'
						logItem.Description = 'Document added.'
						updateItem.index = i
						updateItem.KPONumber = status[1].KPONumber
						//Add additional data from document category
						attrStatus = .getDocumentAttributes(prgCtx, status[1].DataID)
						if !attrStatus.ok
							logItem.Description = logItem.Description + ' ' + attrStatus.errMsg
						else
							updateItem.ECMStatus = attrStatus.ECMStatus
							updateItem.IssueDateFact = attrStatus.IssueDateFact
							updateItem.RevisionReviewDate = attrStatus.RevisionReviewDate
							updateItem.PlannedProgress = attrStatus.PlannedProgress
							updateItem.CurrentProgress = attrStatus.CurrentProgress
							updateItem.KPORTV = attrStatus.KPORTV
							updateItem.RTVDate = attrStatus.RTVDate
							updateItem.CurrentUser = attrStatus.CurrentUser
							logItem.Description = logItem.Description + ' Attributes updated.'
						end
						updateData = List.SetAdd(updateData, updateItem)
					else
						logItem.KPONumber = DDM[i][idxDoc]
						logItem.Status = 'Error'
						logItem.Description = Str.Format('Document "%1" in DDM not match document <a href="/otcs/cs.exe/open/%2" target="_blank">%3</a> in system', DDM[i][idxDoc], status[1].DataID, status[1].KPONumber)
					end 
					logItem.row = i
				else
					logItem.SupplierNumber = DDM[i][idxDoc-1]
					logItem.KPONumber = DDM[i][idxDoc] 
					logItem.Status = 'Missed'
					logItem.Description = 'There is no document with Supplier Number in the system'
					logItem.row = i
				end
				idx +=1
				logData = List.SetAdd(logData, logItem)
			end
		end
		
		if (idx == 0)
			response.ok = False
			response.errMsg = 'Documement section not filled in DDM'
			File.Delete(File.StringToFile(fmpath))
		end	
		
		if (response.ok && Length(updateData) > 0)
			object wb = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelWorkbook)
			status = wb.openFile(fmpath)
			if !status.ok
				response.ok = status.ok
				response.errMsg = 'Error openind DDM for Update'
				OS.Delete(wb)
				File.Delete(File.StringToFile(fmpath))
			end
			
			if (response.ok)
				for i = 1 to Length(updateData)
					status = wb.setCellValue(0, updateData[i].index-1, idxDoc-1, updateData[i].KPONumber)
					if !status.ok
						response.ok = status.ok
						response.errMsg = Str.Format('Could not update value %1 in row %2 (%3)', updateData[i].KPONumber, i+1, status.errMsg)
						OS.Delete(wb)
						File.Delete(File.StringToFile(fmpath))
					end
					//Put additional category attributes to Excel
					if idxECMStatus != -1
						status = wb.setCellValue(0, updateData[i].index-1, idxECMStatus-1, updateData[i].ECMStatus)
						if !status.ok
							response.ok = status.ok
							response.errMsg = Str.Format('Could not update value %1 in row %2 (%3)', updateData[i].ECMStatus, i+1, status.errMsg)
							OS.Delete(wb)
							File.Delete(File.StringToFile(fmpath))
						end
					end
					if idxIssueDateFact != -1
						status = wb.setCellValue(0, updateData[i].index-1, idxIssueDateFact-1, updateData[i].IssueDateFact)
						if !status.ok
							response.ok = status.ok
							response.errMsg = Str.Format('Could not update value %1 in row %2 (%3)', updateData[i].IssueDateFact, i+1, status.errMsg)
							OS.Delete(wb)
							File.Delete(File.StringToFile(fmpath))
						end
					end
					if idxRevisionReviewDate != -1
						status = wb.setCellValue(0, updateData[i].index-1, idxRevisionReviewDate-1, updateData[i].RevisionReviewDate)
						if !status.ok
							response.ok = status.ok
							response.errMsg = Str.Format('Could not update value %1 in row %2 (%3)', updateData[i].RevisionReviewDate, i+1, status.errMsg)
							OS.Delete(wb)
							File.Delete(File.StringToFile(fmpath))
						end
					end
					if idxPlannedProgress != -1
						status = wb.setCellValue(0, updateData[i].index-1, idxPlannedProgress-1, updateData[i].PlannedProgress)
						if !status.ok
							response.ok = status.ok
							response.errMsg = Str.Format('Could not update value %1 in row %2 (%3)', updateData[i].PlannedProgress, i+1, status.errMsg)
							OS.Delete(wb)
							File.Delete(File.StringToFile(fmpath))
						end
					end
					if idxCurrentProgress != -1
						status = wb.setCellValue(0, updateData[i].index-1, idxCurrentProgress-1, updateData[i].CurrentProgress)
						if !status.ok
							response.ok = status.ok
							response.errMsg = Str.Format('Could not update value %1 in row %2 (%3)', updateData[i].CurrentProgress, i+1, status.errMsg)
							OS.Delete(wb)
							File.Delete(File.StringToFile(fmpath))
						end
					end
					if idxKPORTV != -1
						status = wb.setCellValue(0, updateData[i].index-1, idxKPORTV-1, updateData[i].KPORTV)
						if !status.ok
							response.ok = status.ok
							response.errMsg = Str.Format('Could not update value %1 in row %2 (%3)', updateData[i].KPORTV, i+1, status.errMsg)
							OS.Delete(wb)
							File.Delete(File.StringToFile(fmpath))
						end
					end
					if idxRTVDate != -1
						status = wb.setCellValue(0, updateData[i].index-1, idxRTVDate-1, updateData[i].RTVDate)
						if !status.ok
							response.ok = status.ok
							response.errMsg = Str.Format('Could not update value %1 in row %2 (%3)', updateData[i].RTVDate, i+1, status.errMsg)
							OS.Delete(wb)
							File.Delete(File.StringToFile(fmpath))
						end
					end
					if idxCurrentUser != -1
						status = wb.setCellValue(0, updateData[i].index-1, idxCurrentUser-1, updateData[i].CurrentUser)
						if !status.ok
							response.ok = status.ok
							response.errMsg = Str.Format('Could not update value %1 in row %2 (%3)', updateData[i].CurrentUser, i+1, status.errMsg)
							OS.Delete(wb)
							File.Delete(File.StringToFile(fmpath))
						end
					end
				end
			end
			
			if (response.ok)
				status = wb.saveWorkbookToFile(fmpath)
				if !status.ok
					response.ok = status.ok
					response.errMsg = Str.Format('Could not save temporrary file (%1)', status.errMsg)
					OS.Delete(wb)
					File.Delete(File.StringToFile(fmpath))
				end
			end
			
			if (response.ok)
				status = $KPOTRANSMITTALEXTENSION.Utils.AddVersion(prgCtx, fmpath, node.pName, node, 'xlsx')
				if !status.ok
					response.ok = status.ok
					response.errMsg = status.errMsg
					OS.Delete(wb)
					File.Delete(File.StringToFile(fmpath))
				end
			end
			
			if (response.ok)
				OS.Delete(wb)
				File.Delete(File.StringToFile(fmpath))
			end
		else
			File.Delete(File.StringToFile(fmpath))
		end
		
		response.logData = logData
		return response
	end
	
	function string getErrorAsString(assoc err)
		
		string res = ''
		dynamic e
		for e in err.errorList
			res += Str.format("%1;", e.errMsg)
		end
		
		return res
	end
	
	function Assoc getDocumentAttributes(Object prgCtx, Integer nodeID)
		
		/*Returns following attributes
		 * 1.	ECM Status 
		 * 2.	Issue Date (Fact)
		 * 3.	Revision Review Date
		 * 4.	Planned Progress
		 * 5.	Current Progress
		 * 6.	KPO RTV
		 * 7.	RTV Date
		 * 8.	Current user
		 */
		 
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = true
		
		DAPINODE document = DAPI.GetNodeByID(prgCtx.fDSession.fSession, nodeID)
		if IsError(document)
			retVal.ok = false
			retVal.errMsg = 'Could not get Document Node'
			return retVal
		end
		Integer CatID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID(prgCtx, document.pID);
		if IsDefined(CatID)
			
			Object attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( prgCtx, document.pID, document.pVersionNum )
			attrData.DBGet()
			
			Integer attrId
			String dictionaryTableName, currentPrimaryKey
			Dynamic dictionaryValue
			Assoc status
			List cat
			Integer j
			for cat in Assoc.Keys( attrData.fDefinitions )
				for j = 1 to Length( attrData.fDefinitions.( cat ).Children )
					if attrData.fDefinitions.( cat ).Children[j].DisplayName == 'ECM Status'
						attrId = attrData.fDefinitions.( cat ).Children[j].ID
						dictionaryTableName = attrData.fDefinitions.( cat ).Children[j].DictionaryTableName	
						currentPrimaryKey = attrData.fDefinitions.( cat ).Children[j].CurrentPrimaryKey	
						dictionaryValue = attrData.fData.( cat ).Values[1].( attrId ).Values[1]
						status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(prgCtx, 'Attr_Code', dictionaryTableName, currentPrimaryKey, dictionaryValue)
						if status.ok
							retVal.ECMStatus = status.value
						end
						status = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordAttrValue(prgCtx, 'Attr_Description', dictionaryTableName, currentPrimaryKey, dictionaryValue)
						if status.ok
							retVal.ECMStatus = retVal.ECMStatus + ' - ' + status.value
						end
						if !IsFeature(retVal, 'ECMStatus')
							retVal.ECMStatus = ''
						end
					end				
					if attrData.fDefinitions.( cat ).Children[j].DisplayName == 'Issue Date (Fact)'
						attrId = attrData.fDefinitions.( cat ).Children[j].ID
						retVal.IssueDateFact = attrData.fData.( cat ).Values[1].( attrId ).Values[1]
					end
					if attrData.fDefinitions.( cat ).Children[j].DisplayName == 'Revision Review Date'
						attrId = attrData.fDefinitions.( cat ).Children[j].ID
						retVal.RevisionReviewDate = attrData.fData.( cat ).Values[1].( attrId ).Values[1]
					end		
					if attrData.fDefinitions.( cat ).Children[j].DisplayName == 'Planned Progress'
						attrId = attrData.fDefinitions.( cat ).Children[j].ID
						retVal.PlannedProgress = attrData.fData.( cat ).Values[1].( attrId ).Values[1]
					end		
					if attrData.fDefinitions.( cat ).Children[j].DisplayName == 'Current Progress'
						attrId = attrData.fDefinitions.( cat ).Children[j].ID
						retVal.CurrentProgress = attrData.fData.( cat ).Values[1].( attrId ).Values[1]
					end
					if attrData.fDefinitions.( cat ).Children[j].DisplayName == 'KPO RTV'
						attrId = attrData.fDefinitions.( cat ).Children[j].ID
						retVal.KPORTV = attrData.fData.( cat ).Values[1].( attrId ).Values[1]
					end
					if attrData.fDefinitions.( cat ).Children[j].DisplayName == 'RTV Date'
						attrId = attrData.fDefinitions.( cat ).Children[j].ID
						retVal.RTVDate = attrData.fData.( cat ).Values[1].( attrId ).Values[1]
					end
					if attrData.fDefinitions.( cat ).Children[j].DisplayName == 'Current user'
						attrId = attrData.fDefinitions.( cat ).Children[j].ID
						retVal.CurrentUser = attrData.fData.( cat ).Values[1].( attrId ).Values[1]
					end
				end
			end
		else
			retVal.ok = false
			retVal.errMsg = 'Could not get Document Category'
		end
		
		return retVal
	end
end
