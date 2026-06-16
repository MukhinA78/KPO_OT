package KPOCORRESPONDENCE

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object KpocorrespondenceRoot

	public		Object	Globals = KPOCORRESPONDENCE::KpocorrespondenceGlobals



	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
	
		//
		// Initialize globals object
		//
	
		Object	globals = $Kpocorrespondence = .Globals.Initialize()
		//$Kpocorrespondence.Logger = $sscommon.LoggerSubsystem.getLogger('kpocorrespondence')
	
		//
		// Initialize objects with __Init methods
		//
	
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'KPOCORRESPONDENCE', 'KPO Correspondence', 'Mikhail Voropaev', 'Terralink', '2018/05/23' ) )
	end

end
