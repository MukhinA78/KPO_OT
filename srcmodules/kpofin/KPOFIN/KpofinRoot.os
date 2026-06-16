package KPOFIN

public object KpofinRoot
	
	public		Object	Globals = KPOFIN::KpofinGlobals
	
	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
		
		//
		// Initialize globals object
		//
		
		Object	globals = $Kpofin = .Globals.Initialize()
		$KPOFIN.Logger = $sscommon.LoggerSubsystem.getLogger('kpofin')
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'KPOFIN', 'KPO Finance', 'Mikhail Voropaev', 'Terralink', '2021/08/09' ) )
	
	end
	
	function assoc ok( dynamic data = undefined )
		
		return $Kpofin.ok( data )
	end
	
	function Assoc err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		return $Kpofin.err( errMsg, args )
	end
	
	function void log( Dynamic errMsg, string fileName = $Kpofin.fLogFileName )
		
		$Kpofin.log( errMsg, fileName )
	end
end
