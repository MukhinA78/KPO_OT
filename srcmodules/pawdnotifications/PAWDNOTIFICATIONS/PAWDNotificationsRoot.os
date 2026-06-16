package PAWDNOTIFICATIONS

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object PAWDNotificationsRoot

	public		Object	Globals = PAWDNOTIFICATIONS::PAWDNotificationsGlobals
	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
		
		//
		// Initialize globals object
		//
		
		Object	globals = $PAWDNotifications = .Globals.Initialize()
		//$PAWDNOTIFICATIONS.Logger = $sscommon.LoggerSubsystem.getLogger('pawdnotifications')
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	end
end
