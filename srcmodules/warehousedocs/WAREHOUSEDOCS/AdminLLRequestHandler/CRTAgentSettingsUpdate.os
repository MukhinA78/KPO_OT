package WAREHOUSEDOCS::AdminLLRequestHandler

public Object CRTAgentSettingsUpdate inherits WAREHOUSEDOCS::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
				
				Assoc		retVal
				Dynamic		res
				Assoc		settings
				
				Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()	
				Object		uSession = prgCtx.uSession()
				Dynamic		capiSession = uSession.fDbConnect.fConnection
				retVal.ok = true
				retVal.errMsg = undefined
				
				.fPrgCtx = prgCtx
								
				settings.DocTypeAttrID = Str.StringToInteger(request.DocTypeAttrID)
				settings.CRTValueRecID = Str.StringToInteger(request.CRTValueRecID)
				settings.BatchAttrID = Str.StringToInteger(request.BatchAttrID)
				settings.BatchField = request.BatchField
				settings.MaterialField = request.MaterialField
				settings.Iterations = Str.StringToInteger(request.Iterations)
				settings.IterationsToday = Str.StringToInteger(request.IterationsToday)
				settings.sapSys = request.sapSys
				

				res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'CRTAgent', settings )
			
				if IsUndefined( res ) or IsError( res )
					retVal.ok = false
					retVal.errMsg = "Settings  not saved"
				end
				
				// make sure the Agent subsystem is enabled
				if $AgentEnabled
					._SaveSchedule( capiSession, request )
				else
					.fError = [resubmission_Error.TheAgentSubsystemIsNotCurrentlyEnabled]
				end
								
				.fLocation = request.nextURL
				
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
								1000, \
								9040 )
	
		if IsDefined( results ) && Length( results )
			sched = results[1]
		else
			sched = Assoc.ToRecord($SSCOMMON.Utils.GetDefaultSchedule( \
								1000, \
								9040,\
								"CRT batch to sap" ))
		end
		
		// retrieve the updates from the user
		sched.DayMask = $SSCOMMON.Utils._CrackMask( a, 'd', 1 )
		sched.HourMask = $SSCOMMON.Utils._CrackMask( a, 'h', 1 )
		sched.MinuteMask = $SSCOMMON.Utils._CrackMask( a, 'm', 1 )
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
end
