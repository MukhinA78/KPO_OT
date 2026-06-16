package SAPDMUTILS

public object #'SAPDMUtils WebModule'# inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'sapdmutils'
	override	String	fName = 'SAPDM Basic Utils'
	override	List	fOSpaces = { 'sapdmutils' }
	override	String	fSetUpQueryString = 'func=sapdmutils.configure&module=sapdmutils&nextURL=%1'
	override	List	fVersion = { '21', '4', 'd', '0' }


	//	Initializes and registers the Module with the ModuleSubsystem
	//	($Kernel.ModuleSubsystem) if the Module is enabled (.fEnabled ==
	//	TRUE).
	
	override function void __Init()
		
		//	Is this Module enabled?
		if ( .fEnabled )
			
			//	Register an instance.
			$Kernel.ModuleSubsystem.RegisterItem( OS.NewTemp( this ), \
												  .fModuleName )
			
			//SAPDM Begin :: Reset settings
			$SAPDMUTILS.ParamUtils.fSettingsObj = undefined
			$SAPDMUTILS.DocUtils.fDocObjTypes = undefined
			$SAPDMUTILS.DocUtils.fCardTypeObj = undefined
			//SAPDM End
		end
	end

end
