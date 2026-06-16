package KPOTRANSMITTALEXTENSION

public object KPOTransmittalExtensionRoot

	public		Object	Globals = KPOTRANSMITTALEXTENSION::KPOTransmittalExtensionGlobals



	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
	
		//
		// Initialize globals object
		//
	
		Object	globals = $KPOTransmittalExtension = .Globals.Initialize()
		//$KPOTRANSMITTALEXTENSION.Logger = $sscommon.LoggerSubsystem.getLogger('kpotransmittalextension')
		//
		// Initialize objects with __Init methods
		//
	
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	
	end

end
