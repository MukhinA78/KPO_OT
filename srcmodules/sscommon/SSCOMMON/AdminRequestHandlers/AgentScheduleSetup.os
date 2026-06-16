package SSCOMMON::AdminRequestHandlers

public object AgentScheduleSetup inherits SSCOMMON::SSCommonAdminLLRequestHandler
	override	Boolean	fEnabled = false //abstract request handler
	public 		Assoc 	fSchedule
	public		Dynamic	fResponse
	public 		Integer fAgentID
	public 		String 	fLogFile
	public 		Integer fUserID
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		//Object		prgCtx		 = .PrgSession()
		//Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()	
		//Assoc		ret = Assoc{"OK":true, "errMsg":Undefined}
		//Dynamic		res		
		//Object		uSession = prgCtx.uSession()
		//Dynamic		capiSession = uSession.fDbConnect.fConnection
		
		//.fLogFile = $KPOHR.CreatePositionFoldersAgent.fLogFile
		//.fAgentID = $KPOHR.CreatePositionFoldersAgent.fAgentID
			
		//get settings
		//res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'CreatePositionFoldersAgent' )
		
		return Undefined
	end
	
	public function Assoc GetSchedule( Dynamic capiSession, Integer userId = undefined, Integer agentId = undefined, String agentName = undefined )
		
		Dynamic	results
		Assoc	sched
		
		// check to see if a schedule already exists
		results = $AgentUtils.ScheduleGet( capiSession, userId, agentId )
		
		// if this is the first time setting up the schedule, then set some defaults
		if IsDefined( results ) && Length( results )
			sched = Assoc.FromRecord( results[1] )
		else
			sched = $SSCOMMON.Utils.GetDefaultSchedule( userId, agentId, agentName)
		end
		
		return sched
	end
	
	// copied from webnotify
	//
	// Creates an Assoc that represents a mask used to enable/disable the
	// checkboxes in the HTML
	//
	// nMask = Number of bits in the mask (7=days, 24=hours, 12=minutes (on the fives)
	// mask =  bitmask representing the selection
	//
	// Common usage is:
	//		.fDMask = ._MakeMask( 7, sched.DayMask )
	//		.fHMask = ._MakeMask( 24, sched.HourMask )
	//		.fMMask = ._MakeMask( 12, sched.MinuteMask )
	//
	function Assoc _MakeMask( Integer nMask, Integer mask )
	
		Integer		n
		Assoc		outMask = Assoc.CreateAssoc( '' )
		
		for n = 0 to ( nMask - 1 )
			if ( mask & 1 ) != 0
				outMask.( n ) = 'CHECKED'
			end
	
			mask = mask >> 1
		end
	
		return outMask
	end
	
	function void _SaveSchedule( Dynamic capiSession, Record args, Integer agentID, Integer userID = 1000, String agentName = "" )
		
		Dynamic		retVal
		record		sched
		Dynamic		results
		
		Assoc		a = Assoc.FromRecord( args )
		
		// check to see if a schedule already exists
		results = $AgentUtils.ScheduleGet( capiSession, userID, agentID )
		
		if IsDefined( results ) && Length( results )
			sched = results[1]
		else
			sched = Assoc.ToRecord($SSCOMMON.Utils.GetDefaultSchedule( userId, agentId, agentName))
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

