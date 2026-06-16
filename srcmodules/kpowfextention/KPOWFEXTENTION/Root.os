package KPOWFEXTENTION

/**
 * This is a good place to put documentation about your OSpace.
 *  
 */
public object Root

	public		Object	Globals = KPOWFEXTENTION::Globals
 
	public function Void Startup()
	
		//
		// Initialize globals object
		//
		
		Object	globals = $kpowfextention = .Globals.Initialize()
		//$KPOWFEXTENTION.Logger = $sscommon.LoggerSubsystem.getLogger('kpowfextention')
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		$KPOWFExtension_SelectFWStep_Attr = 750
		
		$KPOWFEXTENTION.ElinkMessagesSubsystem = $KPOWFEXTENTION.ElinkMessagesSubsystem.New()
		KPOWFEXTENTION::OverrideObjects::WFPkg.New()
		
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 2, { $KPOWFExtension_SelectFWStep_Attr } )
		
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'WFExtention', 'KPO WF Extention', 'm.naumenko', '', '2014/11/18' ) )
		
	end
	
end
