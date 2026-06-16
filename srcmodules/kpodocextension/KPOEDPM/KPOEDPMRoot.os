package KPOEDPM

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public Object KPOEDPMRoot

	public		Object	Globals = KPOEDPM::KPOEDPMGlobals



	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()

		//
		// Initialize globals object
		//

		Object	globals = $KPOEDPM = .Globals.Initialize()
		//$KPOEDPM.Logger = $sscommon.LoggerSubsystem.getLogger('kpoedpm')
		//
		// Initialize objects with __Init methods
		//

		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )

	end
	
	function void LOG( Dynamic errMsg, string fileName = "edpm.log" )
		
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
