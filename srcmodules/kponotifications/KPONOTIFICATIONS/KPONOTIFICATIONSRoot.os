package KPONOTIFICATIONS

public object KPONOTIFICATIONSRoot
	
	public		Object	Globals = KPONOTIFICATIONS::KPONOTIFICATIONSGlobals
	
	public function Void Startup()
	
		//
		// Initialize globals object
		//
		
		Object	globals = $KPONOTIFICATIONS = .Globals.Initialize()
		//$KPONOTIFICATIONS.Logger = $sscommon.LoggerSubsystem.getLogger('kponotifications')
		//
		// Initialize objects with __Init methods
		//
		$KPONOTIFICATIONS.ServiceSubsystem = $KPONOTIFICATIONS.ServiceSubsystem.New()
		$KPONOTIFICATIONS.ActionSubsystem = $KPONOTIFICATIONS.ActionSubsystem.New()
		$KPONOTIFICATIONS.AliacesSubsystem = $KPONOTIFICATIONS.AliacesSubsystem.New()
		$KPONOTIFICATIONS.loging = $Kernel.SystemPreferences.GetPrefBoolean( 'kponotifications', 'loging', undefined )
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'KPONOTIFICATIONS', 'KPO notifications', 'Aleksander Mukhin', 'Terralink', '2019/05/20' ) )
	end
	
	function Void LOG( Dynamic errMsg, string fileName = "kpo_kponotifications.log" )
		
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
