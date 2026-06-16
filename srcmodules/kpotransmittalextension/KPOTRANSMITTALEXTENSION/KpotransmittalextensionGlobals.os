package KPOTRANSMITTALEXTENSION

public object KPOTransmittalExtensionGlobals inherits KERNEL::Globals
	public object  Logger
	public object Transmittal = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'TransmittalWebNode-Transmittal'#
	public object Utils = KPOTRANSMITTALEXTENSION::Utils::Utils
	public object AuditUtils = KPOTRANSMITTALEXTENSION::Utils::AuditUtils
	public object AttrData = KPOTRANSMITTALEXTENSION::AttrData
	public object TransUpdateUtils = KPOTRANSMITTALEXTENSION::Utils::TransUpdateUtils 
	
	public string fLogFileName = 'kpotransmittalextension.log'
	
	function void Log( Dynamic errMsg, string fileName = .fLogFileName )
		
		String message = Str.String( errMsg )
		
		message = Str.Format( "%1: %2", Date.DateToString( Date.Now(), "%d-%m-%Y %H:%M:%S" ), message )
		
		String logFileName = $KERNEL.SystemPreferences.GetPath( "General", "LogPath" ) + fileName
		File logFile = File.Open( logFileName, File.AppendMode )
		
		if IsNotError( logFile )
			
			File.Write( logFile, message )
			File.Close( logFile )
		end
		
	end
end
