package KPOMARKETING

public Object Logger inherits KPOMARKETING::KPOMarketingRoot
	
	Integer _LogLevel
	String _Prefix
	
	function New(Integer logLevel, String prefix)
		Object obj = OS.NewTemp( this )
		obj._LogLevel = logLevel
		obj._Prefix = prefix
		return obj
	end
	
	function SetLevel(Integer logLevel)
		._LogLevel = logLevel
	end
	
	function void DebugLog( Dynamic message )
		
		if(._LogLevel <= Logging.LEVEL_DEBUG)
			._WriteLog(message)
		end
		
	end
	
	function void ErrorLog( Dynamic message )
		if(._LogLevel <= Logging.LEVEL_ERROR)
			._WriteLog(message)
		end
	end
	
	function Void _WriteLog( Dynamic logMessage )
		
		String fileName = ._Prefix + ".log"
		String  message = Str.String( logMessage )
		message = Str.Format( "%1: %2", Date.DateToString( Date.Now(), "%d-%m-%Y %H:%M:%S" ), message )
		String  logFileName = $KERNEL.SystemPreferences.GetPath( "General", "LogPath" ) + fileName
		File    logFile = File.Open( logFileName, File.AppendMode )
		
		if IsNotError( logFile )
			File.Write( logFile, message )
			File.Close( logFile )
		end
	end
end
