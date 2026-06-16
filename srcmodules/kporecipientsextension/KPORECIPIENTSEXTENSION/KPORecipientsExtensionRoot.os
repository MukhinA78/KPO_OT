package KPORECIPIENTSEXTENSION

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object KPORecipientsExtensionRoot

	public		Object	Globals = KPORECIPIENTSEXTENSION::KPORecipientsExtensionGlobals



	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
	
		//
		// Initialize globals object
		//
	
		Object	globals = $KPORecipientsExtension = .Globals.Initialize()
		//$KPORECIPIENTSEXTENSION.Logger = $sscommon.LoggerSubsystem.getLogger('kporecipientsextension')
		//
		// Initialize objects with __Init methods
		//
	
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	
	end

end
