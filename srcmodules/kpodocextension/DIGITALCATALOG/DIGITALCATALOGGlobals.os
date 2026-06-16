package DIGITALCATALOG

public Object DIGITALCATALOGGlobals inherits KERNEL::Globals
	public 		object  Logger
	public		Object	NotificationUtils = DIGITALCATALOG::Utils::NotificationUtils
	public		Object	CompletionUtils = DIGITALCATALOG::Utils::CompletionUtils
	public		Object	DCUtils = DIGITALCATALOG::Utils::DCUtils
	public		Object	ZIPUtils = DIGITALCATALOG::Utils::ZIPUtils
	public		Object	ExtUtils = DIGITALCATALOG::Utils::ExtUtils
	public		Object	DepUtils = DIGITALCATALOG::Utils::DepUtils
	public		Object	WFUtils = DIGITALCATALOG::Utils::WFUtils
	public		Object	Utils = DIGITALCATALOG::Utils::Utils
	public		Object	XLSXUtils = DIGITALCATALOG::Utils::XLSXUtils
	public		Object	HarvesterUtils = DIGITALCATALOG::Utils::HarvesterUtils
	public		Object	DDMUtils = DIGITALCATALOG::Utils::DDMUtils
	public		Object	DDMWFUtils = DIGITALCATALOG::Utils::DDMWFUtils
	
	public		boolean	fLoging = true
	public		string	fLogFileName = "kpo_digital_catalog.log"
	
	public		Object XLSXUploaderSubsystem = DIGITALCATALOG::XLSXUploaderSubsystem::XLSXUploaderSubsystem
	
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
