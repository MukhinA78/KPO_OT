package KPODOCEXTENSION

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object KpodocextensionRoot

	public		Object	Globals = KPODOCEXTENSION::KpodocextensionGlobals

	

	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
	
		//
		// Initialize globals object
		//
	
		Object	globals = $Kpodocextension = .Globals.Initialize()
		//$KPODOCEXTENSION.Logger = $sscommon.LoggerSubsystem.getLogger('kpodocextension')
		//
		// Initialize objects with __Init methods
		//
	
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	
	end

end
