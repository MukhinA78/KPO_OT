package KPOPOSTPREAWARD

public Object KPOPostPreAwardRoot

	public		Object	Globals = KPOPOSTPREAWARD::KPOPostPreAwardGlobals
	
	public function Void Startup()
		//
		// Initialize globals object
		//
		$TypePostAwardFeedBack = 800100
		Object	globals = $KPOPostPreAward = .Globals.Initialize()
		//$KPOPOSTPREAWARD.Logger = $sscommon.LoggerSubsystem.getLogger('kpopostpreaward')
		$WFInitiateFromItem.Utils.AddItemType( $TypePostAwardFeedBack )
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	end
	
	function assoc ok( dynamic data = undefined )
		
		return $KPOPOSTPREAWARD.ok( data )
	end
	
	function Assoc err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		return $KPOPOSTPREAWARD.err( errMsg, args )
	end
	
	function void log( Dynamic errMsg, string fileName = $KPOPOSTPREAWARD.fLogFileName )
		
		$KPOPOSTPREAWARD.log( errMsg, fileName )
	end
end
