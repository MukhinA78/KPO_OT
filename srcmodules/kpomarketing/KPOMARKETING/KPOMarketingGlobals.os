package KPOMARKETING

public Object KPOMarketingGlobals inherits KERNEL::Globals

	Object WorkUtils = KPOMARKETING::Functions::WorkUtils
	Object WfAttrUtils = KPOMARKETING::Functions::WfAttrUtils
	Object NotificationUtils = KPOMARKETING::Functions::NotificationUtils
	Object FileUtils = KPOMARKETING::Functions::FileUtils
	Object NodeUtils = KPOMARKETING::Functions::NodeUtils	
	Object NodeAttrUtils = KPOMARKETING::Functions::NodeAttrUtils
	Object CdtsLoader = KPOMARKETING::Functions::CdtsLoader
	Object CdtsProcessor = KPOMARKETING::Functions::CdtsProcessor
	Object MemoToFinUtils = KPOMARKETING::Functions::MemoToFinUtils
	Object CdtsApiUtils = KPOMARKETING::Functions::CdtsApiUtils	
	Object Logger = KPOMARKETING::Logger
	Object WorkspaceSubsystem = KPOMARKETING::WorkspaceSubsystem::KPOMarketingWorkspaceSubsystem
	Object AttrUtils = KPOMARKETING::Functions::AttrUtils
	
	//Cdts_Constants
	String CdtsIntegrationDate_AttrName = 'CDTSIntegrationDate'
	String CdtsLastIdSuccessfullIntegration_AttrName = 'CDTSIntegrationLastId'
	String CdtsSettings_AttrName = "CdtsSettings"
	//end Cdts_Constants
	
	//Memo fin constants
	String MemoFinSourceFolderName_AttrName = 'MemoFinSourceFolderName'
	String MemoFinDepartmentId_AttrName = 'MemoFinDepartmentId'
	//Memo fin constants
	
	String CacheNamespaceName = "KPOMARKETING"
	String ClassificationList_AttrName = 'WFClassificationList'
	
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