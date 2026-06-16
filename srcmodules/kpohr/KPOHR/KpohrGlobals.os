package KPOHR

public object KpohrGlobals inherits KERNEL::Globals
	public 		object  Logger
	public		object	Utils = KPOHR::Utils::Utils
	public		object	SettingsUtils = KPOHR::Utils::SettingsUtils
	public		object	XMLUtils = KPOHR::Utils::XMLUtils
	public		object	FileUtils = KPOHR::Utils::FileUtils
	public		object	MigrateUtils = KPOHR::Utils::MigrateUtils
	public		object  CreatePositionFoldersAgent = KPOHR::Agent::CreatePositionFolders
	public		object	TRUtils = KPOHR::Utils::TRUtils
	
	public		boolean	fLoging = true
	public		string	fLogFileName = "kpo_hr_module.log"
	
	function void errLog(Dynamic errMsg, string fileName = .fLogFileName)
		
		String message = Str.String(errMsg)
		
		message = Str.Format("ERROR: %1: %2", Date.DateToString(Date.Now(), "%Y-%m-%d %H:%M:%S"), message)
		
		.toLog(message, fileName)
	end
	
	function void warnLog(Dynamic errMsg, string fileName = .fLogFileName)
		
		String message = Str.String(errMsg)
		
		message = Str.Format("WARNING: %1: %2", Date.DateToString(Date.Now(), "%Y-%m-%d %H:%M:%S"), message)
		
		.toLog(message, fileName)
	end
	function void infoLog(Dynamic errMsg, string fileName = .fLogFileName)
		
		String message = Str.String(errMsg)
		
		message = Str.Format("INFO: %1: %2", Date.DateToString(Date.Now(), "%Y-%m-%d %H:%M:%S"), message)
		
		.toLog(message, fileName)
	end
	
	private function void toLog(String message, string fileName = .fLogFileName)
		
		string filePrefix = Date.DateToString(Date.Now(), "%Y-%m-%d")
		String logFileName = $KERNEL.SystemPreferences.GetPath("General", "LogPath") + filePrefix + "_" + fileName
		File logFile = File.Open(logFileName, File.AppendMode)
		
		if IsNotError(logFile)
			
			File.Write(logFile, message)
			File.Close(logFile)
		end
	end
end
