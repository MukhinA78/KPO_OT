package KPONOTIFICATIONS

public object Configure inherits WEBADMIN::AdminRequestHandler::Configure

	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'kponotifications'

	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
	
		Assoc		checkVal
		checkVal.OK = TRUE
		
		.DoHelpInstall()
	
		if ( Str.CmpI( "yes", r.dofile ) == 0 )
			checkVal = .DoFileInstall()
		end
			
		if ( checkVal.OK )
		
			.DoDocumentationInstall()
			
			if ( .fHasDBSchema && Str.CmpI( "yes", r.dodb ) == 0 )
				checkVal = .DoDBInstall( r )
			end
					
			if ( checkVal.OK )
				
				checkVal = .DoCustomStep( r )
				
				if !( checkVal.OK )
					.fError = checkVal.ErrMsg
				end
	
			else
				.fError = Str.Format( "%1: %2", checkVal.ErrMsg, checkVal.APIError )
			end
		else
			.fError = checkVal.ErrMsg
		end
		
		if IsUndefined( .fError )
			
			$Kernel.SystemPreferences.AddPref( 'Modules', .Module().ModuleName(), .Module().VerNumAsString() )
			.fLocation = r.NextUrl
	
			if IsDefined( $JavaModule )
				$JavaModule.JavaModulePkg.GenerateStubDataXML()
			end
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'loging', 'false' )
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'nonifyFrom', 'mukhial@kpo.kz' )
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'frontURL', 'opentext.ini.kio.kz/OTCS/livelink.exe' )
		end
		
		return undefined
	end
end
