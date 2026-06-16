package KPODICTIONARIES

public object Root
	
	public	Object	Globals = KPODICTIONARIES::Globals
	script Startup
		
		Object	globals = $KPODICTIONARIES = .Globals.Initialize()
		//
		// Initialize objects with __Init methods
		//
		$KPODICTIONARIES.RecordsSubSystem = $KPODICTIONARIES.RecordsSubSystem.New()
		//$KPODICTIONARIES.Logger = $sscommon.LoggerSubsystem.getLogger('kpodictionaries')
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		echo( Str.Format( 'Module: %2 (%3)%1Author: %4%1Company: %5%1Creation Date: %6%1', Str.EOL(), 'KPODICTIONARIES', 'KPODICTIONARIES', 'MAV', '', '2014/10/29' ) )
		
		$PME_DocsDictionaryAttr = 600
		// simply attribute
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 0, {600} )
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 2, {600} )
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 3, {600} )
		$PME_DocsCascadeDictionaryAttr = 601
		// cascade attribute
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 0, {601} )
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 2, {601} )
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 3, {601} )
		$PME_DocsDictionaryMAttr = 620
		// multiple attribute 
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 0, {620} )
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 2, {620} )
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 3, {620} )
		$PME_DocsDictionaryMCascadeAttr = 621
		// multiple attribute 
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 0, {621} )
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 2, {621} )
		$LLIApi.LLAttributeSubsystem.AssociateTypesByCustomID( 3, {621} )
		//
	endscript
	
	function assoc ok( dynamic data = undefined )
		return assoc{ "ok" : true, "data" : data, "errMsg" : "" }
	end
	
	function assoc err( string message )
		return assoc{ "ok" : false, "data" : undefined, "errMsg" : message }
	end
end
