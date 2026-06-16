package DIGITALCATALOG

public Object DIGITALCATALOGRoot
	
	public		Object	Globals = DIGITALCATALOG::DIGITALCATALOGGlobals
	
	public	function Void Startup()
		
		Object	globals = $DIGITALCATALOG = .Globals.Initialize()
		$DIGITALCATALOG.XLSXUploaderSubsystem = $DIGITALCATALOG.XLSXUploaderSubsystem.New()
		//$DIGITALCATALOG.Logger = $sscommon.LoggerSubsystem.getLogger('digitalcatalog')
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
