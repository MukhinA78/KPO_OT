package KPOCUSTRT

public object #'KPOCustRT RequestHandlerGroup'# inherits WEBDSP::RequestHandlerGroup

	override	Boolean	fEnabled = TRUE
	override	List	fRequestHandlers = { { 'KPOCustRT.KPOCustRTConfigure', Undefined }, { 'adminKPOCUSTRT.AdminConfiguration', Undefined }, { 'adminkpocustrt.AdminConfiguration2', Undefined }, { 'adminKPOCUSTRT.catattributes', Undefined } }


	override script __Init
	
			
				//	This function registers all the request handlers it
				//	is in charge of.
				
				function Init()
					
					if ( .fEnabled )
						echo("KPOCUSTRT.init: " + Str.String(.fRequestHandlers))
						
						$WebDsp.RequestHandlerSubsystem.RegisterItems( .fRequestHandlers )
					end
				end
			
		
	
	endscript

end
