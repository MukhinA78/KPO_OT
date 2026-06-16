package KPOJOC

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object KpojocRoot

	public		Object	Globals = KPOJOC::KpojocGlobals



	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
	
		//
		// Initialize globals object
		//
	
		Object	globals = $Kpojoc = .Globals.Initialize()
		//$KPOJOC.Logger = $sscommon.LoggerSubsystem.getLogger('kpojoc')
	
		KPOJOC::OverrideObjects::Email.New() 
		
		//
		// Initialize objects with __Init methods
		//
	
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'KPOJOC', 'KPO JOC Secretariat', 'Mikhail Voropaev', 'Terralink', '2020/03/20' ) )
	
	end
	
end
