package SSCOMMON::Logger

public Object LoggerSubsystem inherits KERNEL::Subsystem
	override function object New(object defaultItem = .fRegistryDefaultItem)

		object subsystem = OS.NewTemp(this)
		subsystem.fRegistry = Assoc.CreateAssoc(defaultItem)

		return subsystem
	end

	public function void __Init()

		$sscommon.Logger = $sscommon.LoggerSubsystem.getLogger()

	end
	
	public function dynamic updateLogSettingsFromRef(object prgCtx, list loggers, recarray logSettings = undefined)
		if isUndefined(logSettings)
			String query = "select logger, db_log_level, file_log_level, enable_db_log, enable_file_log from kpo_log_settings "
			assoc res = $sscommon.Utils.execSQL(prgCtx, query, false)
			if !res.ok
				return assoc{'ok':false, 'errMsg':Str.Format('Failed to get log settings objects. SQL error: %1', res.errMsg)}
			end
			logSettings = res.value
		end
		record value 
		for value in logSettings
			object o = $sscommon.LoggerSubsystem.getItem(value.logger)
			continueif isUndefined(o)
			if ($sscommon.Utils.isNotEmpty(loggers))
				string logger
				for logger in loggers
					continueif (o.fLoggerName != logger) && (value != o.fLoggerName)
					o.fWriteDB = value.enable_db_log
					o.fWriteFile = value.enable_file_log
					o.fDBLogLevel = value.db_log_level
					o.fFileLogLevel = value.file_log_level
				end
			else
				o.fWriteDB = value.enable_db_log
				o.fWriteFile = value.enable_file_log
				o.fDBLogLevel = value.db_log_level
				o.fFileLogLevel = value.file_log_level
			end
		end
		return assoc{'ok':true, 'value': 'Loggers subsystem updated'}
	end
	
	public function assoc updateLogSettingsFromIni(List loggers = {}, Boolean needRefresh = true)
		Object logger
		String defaultLogLevel
		if length(loggers) == 0
			loggers = $sscommon.LoggerSubsystem.GetItems()
		end
		if needRefresh
			$Kernel.SystemPreferences.Refresh()
		end
		for logger in loggers
			defaultLogLevel = $Kernel.SystemPreferences.getPref('kpologger', logger.fLoggerName + '_level', '1')
			logger.fDBLogLevel = Str.stringToValue($Kernel.SystemPreferences.getPref('kpologger', logger.fLoggerName + '_db_level', defaultLogLevel))
			logger.fFileLogLevel = Str.stringToValue($Kernel.SystemPreferences.getPref('kpologger', logger.fLoggerName + '_file_level', defaultLogLevel))
	
			logger.fWriteFile = Str.stringToValue($Kernel.SystemPreferences.getPref('kpologger', logger.fLoggerName + '_file', 'true'))
			logger.fWriteDB = Str.stringToValue($Kernel.SystemPreferences.getPref('kpologger', logger.fLoggerName + '_db', 'true'))
			logger.fConfigUpdated = Date.Now()
		end
		return assoc{'ok':true, 'value': 'Loggers subsystem updated'}
	end

	public function ObjRef getLogger(string loggerName = 'sscommon', string logDirName = undefined)

		if $sscommon.LoggerSubsystem.isRegisteredItem(loggerName)
			return $sscommon.LoggerSubsystem.fRegistry.(loggerName)
		end

		ObjRef f = SSCOMMON::Logger::LoggerObject.New(loggerName, logDirName)
		$sscommon.LoggerSubsystem.fRegistry.(loggerName) = f
		return f
	end

end
