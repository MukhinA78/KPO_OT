package KPOINTEGRATIONS

public object KPOINTEGRATIONSGlobals inherits KERNEL::Globals
	public 		object  Logger
	public		Object	AddDocumentPre = KPOINTEGRATIONS::RestAPIs2::DocProvider::SubSystem::Pre::AddDocumentPre
	public		Object	AddDocumentPost = KPOINTEGRATIONS::RestAPIs2::DocProvider::SubSystem::Post::AddDocumentPost
	public		Object	SignUtils = KPOINTEGRATIONS::Utils::SignUtils
	public		Object	EmocUtils = KPOINTEGRATIONS::Utils::EmocUtils
	public		Object	ReportUtils = KPOINTEGRATIONS::Utils::ReportUtils
	public		Object AnaplanUtils = KPOINTEGRATIONS::Utils::AnaplanUtils
	public		Object RegulatorySafetyUtils = KPOINTEGRATIONS::Utils::RegulatorySafetyUtils
	public		Object	Utils = KPOINTEGRATIONS::Utils::Utils
	public		Object	UpgradeUtils = KPOINTEGRATIONS::Utils::UpgradeUtils
	public		Object RiskPoyntUtils = KPOINTEGRATIONS::Utils::RiskPoyntUtils
	public		Object PsrUtils = KPOINTEGRATIONS::Utils::PsrUtils
	public		Object Unilink = KPOINTEGRATIONS::Utils::UnilinkUtils
	public		Object ActAndNotifUtils = KPOINTEGRATIONS::Utils::ActAndNotifUtils
	public		Object ICUtils = KPOINTEGRATIONS::Utils::ICUtils
	public		Object WebUtils = KPOINTEGRATIONS::Utils::WebUtils
	public		Object HarvesterUtils = KPOINTEGRATIONS::Utils::HarvesterUtils
	
	public		Object  ICWarehouseErrorsNotification = KPOINTEGRATIONS::Agents::IC::ICWarehouseErrorsNotification
	public 		Object 	ExternalApprovalStepDispositionProcessor = KPOINTEGRATIONS::MessageProcessor::ExternalArrovalStepDispositionProcessor
	
	public		Object	PermissionsByerAgent = KPOINTEGRATIONS::Agents::PSR::PermissionsByerAgent
	
	public		boolean	fLoging = true
	public		string	fLogFileName = "kpo_integration_module.log"
	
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
