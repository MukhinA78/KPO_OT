package KPOBRAVAEXTENSION

public Object KPOBRAVAEXTENSIONRoot
	
	public		Object	Globals = KPOBRAVAEXTENSION::KPOBRAVAEXTENSIONGlobals
	
	public function Void Startup()
		
		Object	globals = $KPOBRAVAEXTENSION = .Globals.Initialize()
		//$KPOBRAVAEXTENSION.Logger = $sscommon.LoggerSubsystem.getLogger('kpobravaextension')
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
	end
	
	function assoc ok( dynamic data = undefined )
		
		return $DIGITALCATALOG.ok( data )
	end
	
	function Assoc err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		return $DIGITALCATALOG.err( errMsg, args )
	end
	
	function void log( Dynamic errMsg, string fileName = $DIGITALCATALOG.fLogFileName )
		
		$DIGITALCATALOG.log( errMsg, fileName )
	end
end
