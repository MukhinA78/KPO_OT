package KPOTRANSMITTALEXTENSION::WebNodeAction

public object CheckDDMRecipients inherits KPOTRANSMITTALEXTENSION::WebNodeAction::WebNodeAction

	override boolean fEnabled = True
	override String fWebScript = 'CheckDDMRecipients.html'
	
	override function list _Nodetypes()
		
		return { $TypeDocument }
	end
	
	override function assoc _SubclassExecute(object webNode, record request)
		
		Assoc response = ._NewResponse()
		Object prgCtx = request.prgCtx
		DAPINODE node = request.node
		Dynamic status, result
		
		List logData = {}
		Assoc settings
		DAPIVERSION csvVers
		Object fileReader
		String uuid
		String fmpath
		List DDM = {}
		List l = {}
		Integer row = 0
		Integer idxHeaderRow, idxDiscipFirst, idxDiscipLast, i, j, t,  idRowsStart 
		Integer  participatingDiscipline = 0
		Assoc logItem
		String sqlStr, query
		List Disciplines, EngineerLogins, SharedMailboxes, descriptions
		Record r
		List logins
		Boolean hasErr, deletedUser
		String projectName = '', projectNameAlias = 'Project Name:'
		Integer	progectID
		
		response.ok = True
		
		status = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
		if ( isNotError( status ) && isDefined( status ) ) 
			settings = status
			idxHeaderRow = settings.DDMDisciplineRow
			idRowsStart = idxHeaderRow + 1
			idxDiscipFirst = settings.DDMDisciplineFirstColumn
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
				
				//TEM start - TO DO -> settings to Admin Panel
				if (projectName == '')
					//Dynamic q = Str.Locate(Str.Upper(status.row[2]),Str.Upper(projectNameAlias))
					//Dynamic w = Str.Upper(status.row[2])
					if isDefined( Str.Locate(Str.Upper(status.row[2]),Str.Upper(projectNameAlias)) )
						projectName = status.row[2]
					end
				end
				//TEM end
				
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
		
		if (idxHeaderRow > Length(DDM))
			response.ok = False
			response.errMsg = 'DDM is incorrect. Please check.'
		end
		
		//TEM start - get Project
		//sqlStr = "select Attr_RecordID from KPO_EDPM_ProjectNames where UPPER(Attr_Description) = LTRIM(RTRIM((REPLACE(UPPER('%1'),'PROJECT NAME:',''))))"
		//in DDM - "Project Name: WELL 9883 (PA_01) ARRANGEMENT. HOOK UP AND CONNECTION"
		//in Projects Dictionary and BulkUpload - "Well 9883 (PA_01) Arrangement. Hook-Up and Connection"
		
		if (response.ok)
			if !isDefined(projectName)
				response.ok = False
				response.errMsg = 'Cannot find Project Name in DDM. Please check.'
			else	
				sqlStr = "select Attr_RecordID from KPO_EDPM_ProjectNames where UPPER(REPLACE(Attr_Description,'-', ' ')) = LTRIM(RTRIM((REPLACE(UPPER('%1'),'PROJECT NAME:',''))))" + \
						" or UPPER(Attr_Description) = LTRIM(RTRIM((REPLACE(UPPER('%1'),'PROJECT NAME:',''))))" //TEM fixed -> maybe move to category
				sqlStr = Str.Format(sqlStr, projectName)
				status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
				
				if IsError(status)
					response.ok = False
					response.errMsg = Str.Format('Error execution: [%1] (A1 = %2)', sqlStr, projectName)
				elseif (Length(status) == 0)
					response.ok = False
					response.errMsg = 'Project does not exist in Dictionary'
				elseif (Length(status) > 1)
					response.ok = False
					response.errMsg = 'There is dublicated projects in Dictionary'
				else
					progectID = status[1].Attr_RecordID
				end	
			end
		end
		//TEM end - get Project
		
		if (response.ok)
			idxDiscipLast = idxDiscipFirst
			while IsDefined(DDM[idxHeaderRow][idxDiscipLast])
				idxDiscipLast += 1
			end
			
			idxDiscipLast -= 1 
			if IntegerType == Type(DDM[idxHeaderRow][idxDiscipLast])
				idxDiscipLast -= 1
			end
			
			for i = idxDiscipFirst to idxDiscipLast
			//TO-DO AD
				for t = idRowsStart to Length(DDM)
					if isDefined(DDM[t][i])
						participatingDiscipline = 1
						//t= t+1
						break
					end
					//t = t+1
				end
				
				sqlStr = Str.Format("select Attr_Discipline as Discipline, Attr_SharedMail as SharedMail, Attr_RecordID from KPO_EDPM_DisciplineEngineers where UPPER(Attr_Discipline) = UPPER('%1')", DDM[idxHeaderRow][i])
				logItem = Assoc.CreateAssoc()
				status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
				if IsError(status)
					logItem.DDMDiscipline = DDM[idxHeaderRow][i]
					logItem.DictionaryDiscipline = ''
					logItem.EnginnerLogins = ''
					logItem.SharedMailbox = ''
					logItem.Status = 'Error'
					logItem.Description = Str.Format('Error execution: [%1] (A1 = %2)', sqlStr, DDM[idxHeaderRow][i])
				elseif (Length(status) == 0)
					logItem.DDMDiscipline = DDM[idxHeaderRow][i]
					logItem.DictionaryDiscipline = ''
					logItem.EnginnerLogins = ''
					logItem.SharedMailbox = ''
					logItem.Status = 'Error'
					logItem.Description = 'Discipine does not exist in Dictionary'
				elseif (Length(status) > 1)
					Disciplines = {} 
					EngineerLogins = {} 
					SharedMailboxes = {}
					for r in status
						Disciplines = List.SetAdd(Disciplines, r.Discipline)
						SharedMailboxes = List.SetAdd(SharedMailboxes, r.SharedMail)
					end
					logItem.DDMDiscipline = DDM[idxHeaderRow][i]
					logItem.DictionaryDiscipline = Str.Join(Disciplines, ' </br> ')
					logItem.EnginnerLogins = Str.Join(EngineerLogins, ' </br> ') //TEM TODO
					logItem.SharedMailbox = Str.Join(SharedMailboxes, ' </br> ')
					logItem.Status = 'Error'
					logItem.Description = 'There is dublicated discilines in Dictionary'
				else
					if (status[1].Discipline != DDM[idxHeaderRow][i])
						logItem.DDMDiscipline = DDM[idxHeaderRow][i]
						logItem.DictionaryDiscipline = status[1].Discipline
						logItem.SharedMailbox = status[1].SharedMail
						logItem.Status = 'Error'
						logItem.Description = 'Discipine from DDM not equal to disciline in Dictionary'
					else
						hasErr = False
						deletedUser = False
						descriptions = {}
						EngineerLogins = {}
						//TEM start - checking of new dictionary
						/*logins = Str.Elements(status[1].EngineerLogins, ';')
						for j = 1 to Length(logins)
							query = 'select Name from KUAF where UPPER(Name) = UPPER(:A1)'
							result = CAPI.Exec(prgCtx.fDBConnect.fConnection, query, logins[j])
							if IsError(result)
								hasErr = True
								descriptions = List.SetAdd(descriptions, Str.Format('Error execution: [%1] (A1 = %2)', query, logins[j]))
							elseif (Length(result) == 0)
								hasErr = True
								descriptions = List.SetAdd(descriptions, Str.Format('Login "%1" does not exists in system', logins[j]))
							else
								if (logins[j] != result[1].Name)
									hasErr = True
									descriptions = List.SetAdd(descriptions, Str.Format('Login "%1" in Dictionary not equal login "%2" in system', logins[j], result[1].Name))
								end
							end
						end*/
						
						query = "select DP.userID, DP.userLogin, U.Deleted " + \
								",count(GU.ChildID) as GroupCount " + \
								"from KPO_EDPM_DisciplinesForProjects DP " + \
								"left join KUAF U on DP.userID = U.ID " + \
								"left join KUAFChildren GU on GU.ChildID = U.ID and GU.ID in (select G.ID from KUAF G where G.Name in ('PED : EDPM Approvers','PED : EDPM Reviewers') and G.Type = 1 ) " + \
								"where DP.projectID = %1 and DP.disciplineID = %2 " + \
								"group by DP.userID, DP.userLogin, U.Deleted"

						query = Str.Format(query, progectID, status[1].Attr_RecordID)
						result = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
						
						if IsError(result)
							hasErr = TRUE
							descriptions = List.SetAdd(
											descriptions,
											Str.Format( 'Error execution: [%1] (A1 = %2, A2 = %3)', query, progectID, status[1].Attr_RecordID ) )

						elseif ( Length( result ) == 0 )
							hasErr = TRUE
							descriptions = List.SetAdd(
											descriptions,
											Str.Format( 'Check Discipline "%1" for project "%2". Please go to Enterprise -> EDPM -> DDM -> Disciplines dictionary.', status[1].Discipline, projectName ) )

						else
							for j = 1 to Length(result)
								EngineerLogins = List.SetAdd(EngineerLogins,result[j].userLogin)
								if ( result[j].Deleted == 1 )
									hasErr = TRUE
									deletedUser = TRUE
									descriptions = List.SetAdd(
												descriptions,
												Str.Format( 'Login "%1" is deleted in system', result[j].userLogin ) )

								elseif (result[j].GroupCount == 0)
									hasErr = TRUE
									descriptions = List.SetAdd(
												descriptions,
												Str.Format( 'Login "%1" is not in "PED : EDPM Approvers" or "PED : EDPM Reviewers groups"', result[j].userLogin ) )

								end								
							end	

						end
	
						//TEM end - checking of new dictionary
						
						result = $RECIPIENTS.Utils.GetContactIDFromName(prgCtx, status[1].Discipline) 
						if !result.ok
							hasErr = True
							descriptions = List.SetAdd(descriptions, Str.Format('Transmital Contact does not exists for Discipline "%1" in system. Please go to Enterprise -> Recipients -> Contacts -> Discipline Contacts to create it. Note Contact Name should be equal to Discipline in DDM. [%2]', status[1].Discipline, result.errMsg))
						end
						
						logItem.DDMDiscipline = DDM[idxHeaderRow][i]
						logItem.DictionaryDiscipline = status[1].Discipline
						logItem.EnginnerLogins = Str.ValueToString(EngineerLogins)
						logItem.SharedMailbox = status[1].SharedMail
						if (hasErr && participatingDiscipline == 1) || deletedUser
							logItem.Status = 'Error'
							logItem.Description = Str.Join(descriptions, ' </br> ')
						else
							logItem.Status = 'OK'
							logItem.Description = 'Checked'
						end
						participatingDiscipline = 0
					end
				end
				logData = List.SetAdd(logData, logItem)
			end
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
end
