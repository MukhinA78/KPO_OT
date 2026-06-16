package KPOCUSTRT

/**
 * 
 * 		This is a good place to put documentation about your OSpace.
 */
public object Root

	public		Object	Globals = KPOCUSTRT::Globals



	script Startup
	
				//
				// Initialize globals object
				//
				Object	globals = $KPOCUSTRT = .Globals.Initialize()
				
				$KPOCustRT.PatchSubsystem = $Kernel.Subsystem.New(globals.DefaultPatch.Init())
				//$KPOCustRT.PlaceHolder = $Kernel.Subsystem.New( globals.DefaultPlaceHolder.Init() )
				$KPOCustRT.HTMLMaps = Assoc.CreateAssoc()
				
				//
				// Initialize objects with __Init methods
				//
				$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
				
				
				// HTML template mapping
				//String filePath = $KPOCustRT.CustomizationRTWebModule.pathPrefix()
				
				//$KPOCustRT.HTMLmap.MapModules(filePath + 'modulemap')
				
				//String installDir = $HTMLFilePrefix[:-6]
				
				//$KPOCustRT.HtmlMap.MapDirectory(installDir, filePath + 'htmlmap')
				
		
		
	
	endscript

end
