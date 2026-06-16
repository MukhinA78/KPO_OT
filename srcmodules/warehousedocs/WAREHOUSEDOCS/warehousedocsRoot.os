package WAREHOUSEDOCS

/**
 * This is a good place to put documentation about your OSpace.
 *  
 */
public object warehousedocsRoot

	public		Object	Globals = WAREHOUSEDOCS::warehousedocsGlobals



	script Startup
	
			
				//
				// ============ Livelink V8.0 Startup Code is below =========
				//
				
				//
				// Initialize globals object
				//
				
				Object	globals = $Warehousedocs = .Globals.Initialize()
				//$WAREHOUSEDOCS.Logger = $sscommon.LoggerSubsystem.getLogger('warehousedocs')
				//
				// Initialize objects with __Init methods
				//
				
				$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
				
				
				echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'warehousedocs', 'Warehouse Docs', 'Kirill', 'Terralink', '2016/02/03' ) )
			
		
	
	endscript

end
