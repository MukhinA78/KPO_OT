package CATEGORYEDITOR

public Object CATEGORYEDITORGlobals inherits KERNEL::Globals
	
	public		boolean	fLoging = true
	public		string	fLogFileName = "kpo_category_editor.log"
	public		Object	Utils = CATEGORYEDITOR::Utils::Utils
	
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
