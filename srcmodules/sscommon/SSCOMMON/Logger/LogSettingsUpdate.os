package SSCOMMON::Logger

public Object LogSettingsUpdate inherits SSCOMMON::SSCommonAdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		//Object		prgCtx	=	.PrgSession()
		List loggers = $sscommon.LoggerSubsystem.GetItems()
		
		Object logger
		String name, key
		for logger in loggers
			
			name = logger.fLoggerName
			key = name + "_file"
			if $sscommon.Utils.isNotEmpty(request, key) 
				//logger.fWriteFile = true
				$Kernel.SystemPreferences.AddPref('kpologger', key, 'true')
			else
				//logger.fWriteFile = false
				$Kernel.SystemPreferences.AddPref('kpologger', key, 'false')
			end
			
			key = name + "_file_level"
			if $sscommon.Utils.isNotEmpty(request, key) 
				//logger.fFileLogLevel = Str.StringToInteger(request.(key))
				$Kernel.SystemPreferences.AddPref('kpologger', key, request.(key))
			end
			
			key = name + "_db"
			if $sscommon.Utils.isNotEmpty(request, key) 
				//logger.fWriteDB = true
				$Kernel.SystemPreferences.AddPref('kpologger', key, 'true')
			else
				//logger.fWriteDB = false
				$Kernel.SystemPreferences.AddPref('kpologger', key, 'false')
			end
			
			key = name + "_db_level"
			if $sscommon.Utils.isNotEmpty(request, key) 
				//logger.fDBLogLevel = Str.StringToInteger(request.(key))
				$Kernel.SystemPreferences.AddPref('kpologger', key, request.(key))
			end
		end
		
		
		//.fError = "settungs not updated"
		
		.fLocation = request.nextURL
		
		return undefined
	end
end
