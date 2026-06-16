package KPOHR::Agent

public object CreatePositionFolders inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9022
	override	Boolean	fEnabled = TRUE
	public		Integer	fUserID = 1000
	public 		String	fLogFile = "C:\OPENTEXT\logs\agents\create_position_folders_agent.txt"
	
	override function Assoc Execute()	
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic res
		Assoc retVal = Assoc{'ok':true, 'errMsg':''}
		String logFile = .fLogFile
		String tempStr
		
		tempStr = "*** Agent started ***"
		$SSCOMMON.Utils.AgentLog(tempStr, logFile)
		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'CreatePositionFoldersAgent' )
				
		if IsUndefined( res ) or IsError( res )
				retVal.ok = false
				retVal.errMsg = "Cannot read settings kpohr:CreatePositionFoldersAgent"
				$SSCOMMON.Utils.AgentLog(retVal.errMsg, logFile)
				return retVal
		end		
		
		Integer rootFolderID = res.RootFolder
		Integer templateFolderID = res.TemplateFolder
		//for test
		//Integer rootFolderID = 2602418
		
		//Get parent folder
		DAPINODE parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, rootFolderID)
		if IsError( parentNode )
			retVal.ok = false
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetParentNode] + " " + Str.String(parentNode)
			$SSCOMMON.Utils.AgentLog(retVal.errMsg, logFile)
			return retVal
		end
		
		//Get template folder
		DAPINODE templateNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, templateFolderID)
		if IsError( templateNode )
			retVal.ok = false
			retVal.errMsg = [KPOCORRESPONDENCE_ERRORS.CannotGetTemplateNode] + " " + Str.String(templateNode)
			$SSCOMMON.Utils.AgentLog(retVal.errMsg, logFile)
			return retVal
		end
		
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"SELECT t.POSITION_DOCNUM" + \
						", t.POSITION_NAME" + \
						", t.POSITION_NAME_RUS" + \
						" FROM KPO_HR_Positions t"
		dbResults = CAPI.Exec( LLConnect, sqlStatement)
				
		if IsError( dbResults )
			retVal.ok = FALSE
			retVal.errMsg = Str.String(dbResults)
			return retVal
		end
		
		Dynamic row
		for row in dbResults
			
			String nodeName = row.POSITION_NAME + " (" + Str.String(row.POSITION_DOCNUM) + ")"
			res = $KPOHR.Utils.CreateFolder(prgCtx, nodeName, parentNode, templateNode, Str.String(row.POSITION_DOCNUM) )
			
			//we do not consider it a mistake if the folder already exists
			if !res.ok && IsDefined(Str.LocateI(res.errMsg, "Folder already exists"))
				continue
			end
			
			if !res.ok
				$SSCOMMON.Utils.AgentLog(res.errMsg, logFile)
			else
				tempStr = "Folder created: ID = " + Str.String(res.value.pID) + " NAME = " +  res.value.pName
				$SSCOMMON.Utils.AgentLog(tempStr, logFile)
			end	
		end
		
		return retVal
	end
end
