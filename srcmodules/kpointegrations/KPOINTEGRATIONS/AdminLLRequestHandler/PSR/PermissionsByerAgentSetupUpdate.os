package KPOINTEGRATIONS::AdminLLRequestHandler::PSR

public object PermissionsByerAgentSetupUpdate inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Dynamic res
		Assoc		retVal
		retVal.ok = true
		retVal.errMsg = undefined
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Object		uSession 	= prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		
		Assoc		settings
		boolean		yes = true, no = false
		settings.EnableLogging 	= IsFeature( request, 'EnableLogging' ) ? yes : no
		settings.logFile	 	= (IsFeature( request, 'logFile' ) && Length(request.logFile) > 0) ? request.logFile : "C:\OPENTEXT\logs\agents\SetPermissionsByer.txt"
		
		res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'PermissionsByerAgent', settings )
		
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Settings not saved"
		end
		
		// make sure the Agent subsystem is enabled
		if $AgentEnabled
			._SaveSchedule( capiSession, request )
		else
			.fError = [resubmission_Error.TheAgentSubsystemIsNotCurrentlyEnabled]
		end
		
		if IsUndefined( .fError )
			.fLocation = request.nextURL
		end
		return Undefined
	end
	
	function void _SaveSchedule( Dynamic capiSession, Record args )
		
		Dynamic		retVal
		record		sched
		Dynamic		results
		Assoc		a = Assoc.FromRecord( args )
		
		// check to see if a schedule already exists
		results = $AgentUtils.ScheduleGet( \
								capiSession, \
								$PAWDPATCHES.SetPermissionsByer.fUserID, \
								$PAWDPATCHES.SetPermissionsByer.fAgentID )
		
		if IsDefined( results ) && Length( results )
			sched = results[1]
		else
			sched = Assoc.ToRecord(.GetDefaultSchedule( \
								$PAWDPATCHES.SetPermissionsByer.fUserID, \
								$PAWDPATCHES.SetPermissionsByer.fAgentID,\
								"PAWDPATCHES Update permissions for buyers agent" ))
		end
		
		// retrieve the updates from the user
		sched.DayMask = ._CrackMask( a, 'd', 1 )
		sched.HourMask = ._CrackMask( a, 'h', 1 )
		sched.MinuteMask = ._CrackMask( a, 'm', 1 )
		sched.Enabled = IsDefined( a.Enable ) ? 1 : 0
		
		// perform add if there is not an existing schedule id
		if !RecArray.IsColumn(sched, 'SchedID') || IsUndefined( sched.SchedID )
			
			retVal = $AgentUtils.ScheduleAdd( capiSession, sched )
			
			if IsError( retVal )
				.fError = [WebNotify_ErrMsg.ErrorAddingSchedule]
			end
			
			// perform update
		else
			retVal = $AgentUtils.ScheduleUpdate( capiSession, sched )
			
			if IsError( retVal )
				.fError = [WebNotify_ErrMsg.ErrorUpdatingSchedule]
			end
		end
	end
	
	// copied from WebNotify
	//
	// Looks in the args assoc for keys in the format 'd'|'h'|'m' + 'mask_' + Integer
	// that represent checkboxes passed in from the HTML page
	//
	// Converts the keys that are found to their corresponding position in the bitmask
	// and toggles them on
	//
	// Common usage is:
	//		sched.DayMask = ._CrackMask( a, 'd', 1 )
	//		sched.HourMask = ._CrackMask( a, 'h', 1 )
	//		sched.MinuteMask = ._CrackMask( a, 'm', 1 )
	//
	function Integer _CrackMask( Assoc a, String s, Integer n )
		
		Dynamic		x
		
		Integer		mask = 0
		String		maskName = s + 'mask' + Str.String( n ) + '_'
		Integer		maskLen = Length( maskName )
		Integer		maskOff = maskLen + 1
		
		for x in Assoc.Keys( a )
			if Str.Cmp( maskName, x, maskLen ) == 0
				mask = mask | ( 1 << Str.StringToValue( x[ maskOff: ] ) )
			end		
		end
		
		if mask == 0
			switch s
				case 'd'
					.fError = [WebNotify_ErrMsg.NoDaysSpecifiedInSchedule]
				end
				
				case 'h'
					.fError = [WebNotify_ErrMsg.NoHoursSpecifiedInSchedule]
				end
				
				case 'm'
					.fError = [WebNotify_ErrMsg.NoMinutesSpecifiedInSchedule]
				end
			end
		end
		
		return mask
	end
end
