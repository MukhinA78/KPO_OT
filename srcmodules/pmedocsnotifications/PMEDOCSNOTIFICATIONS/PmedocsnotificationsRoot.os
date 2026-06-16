package PMEDOCSNOTIFICATIONS

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 *  
 */
public object PmedocsnotificationsRoot

	public		Object	Globals = PMEDOCSNOTIFICATIONS::PmedocsnotificationsGlobals



	/**
		 *  Content Server Startup Code
		 */
	public function Void Startup()
		
			//
			// Initialize globals object
			//
		
			Object	globals = $Pmedocsnotifications = .Globals.Initialize()
			//$PMEDOCSNOTIFICATIONS.Logger = $sscommon.LoggerSubsystem.getLogger('pmedocsnotifications')
			//
			// Initialize objects with __Init methods
			//
		
			$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		end

end
