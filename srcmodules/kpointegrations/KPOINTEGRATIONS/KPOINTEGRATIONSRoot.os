package KPOINTEGRATIONS

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object KPOINTEGRATIONSRoot

	public		Object	Globals = KPOINTEGRATIONS::KPOINTEGRATIONSGlobals
	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
		
		//
		// Initialize globals object
		//
		
		Object	globals = $KPOINTEGRATIONS = .Globals.Initialize()
		$KPOINTEGRATIONS.Logger = $sscommon.LoggerSubsystem.getLogger('kpointegrations')
		//
		// Initialize objects with __Init methods
		//
		$KPOINTEGRATIONS.AddDocumentPost = $KPOINTEGRATIONS.AddDocumentPost.New()
		$KPOINTEGRATIONS.AddDocumentPre = $KPOINTEGRATIONS.AddDocumentPre.New()
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		$eLink.ieLinkMessageProcessorRegistrar.iRegistry.Instance().Add(globals.ExternalApprovalStepDispositionProcessor.fKeys[1], globals.ExternalApprovalStepDispositionProcessor)
		
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'KPOINTEGRATIONS', 'KPO Integrations', 'MAV', 'Terralink', '2018/10/07' ) )
	end
	
	function assoc ok( dynamic data = undefined )
		
		return $KPOINTEGRATIONS.ok( data )
	end
	
	function Assoc err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		return $KPOINTEGRATIONS.err( errMsg, args )
	end
	
	function void log( Dynamic errMsg, string fileName = $SSCommon.fLogFileName )
		
		$KPOINTEGRATIONS.log( errMsg, fileName )
	end
end
