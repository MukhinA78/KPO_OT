package KPOBRAVAEXTENSION

public Object KPOBRAVAEXTENSIONGlobals inherits KERNEL::Globals
	public 		object  Logger
	public		boolean	fLoging = true
	public		string	fLogFileName = "kpo_brava_extension.log"
	public		Object	Utils = KPOBRAVAEXTENSION::Utils::Utils
	
	function assoc ok( dynamic data = undefined )
		
		return assoc{ "ok" : true, "data" : data, "errMsg" : "" }
	end
	
	function Assoc err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		String message = Str.String( errMsg )
		
		if ( IsDefined( args ) && Length( args ) > 0 )
			message = Type(	args ) == ListType ? Str.FormatList( message, args ) : Str.Format( message, Str.String( args ) )
		end
		if( .fLoging )
			.log( message )
		end
		return Assoc{ 'ok': false, "data" : undefined, 'errMsg': message }
	end
	
	function void log( Dynamic errMsg, string fileName = .fLogFileName )
		
		String message = Str.String( errMsg )
		
		message = Str.Format( "%1: %2", Date.DateToString( Date.Now(), "%Y-%m-%d %H:%M:%S" ), message )
		
		string filePrefix = Date.DateToString( Date.Now(), "%Y-%m-%d" )
		String logFileName = $KERNEL.SystemPreferences.GetPath( "General", "LogPath" ) + filePrefix + "_" + fileName
		File logFile = File.Open( logFileName, File.AppendMode )
		
		if IsNotError( logFile )
			
			File.Write( logFile, message )
			File.Close( logFile )
		end
	end
end
