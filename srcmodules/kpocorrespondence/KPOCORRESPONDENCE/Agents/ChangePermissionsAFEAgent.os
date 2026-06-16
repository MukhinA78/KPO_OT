package KPOCORRESPONDENCE::Agents

public object ChangePermissionsAFEAgent inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE Agents'#
	override	Integer	fAgentID = 9021
	override	Boolean	fEnabled = TRUE
	public		Integer	fUserID = 1000
	public 		String	fLogFile = "C:\OPENTEXT\logs\afeagent.txt"
	override function Assoc Execute()
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic res
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = true
		retVal.errMsg = ''
		String logFile = .fLogFile
		String tempStr
		
		tempStr = "*** Agent started ***"
		$KPOCORRESPONDENCE.Utils.AgentLog(tempStr,	logFile)
		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'AFEAgent' )
		
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings kpocorrespondence:AFEAgent"
		end
		
		Integer rootFolderID = res.RootFolder
		Boolean extendedLog = res.ExtendedLog
		
		List childNodeIDs = $KPOCORRESPONDENCE.Utils.GetListAllSubNodeIDs(prgCtx, rootFolderID)
		Integer nodeID
		Integer successCount, errorCount
		for nodeID in childNodeIDs
			res = $KPOCORRESPONDENCE.AFEUtils.ChangePermissionsAFE(prgCtx, nodeID)
			if res.ok
				successCount += 1
				if(extendedLog)
					tempStr = 	"nodeID: " + Str.String(nodeID) + \
								", attrValue: " + Str.String(res.value.attrValue) + \
								", status: " + res.value.status + \
								", permissions(groupID=permMask): " + res.value.perms + \
								", name: " + res.value.nodeName
					if IsDefined(res.errMsg) && Length(res.errMsg) > 0
						tempStr += ", errMsg: " + res.errMsg
					end
					
					$KPOCORRESPONDENCE.Utils.AgentLog(tempStr,	logFile)
				end
			else
				errorCount += 1
				if(extendedLog)
					tempStr = 	"nodeID: " + Str.String(nodeID) + ", Note: " + res.errMsg
					$KPOCORRESPONDENCE.Utils.AgentLog(tempStr,	logFile)
				end
			end
			
		end	
		
		retVal.value =	"Agent executed. Node count = " + Str.String(Length(childNodeIDs)) + \
						", success = " + Str.String(successCount) + \ 
						", skipped = " + Str.String(errorCount)
						
		$KPOCORRESPONDENCE.Utils.AgentLog(retVal.value,	logFile)
		
		return retVal
	end
end