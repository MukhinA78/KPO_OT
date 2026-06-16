package REPORTS

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object ReportsRoot
	
	public		Object	Globals = REPORTS::ReportsGlobals
	
	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
	
		//
		// Initialize globals object
		//
	
		Object	globals = $Reports = .Globals.Initialize()
		//$REPORTS.Logger = $sscommon.LoggerSubsystem.getLogger('reports')
		//
		// Initialize objects with __Init methods
		//
	
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	
	end

end