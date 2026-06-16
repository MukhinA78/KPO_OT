package SAPDMCFMANAGER

/**
 * This is a good place to put documentation about your OSpace.
 *  
 */
public object SAPDMcfmanagerRoot

	public		Object	Globals = SAPDMCFMANAGER::SAPDMcfmanagerGlobals



	script Startup
	
			
				//
				// ============ Livelink V8.0 Startup Code is below =========
				//
				
				//
				// Initialize globals object
				//
				
				Object	globals = $Sapdmcfmanager = .Globals.Initialize()
				
				//
				// Initialize objects with __Init methods
				//
				
				$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
				
				
				echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'cfmanager', 'SAPDM Classification Manager', 'KAA', 'TerraLink', '2014/12/10' ) )
			
		
	
	endscript

end
