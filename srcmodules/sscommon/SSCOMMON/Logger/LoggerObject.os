package SSCOMMON::Logger

public Object LoggerObject inherits KERNEL::KernelRoot
	public string fLoggerName = 'sscommon'
	public boolean fWriteFile = true
	public boolean fWriteDB = true
	public integer fDBLogLevel = 1
	public integer fFileLogLevel = 1 //0 - off, 1 - Error, 2 - Warning, 3 - Info
	public list fValidArgs = {'nodeid', 'workid', 'subworkid', 'taskid', 'timing', 'guid'}
	public date fConfigUpdated

	public function objref New(string loggerName = undefined, string logDirName = undefined)

		ObjRef f = OS.NewTemp(this)
		if isDefined(loggerName) && (loggerName != '')
			f.fLoggerName = loggerName
		end
		String defaultLogLevel = $Kernel.SystemPreferences.getPref('kpologger', f.fLoggerName + '_level', '1')
		f.fDBLogLevel = Str.stringToValue($Kernel.SystemPreferences.getPref('kpologger', f.fLoggerName + '_db_level', defaultLogLevel))
		f.fFileLogLevel = Str.stringToValue($Kernel.SystemPreferences.getPref('kpologger', f.fLoggerName + '_file_level', defaultLogLevel))

		f.fWriteFile = Str.stringToValue($Kernel.SystemPreferences.getPref('kpologger', f.fLoggerName + '_file', 'true'))
		f.fWriteDB = Str.stringToValue($Kernel.SystemPreferences.getPref('kpologger', f.fLoggerName + '_db', 'true'))
		
		f.fConfigUpdated = Date.Now()
		return f
	end

	public function assoc log(assoc res, boolean stackCrawl = false)
		if res.ok
			.logInfo(Str.string(res.value), undefined, stackCrawl)
		elseif isFeature(res, 'warn') and res.warn
			.logWarning(res.errMsg, undefined, stackCrawl)
		elseif isFeature(res, 'warning') and res.warning
			.logWarning(res.errMsg, undefined, stackCrawl)
		else
			.logError(res.errMsg, undefined, stackCrawl)
		end

		return res
	end

	public function logInfo(dynamic value, dynamic args = undefined, boolean stackCrawl = false,  boolean checkMsg = false)
		.checkConfig()
		
		if (.fDBLogLevel < 3) && (.fFileLogLevel < 3)
			return void
		end
		string message
		if !checkMsg
			message = .createMessage(value, args)
		else
			message = $sscommon.Utils.isString(value) ? value : Str.ValueToString(value)
		end

		if stackCrawl
			message += ' ' + System.ThreadStackCrawl(true)
		end

		if .fWriteFile && (.fFileLogLevel >= 3)
			.logToFile('INFO', message)
		end

		if .fWriteDB && (.fDBLogLevel >= 3)
			.logToDB('INFO', message, $sscommon.Utils.isNotEmpty(args) && $sscommon.Utils.isAssoc(args) ? args : undefined)
		end

	end

	public function logWarning(dynamic value, dynamic args = undefined, boolean stackCrawl = false, boolean checkMsg = false)
		.checkConfig()
		
		if (.fDBLogLevel < 2) && (.fFileLogLevel < 2)
			return void
		end

		string message
		if !checkMsg
			message = .createMessage(value, args)
		else
			message = $sscommon.Utils.isString(value) ? value : Str.ValueToString(value)
		end

		if stackCrawl
			message += ' ' + System.ThreadStackCrawl(true)
		end

		if .fWriteFile && (.fFileLogLevel >= 2)
			.logToFile('WARNING', message)
		end

		if .fWriteDB && (.fDBLogLevel >= 2)
			.logToDB('WARNING', message, $sscommon.Utils.isNotEmpty(args) && $sscommon.Utils.isAssoc(args) ? args : undefined)
		end
	end

	public function logError(dynamic value, dynamic args = undefined, boolean stackCrawl = false, boolean checkMsg = false, boolean verbose = true)
		.checkConfig()
		
		if (.fDBLogLevel < 1) && (.fFileLogLevel < 1)
			return void
		end

		string message
		if !checkMsg
			message = .createMessage(value, args)
		else
			message = $sscommon.Utils.isString(value) ? value : Str.ValueToString(value)
		end


		if stackCrawl
			message += Str.LF + System.ThreadStackCrawl(verbose)
		end

		if .fWriteFile && (.fFileLogLevel >= 1)
			.logToFile('ERROR', message)
		end

		if .fWriteDB && (.fDBLogLevel >= 1)
			.logToDB('ERROR', message, $sscommon.Utils.isNotEmpty(args) && $sscommon.Utils.isAssoc(args) ? args : undefined)
		end
	end

	public function logToFile(string level, string message)
		if $CSIDE
			switch level
				case 'ERROR'
					echoError(Str.format('[%1] %2',.fLoggerName, message));
				end
				case 'WARNING'
					echoWarn(Str.format('[%1] %2',.fLoggerName, message));
				end
				case 'INFO'
					echoInfo(Str.format('[%1] %2',.fLoggerName, message));
				end
			end
		end
		String fileName = Str.Format("%1_%2%3", Date.DateToString( Date.Now(), "%Y-%m-%d" ), .fLoggerName, ".log")
		message = Str.Format( "%1 %2" + Str.TAB + "%3", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ), level, message )
		String  logFileName = $KERNEL.SystemPreferences.GetPath( "General", "LogPath" ) + fileName
		File    logFile = File.Open( logFileName, File.AppendMode )
		
		if IsNotError( logFile )
			File.Write( logFile, message )
			File.Close( logFile )
		end
	end

	private function logToDB(string level, string message, dynamic args = undefined)
		object connection = $sscommon.Utils.getDBConnection()
		if isUndefined(connection)
			echoError("[SSCOMMON::Logger::LoggerObject] Failed to get db connection")
			return void
		end

		string query
		dynamic res
		if isDefined(args)

			list keysList
			list paramsList = {':loggerName', ':mdate', ':loglevel', ':message', ':serverName'} // not working(
			//list paramsList = {':A1', ':A2', ':A3', ':A4', ':A5'}
			list valueList = {.fLoggerName, Date.Now(), level, message, $sscommon.Utils.getServerName()}, assocKeys = Assoc.Keys(args)
			integer paramsLength = Length(paramsList)
			string arg
			for arg in assocKeys
				arg = Str.Lower(arg)
				continueif !(arg in .fValidArgs)
				paramsList = {@paramsList, Str.format(':A%1', paramsLength += 1)}
				valueList = {@valueList, args.(arg)}
				keysList = {@keysList, arg}
			end
			if length(keysList) > 0
				query = Str.Format("insert into kpo_logtable(logger, mdate, log_level, message, server_name, %1) values (%2)", Str.join( keysList, ', ' ), Str.join(paramsList, ', '))
			else
				query = Str.Format("insert into kpo_logtable(logger, mdate, log_level, message, server_name) values (%1)", Str.join(paramsList, ', '))
			end
			res = connection.Exec(query, valueList)
		else
			query = "insert into kpo_logtable(logger, mdate, log_level, message, server_name) values (:A1, :A2, :A3, :A4, :A5)"
			res = connection.Exec(query, {.fLoggerName, Date.Now(), level, message, $sscommon.Utils.getServerName()})
		end

		if isError(res)
			echoError(Str.format('LOGGER FAILED TO WRITE SQL LOG TO DB. Error: <%1>. Query: <%2>. Error message: %3', Str.string(res), query, message))
		end
	end

	private function string createMessage(dynamic value, dynamic args = undefined)
		string message = Str.String(value)
		if $sscommon.Utils.isNotEmpty(args)
			if $sscommon.Utils.isAssoc(args)
				list values = {}
				string arg
				for arg in Assoc.Keys(args)
					values = List.setAdd(values, {arg, Str.String(args.(arg))})
				end

				message = Str.Substitute( message, values )
			else
				message = Type(args) == ListType ? Str.formatList(message, args) : Str.format(message, Str.string(args))
			end
		end
		return message
	end
	
	private function void checkConfig()
		if .fConfigUpdated < Date.Now() - 60
			$sscommon.LoggerSubsystem.updateLogSettingsFromIni({this}, false)
		end
	end
end
