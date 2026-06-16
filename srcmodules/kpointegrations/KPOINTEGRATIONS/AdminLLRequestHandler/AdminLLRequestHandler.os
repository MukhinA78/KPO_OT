package KPOINTEGRATIONS::AdminLLRequestHandler

public object AdminLLRequestHandler inherits WEBADMIN::AdminLLRequestHandler
	override	String	fFuncPrefix = 'kpointegration';
	override	Boolean fEnabled = 	true;
	
	public function Assoc GetDefaultSchedule( Integer UserID, Integer AgenID, String agentName)
		
		Assoc sched = Assoc.CreateAssoc()
		
		Record	schedTmp = RecArray.CreateRecord ( { \
							"SchedID", \
							"UserID", \
							"AgentID", \
							"Enabled", \
							"MonthMask", \
							"DayMask", \
							"HourMask", \
							"MinuteMask", \
							"TimeZoneOffset", \
							"LastTime", \
							"NextTime", \
							"ParamInt1", \
							"ParamInt2", \
							"ParamStr3", \
							"ParamStr4", \
							"ReportID", \
							"ReportOptions", \
							"TransportID", \
							"MsgType", \
							"MsgAddress", \
							"AgentName" } )
							
		sched = Assoc.FromRecord( schedTmp )
		
		sched.UserID = UserID					// user who owns the agent
		sched.AgentID = AgenID					// the agents id
		sched.MonthMask = 0						// not used
		sched.DayMask 		= 127				// every day
		sched.HourMask 		= 16777215			// every hour
		sched.MinuteMask		= 65			// every 30 minutes at 00 and at 30 of each hour
		sched.TimeZoneOffset = 0				// not used
		sched.Enabled = 0						// off by default
		sched.ParamInt1 = 0						// what does this signify??
		sched.AgentName = agentName
		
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
end
