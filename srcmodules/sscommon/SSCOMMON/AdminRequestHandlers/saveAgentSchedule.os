package SSCOMMON::AdminRequestHandlers

public object saveAgentSchedule inherits SSCOMMON::SSCommonAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { \
		{ 'agentID', 2, 'agentID', FALSE }, \
		{ 'enabled', 2, 'enabled', FALSE }, \
		{ 'userID', 2, 'userID', FALSE }, \
		{ 'agentName', -1, 'agentName', FALSE }, \
		{ 'dayMask', 2, 'dayMask', FALSE }, \
		{ 'hourMask', 2, 'hourMask', FALSE }, \
		{ 'minuteMask', 2, 'minuteMask', FALSE } \ 
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		Object		prgCtx = .PrgSession()
		Object		uSession 	= prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		Dynamic		retVal, sched, results
		String		errMsg = ""
		Boolean		ok = true
		// check to see if a schedule already exists
		results = $AgentUtils.ScheduleGet( \
								capiSession, \
								r.userID, \
								r.agentID )
								
		sched = $SSCOMMON.Utils.getDefaultSchedule( r.userID, r.agentID, r.agentName )
		
		if IsDefined( results ) && Length( results )
			sched = Assoc.FromRecord( results[1] )
		else
			sched = $SSCOMMON.Utils.getDefaultSchedule( r.userID, r.agentID, r.agentName )
		end
		
		// retrieve the updates from the user
		sched.Enabled	=	r.enabled
		sched.DayMask = (r.dayMask)?r.dayMask:127
		sched.HourMask = (r.hourMask)?r.hourMask:16777215
		sched.MinuteMask = (r.minuteMask)?r.minuteMask:65
		
		// perform add if there is not an existing schedule id
		if IsUndefined( sched.SchedID )
			retVal = $AgentUtils.ScheduleAdd( capiSession, Assoc.ToRecord(sched) )
			if IsError( retVal )
				ok = false
				errMsg = [WebNotify_ErrMsg.ErrorAddingSchedule]
			end
		// perform update
		else
			retVal = $AgentUtils.ScheduleUpdate( capiSession, Assoc.ToRecord(sched) )
			if IsError( retVal )
				ok	= false
				errMsg = [WebNotify_ErrMsg.ErrorUpdatingSchedule]
			end
		end
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( Assoc{"ok":ok,"errMsg":errMsg} ) )
		return undefined
	end

end
