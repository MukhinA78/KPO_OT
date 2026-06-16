package KPOCORRESPONDENCE::AdminRequestHandlers

public object AFEAgentSetup inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE AdminRequestHandler'#

	public		Dynamic	fMMask
	public		Dynamic	fDMask
	public		Dynamic	fHMask
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'AFEAgentSetup.html'
	public		Dynamic	fResponse
	public 		Dynamic fScheduleEnabled
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Assoc		ret
		ret.OK = true
		ret.errmsg = undefined
		Dynamic		res
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Object		uSession = prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		
		.fResponse = Assoc.CreateAssoc()
		.fResponse.data = Assoc.CreateAssoc()
		
		Integer 	nodeID
		DAPINODE 	node
		String		nodeName
		Boolean 	extendedLog
		
		//get settings
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'AFEAgent' )
		
		if IsNotError( res ) && IsDefined(	res )
			nodeID 			= res.RootFolder
			extendedLog  	= res.ExtendedLog
		else
			nodeID 			= 2000 //'Enterprise'
			extendedLog  	= false
		end 
		
		if IsDefined( nodeID )
			node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, nodeID )
			if ( !IsError( node ) )
				
				res = $LLIAPI.LLNode.NodePath( node )
				
				if ( res.OK )
					nodeName = res.Path
				else
					nodeID = Undefined
				end
			else
				nodeName = ''
				nodeID = Undefined
			end
		end
		
		.fResponse.data.rootFolder_ID = nodeID
		.fResponse.data.rootFolder_PathSaved = nodeName
		.fResponse.data.ExtendedLog = ExtendedLog ? 'CHECKED' : ''
		
		// get the current settings for the schedule
		Dynamic sched = .GetSchedule( capiSession, request )
		
		if IsDefined( sched )
			// generate a mask based on the current settings to set the checkboxes
			// in the HTML page
			.fDMask = ._MakeMask( 7, sched.DayMask )
			.fHMask = ._MakeMask( 24, sched.HourMask )
			.fMMask = ._MakeMask( 12, sched.MinuteMask )
			
			// get the 'enabled' option
			if sched.Enabled
				.fScheduleEnabled = 'CHECKED'
			end
		else
			.fError = [KPOCORRESPONDENCE_ERRORS.UnableToRetrieveDefaultSettings]
		end
		
		return Undefined
	end
	
	public function Assoc GetSchedule( Dynamic capiSession, Record Args )
		
		Dynamic 	results
		Assoc		sched
		// check to see if a schedule already exists
		results = $AgentUtils.ScheduleGet( \
								capiSession, \
								$KPOCORRESPONDENCE.ChangePermissionsAFEAgent.fUserID, \
								$KPOCORRESPONDENCE.ChangePermissionsAFEAgent.fAgentID )
		
		// if this is the first time setting up the schedule, then set some defaults
		if IsDefined( results ) && Length( results )
			sched = Assoc.FromRecord( results[1] )
		else
			sched = $KPOCORRESPONDENCE.Utils.GetDefaultSchedule( \
						$KPOCORRESPONDENCE.ChangePermissionsAFEAgent.fUserID, \
						$KPOCORRESPONDENCE.ChangePermissionsAFEAgent.fAgentID,\
						"KPOCORRESPONDENCE AFE Update permissions agent" )
		end
		
		return sched
	end
	
	public function Assoc GetDefaultSchedule( Integer UserID, Integer AgenID)
		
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
		
		sched.UserID = UserID							// user who owns the agent
		sched.AgentID = AgenID							// the agents id
		sched.MonthMask = 0								// not used
		sched.DayMask = 127								// every day
		sched.HourMask = 8								// at 3 am
		sched.MinuteMask = 1
		sched.TimeZoneOffset = 0						// not used
		sched.Enabled = 0								// off by default
		sched.ParamInt1 = 0								// what does this signify??
		sched.AgentName = 'KPOCORRESPONDENCE AFE Documents update'
		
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
