package KPOMARKETING

public Object KPOMarketingRoot
	
	public		Object	Globals = KPOMARKETING::KPOMarketingGlobals
	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
		
		//
		// Initialize globals object
		//
		
		Object	globals = $KPOMarketing = .Globals.Initialize()
		
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	end
	
	function Void LOG( Dynamic errMsg, string fileName = "kpomarketing.log" )
		
		String message = Str.String( errMsg )
		message = Str.Format( "%1: %2", Date.DateToString( Date.Now(), "%d-%m-%Y %H:%M:%S" ), message )
		
		String logFileName = $KERNEL.SystemPreferences.GetPath( "General", "LogPath" ) + fileName
		File logFile = File.Open( logFileName, File.AppendMode )
		
		if IsNotError( logFile )
			
			File.Write( logFile, message )
			File.Close( logFile )
		end
	end
	
	function Assoc ERR( Dynamic errMsg = 'Error', Dynamic args = UNDEFINED )
		String message = Str.String( errMsg )
		
		if ( IsDefined( args ) && Length( args ) > 0 )
			message = Type(	args ) == ListType ? Str.FormatList( message, args ) : Str.Format( message, Str.String( args ) )
		end
		
		return Assoc{ 'ok': FALSE, 'errMsg': message }
	end	
	
	function Assoc OK( Dynamic value = UNDEFINED )
		
		return Assoc{ 'ok': TRUE, 'errMsg': UNDEFINED, 'value': value }
	end
end