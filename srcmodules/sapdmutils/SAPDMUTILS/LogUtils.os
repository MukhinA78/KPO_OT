package SAPDMUTILS

public object LogUtils inherits SAPDMUTILS::SapdmutilsRoot

	public function logCustomMessage(String moduleName, String message)
		Frame single;
		Integer maxLogSize = 100000000 //100 Mb
		String fileFullPath
		Boolean criticalFreeSpace = FALSE
		
		//Wait for 30 seconds
		single = $sapdmutils.BlockingMutex.TryLockTimeout("sapdmutils::logCustomMessage", 30)
		if (single)
			//Check disk space
			if (File.FreeSpace() < maxLogSize)
				//Free space is critical
				criticalFreeSpace = TRUE
			end
			
			fileFullPath = Str.Format("%1logs\%2.log", File.StartupDir(), moduleName)
			
			File f = File.Open(fileFullPath, File.AppendMode)
			if (!IsError(f))
				String messageText = Date.DateToString(Date.Now(), "[%Y/%m/%d %H:%M:%S]") + " - " + message
				Boolean result = File.Write(f, messageText)
				
				//If failed to log
				if (!result)
					$sapdmutils.utils.logMessage("sapdmutils" ,"Error writing to log file " + fileFullPath + " Error message failed to write: " + messageText, 1)
				end
				
				//No free space on disk!
				if (criticalFreeSpace)
					result = File.Write(f, Date.DateToString(Date.Now(), "[%Y/%m/%d %H:%M:%S]") + " - " + "WARNING! Disk drive free space is depleating!" )
				end
							
				File.Close(f)
			else
				$sapdmutils.utils.logMessage("sapdmutils" ,"Error opening log file: " + fileFullPath, 1)
			end
					
			//Check if file size exeeded all limits
			Assoc stat = File.Stat(fileFullPath)
			if (stat.st_size > maxLogSize)
				String newFileName = Str.Format("%1logs\%2_%3.log", File.StartupDir(), moduleName, Date.DateToString(Date.Now(), "%Y_%m_%d"))
				Boolean result = File.Rename(fileFullPath, newFileName)
				if (!result)
					$sapdmutils.utils.logMessage("sapdmutils", "Error renaming log file " + fileFullPath + "to " + newFileName, 1)
				end
			end		
		end
	end

	/*
	Author: Oleg Khripko
	Purpose: Wright log message to DB table SAPDM_CS_LOG
	*/
	
	public function Boolean LogDBMessage( Object prgCtx, String component, String method, String logMsg )
		
		//**?????????? ????????????? ????????????
		Object		uapiCtx = prgCtx.USession()
		Integer		userId = isDefined(uapiCtx.fUserID) ?uapiCtx.fUserID :-1
		//**???????????? ????????? ?? ?????
		if length(logMsg) > 2000
			logMsg = logMsg[1:1990]
		end
		CAPICONNECT LLConnect = prgCtx.fDBConnect.fConnection
		Dynamic		dbResults
		String		sqlStr  = "INSERT INTO SAPDM_CS_LOG VALUES (SAPDM_SEQ_CS_LOG.Nextval,:A1,:A2,:A3,sysdate,:A4)"
		if !IsError( CAPI.StartTransaction( LLConnect ) )
			dbResults = CAPI.Exec( LLConnect, sqlStr, component, method, userId, logMsg )
			if IsError( dbResults )
				CAPI.EndTransaction( LLConnect, CAPI.ROLLBACK )
				return false
			elseif Str.ValueToString(dbResults) == 'L1'
				CAPI.EndTransaction( LLConnect, CAPI.COMMIT )
				return true
			end
			CAPI.EndTransaction( LLConnect, CAPI.ROLLBACK )
		end
		
		return false
	end

	/*
	Purpose: Function save message to the thread log 
	Parameters:
		moduleName (String) - module name
	 	message(String) - message to save
		messageLevel(Integer) = 0 - very bad error
								1 - error
								2 - warning
								3 - info
								4 - debug
								5 - debug
	*/
	
	public function logMessage(String moduleName, String message, Integer messageLevel = 1)
		Date 		nowDate = Date.Now()
		String 		debugLevelString = $Kernel.SystemPreferences.GetPref('sapdmutils', 'loglevel','0') 
		if (!IsDefined(debugLevelString))
			debugLevelString = "0"
		end
		Integer debugLevel = Str.StringToValue(debugLevelString)
	 
		if (!IsDefined(debugLevel))
			debugLevel = 0
		end	
		
		if (debuglevel>=messageLevel)
			String messageText = Date.DateToString(nowDate,"[%Y%m%d %H:%M:%S]") +" - Level " + Str.ValueToString(messageLevel) +" - "  +moduleName +": "+ message
			if (messageLevel == 1)
				echoError(messageText )
			elseif (messageLevel == 2)
				echoWarn(messageText )
			elseif (messageLevel == 3)
				echoInfo( messageText)
			elseif (messageLevel == 4)
				echoInfo( messageText)
			elseif (messageLevel >= 5)
				echoInfo( messageText)
			end
			
		end
	end

end
