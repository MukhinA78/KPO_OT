package SSEMAILSUPPORT

public object SSEMailSupportRoot
	
	public		Object	Globals = SSEMAILSUPPORT::SSEMailSupportGlobals
	
	script Startup
		
		Object	globals = $Ssemailsupport = .Globals.Initialize()
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'EMailSupport', 'EMailSupport', 'AMS', 'SS', '2013/11/14' ) )
	endscript
end
