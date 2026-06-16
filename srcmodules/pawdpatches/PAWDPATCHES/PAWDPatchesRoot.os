package PAWDPATCHES

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object PAWDPatchesRoot
	
	public		Object	Globals = PAWDPATCHES::PAWDPatchesGlobals
	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
		
		//
		// Initialize globals object
		//
		
		Object	globals = $PAWDPatches = .Globals.Initialize()
		//$PAWDPATCHES.Logger = $sscommon.LoggerSubsystem.getLogger('pawdpatches')
		
		PAWDPATCHES::OverrideObjects::ExtractionPkg.New()
		PAWDPATCHES::OverrideObjects::ADNServiceUtils.New()
		PAWDPATCHES::OverrideObjects::SearchBroker.New()
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
	end
end
