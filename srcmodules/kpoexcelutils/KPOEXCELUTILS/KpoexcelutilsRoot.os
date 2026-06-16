package KPOEXCELUTILS

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object KpoexcelutilsRoot

	public		Object	Globals = KPOEXCELUTILS::KpoexcelutilsGlobals



	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
	
		//
		// Initialize globals object
		//
	
		Object	globals = $Kpoexcelutils = .Globals.Initialize()
		//$KPOEXCELUTILS.Logger = $sscommon.LoggerSubsystem.getLogger('kpoexcelutils')
		//
		// Initialize objects with __Init methods
		//
	
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	
	end

end
