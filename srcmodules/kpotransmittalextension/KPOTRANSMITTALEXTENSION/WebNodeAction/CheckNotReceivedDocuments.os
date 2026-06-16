package KPOTRANSMITTALEXTENSION::WebNodeAction

public object CheckNotReceivedDocuments inherits KPOTRANSMITTALEXTENSION::WebNodeAction::WebNodeAction

	override boolean fEnabled = True
	override String fWebScript = 'CheckNotReceivedDocuments.html'
	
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
		Boolean hasErr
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
				
				
				if (projectName == '')
					if isDefined( Str.Locate(Str.Upper(status.row[2]),Str.Upper(projectNameAlias)) )
						projectName = status.row[2]
					end
				end
	
				
				row += 1
				status = fileReader.readNextRow()
				
				if !status.ok
					response.ok = status.ok
					response.errMsg = status.errMsg
					fileReader.closeFile()
					OS.Delete(fileReader)
				end
			end 
			
			fileReader.closeFile()
			OS.Delete(fileReader)
		end
		
		if (idxHeaderRow > Length(DDM))
			response.ok = False
			response.errMsg = 'DDM is incorrect. Please check.'
		end
		
		for i = settings.DDMDisciplineRow+1 to Length(DDM)
			if 	IsUndefined(DDM[i][settings.DDMDocColumn])
				logItem = Assoc.CreateAssoc()
				logItem.DocumentNumber 	= DDM[i][2]
				logItem.Discipline 		= DDM[i][4]
				LogItem.DocumentTitle	= DDM[i][5]
			end
			logData = List.SetAdd(logData, logItem)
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
