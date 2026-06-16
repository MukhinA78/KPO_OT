package SAPDMWFEXTENSION

public object Configure inherits WEBADMIN::AdminRequestHandler::Configure

	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'sapdmwfextension'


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
			
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'AgentStepUser', 'AgentStepUser')
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'CalculateDueDateSql', "begin sapdm_wf.calculateduedate(%1,%2,%3,%4,to_date('%5','DDMMYYYYHH24MISS')); end;")  
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'AddTaskToStorageSql', "begin sapdm_wf.addtasktostorage(%1,%2,%3,'%4','%5',%6,%7); end;")  
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'SaveTaskResultToStorageSql', "begin sapdm_wf.savetaskresulttostorage(%1,%2,%3,'%4'); end;")
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'TaskViewUrl', "%1GuiService/Task/View?WorkID=%2&SubWorkID=%3&TaskID=%4&editable=%5")
			$Kernel.SystemPreferences.AddPref(.Module().ModuleName(), 'OnBeforeFinishTaskUrl', "%1DispositionSettingsService/Task/View?Disposition=%2&WorkID=%3&SubWorkID=%4&TaskID=%5&IterNum=%6")
		end
		
		return undefined
	end

end
