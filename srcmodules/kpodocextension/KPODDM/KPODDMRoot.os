package KPODDM

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public Object KPODDMRoot

	public		Object	Globals = KPODDM::KPODDMGlobals



	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()

		//
		// Initialize globals object
		//

		Object	globals = $KPODDM = .Globals.Initialize()
		$KPODDM.Logger = $sscommon.LoggerSubsystem.getLogger('kpoddm')
		$ReadAndAddChildren = 102535

		//
		// Initialize objects with __Init methods
		//

		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		// Other stuff
		KPODDM::OverrideObjects::WFMainWFPkg.New()
	end

end
