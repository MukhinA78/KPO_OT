package CATEGORYEDITOR

/**
 * 
 *  This is a good place to put documentation about your OSpace.
 */
public Object CATEGORYEDITORRoot

	public		Object	Globals = CATEGORYEDITOR::CATEGORYEDITORGlobals



	/**
	 *  Content Server Startup Code
	 */
	public function Void Startup()

		//
		// Initialize globals object
		//

		Object	globals = $CATEGORYEDITOR = .Globals.Initialize()

		//
		// Initialize objects with __Init methods
		//

		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )

	end
	
	function assoc ok( dynamic data = undefined )
		
		return $CATEGORYEDITOR.ok( data )
	end
	
	function Assoc err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		return $CATEGORYEDITOR.err( errMsg, args )
	end
	
	function void log( Dynamic errMsg, string fileName = $DIGITALCATALOG.fLogFileName )
		
		$CATEGORYEDITOR.log( errMsg, fileName )
	end

end
