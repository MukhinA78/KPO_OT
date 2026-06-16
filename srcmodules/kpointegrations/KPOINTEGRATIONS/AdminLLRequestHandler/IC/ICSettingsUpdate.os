package KPOINTEGRATIONS::AdminLLRequestHandler::IC

public object ICSettingsUpdate inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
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
				
				if IsFeature(request, "IsActive")
					settings.IsActive = true
				else
					settings.IsActive = false
				end
				
				if IsFeature(request, "BufferCategoryDelete")
					settings.BufferCategoryDelete = true
				else
					settings.BufferCategoryDelete = false
				end
				
				if IsFeature(request, "SingleSend")
					settings.SingleSend = true
				else
					settings.SingleSend = false
				end	
				
				settings.rootfolder_ID 			= Str.StringToInteger(request.rootfolder_ID)
				settings.rootfolder_Path 		= request.rootfolder_Path
				settings.icuser_ID 				= Str.StringToInteger(request.icuser_ID)
				settings.icuser_Name 			= request.icuser_Name
				settings.cc				 		= request.cc			

				res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'ICSettings', settings )
			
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
								$KPOINTEGRATIONS.ICWarehouseErrorsNotification.fUserID, \
								$KPOINTEGRATIONS.ICWarehouseErrorsNotification.fAgentID )
	
		if IsDefined( results ) && Length( results )
			sched = results[1]
		else
			sched = Assoc.ToRecord($SSCOMMON.Utils.GetDefaultSchedule( \
								$KPOINTEGRATIONS.ICWarehouseErrorsNotification.fUserID, \
								$KPOINTEGRATIONS.ICWarehouseErrorsNotification.fAgentID,\
								"KPOINTEGRATIONS IC Warehouse Errors Notification" ))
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
