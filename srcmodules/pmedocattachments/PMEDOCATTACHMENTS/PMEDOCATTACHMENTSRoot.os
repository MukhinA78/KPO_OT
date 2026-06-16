package PMEDOCATTACHMENTS

public object PmedocattachmentsRoot

	public		Object	Globals = PMEDOCATTACHMENTS::PmedocattachmentsGlobals
	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
		
		//
		// Initialize globals object
		//
		
		Object	globals = $Pmedocattachments = .Globals.Initialize()
		//$PMEDOCATTACHMENTS.Logger = $sscommon.LoggerSubsystem.getLogger('pmedocattachments')
		
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	end
end