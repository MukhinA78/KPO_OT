package SAPDMUTILS

/**
 * This is a good place to put documentation about your OSpace.
 */
public object SapdmutilsRoot

	public		Object	Globals = SAPDMUTILS::SapdmutilsGlobals



	script Startup
	
		//
		// ============ Livelink V8.0 Startup Code is below =========
		//
		
		//
		// Initialize globals object
		//
		
		Object	globals = $Sapdmutils = .Globals.Initialize()
		
		//
		// Initialize objects with __Init methods
		//
		
		$Kernel.OSpaceUtils.InitObjects( globals.f__InitObjs )
		
		
		
		
	
	endscript

	public function TestMultiSocket
		Integer i
		
		for i = 1 to 2
			Scheduler.Background(.TestSocketOperations);
		end
		
	end

	public function void TestSocketOperations()
		
		Integer i
		for i = 1 to 1000
			String response = $SapdmUtils.HttpUtils.HttpRequest( "jira.terralink.ru", "http://jira.terralink.ru/secure/Dashboard.jspa", 8080)
			
			if (length(response) == 0)
				//Dialog.Message("Errorneous response detected!")
				echo('Error!')
			end
			echo(Str.ValueToString(i) + ' - ' + Str.ValueToString(System.ThreadIndex()))
			
		end
		echo('done')
	end
	
	

end
