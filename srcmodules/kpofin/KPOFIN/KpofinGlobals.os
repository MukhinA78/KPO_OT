package KPOFIN

public object KpofinGlobals inherits KERNEL::Globals
	public		object	Logger
	public		Object	Utils = KPOFIN::Utils::Utils
	public		Object	CallBackUtils = KPOFIN::Utils::CallBackUtils
	public		Object	XMLUtils = KPOFIN::Utils::XMLUtils
	public		Object	AuditUtils = KPOFIN::Utils::AuditUtils
	public		Object	TRUtils = KPOFIN::Utils::TRUtils
	public		Object	ArchiveAgent = KPOFIN::Agents::ArchiveAgent
	public		Object	WFUtils = KPOFIN::Utils::WFUtils
	public		Object	TrackerUtils = KPOFIN::Utils::TrackerUtils
	public		Object	FinStructureUtils = KPOFIN::Utils::FinStructureUtils
	public		Object	PDFUtils = KPOFIN::Utils::PDFUtils
	
	public		boolean	fLoging = true
	public		string	fLogFileName = "kpo_finance_module.log"
	
	function assoc ok( dynamic data = assoc{} )
		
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
		return Assoc{ 'ok': false, "data" : assoc{}, 'errMsg': message }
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
