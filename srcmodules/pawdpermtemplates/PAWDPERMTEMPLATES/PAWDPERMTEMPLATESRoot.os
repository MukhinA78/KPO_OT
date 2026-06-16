package PAWDPERMTEMPLATES

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object PAWDPERMTEMPLATESRoot

	public		Object	Globals = PAWDPERMTEMPLATES::PAWDPERMTEMPLATESGlobals


	public function Void Startup()
		
		//
		// Initialize globals object
		//
		
		Object	globals = $PAWDPERMTEMPLATES = .Globals.Initialize()
		//$PAWDPERMTEMPLATES.Logger = $sscommon.LoggerSubsystem.getLogger('pawdpermtemplates')
		
		PAWDPERMTEMPLATES::OverrideObjects::FEditGroup.New() 
		
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	
	end
	
	function assoc ok( dynamic data = undefined )
		
		return $PAWDPERMTEMPLATES.ok( data )
	end
	
	function Assoc err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		return $PAWDPERMTEMPLATES.err( errMsg, args )
	end
	
	function void log( Dynamic errMsg, string fileName = $KPOPOSTPREAWARD.fLogFileName )
		
		$PAWDPERMTEMPLATES.log( errMsg, fileName )
	end
end
