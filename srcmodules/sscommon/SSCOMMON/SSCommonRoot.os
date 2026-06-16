package SSCOMMON

public object SSCommonRoot
	public		string	fError	
	public		Object	Globals = SSCOMMON::SSCommonGlobals
	
	public function Void Startup()
	
		//
		// Initialize globals object
		//
		
		Object	globals = $SSCommon = .Globals.Initialize()
		
		$sscommon.LoggerSubsystem = $sscommon.LoggerSubsystem.New()
		$sscommon.Logger = $sscommon.LoggerSubsystem.getLogger('sscommon')
		
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	
	end
end