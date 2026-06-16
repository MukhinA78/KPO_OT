package KPOHR

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public object KpohrRoot

	public		Object	Globals = KPOHR::KpohrGlobals
	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()
		
		//
		// Initialize globals object
		//
		
		Object	globals = $Kpohr = .Globals.Initialize()
		$KPOHR.Logger = $sscommon.LoggerSubsystem.getLogger('kpohr')
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'KPOHR', 'KPO Human Resource', 'Mikhail Voropaev', 'Terralink', '2018/07/12' ) )
	end
	
	function void errLog( Dynamic errMsg, string fileName = $KPOHR.fLogFileName )
		
		$KPOHR.errLog( errMsg, fileName )
	end
	
	function void warnLog( Dynamic errMsg, string fileName = $KPOHR.fLogFileName )
		
		$KPOHR.warnLog( errMsg, fileName )
	end
	
	function void infoLog( Dynamic errMsg, string fileName = $KPOHR.fLogFileName )
		
		$KPOHR.infoLog( errMsg, fileName )
	end
end
