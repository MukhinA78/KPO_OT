package PAWDNOTIFICATIONS::AdminRequestHandler::NOTIFICATIONSETTINGS

// Get information about agent schedule

public object getAgentDataSchedule inherits PAWDNOTIFICATIONS::AdminRequestHandler::AdminRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { { 'agentID', 2, 'agentID', FALSE }, { 'userID', 2, 'userID', FALSE }, { 'agentName', -1, 'agentName', FALSE } }
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r ) 
		
		Object		prgCtx		= $sscommon.Utils.GetAdminPrgCtx()
		Assoc 		ret, schedule 	= $SSCOMMON.Utils.getDefaultSchedule( r.userID, r.agentID, r.agentName )
		Object		uSession 	= prgCtx.uSession()
		Dynamic		settings, capiSession = uSession.fDbConnect.fConnection
		Dynamic results = $AgentUtils.ScheduleGet(capiSession, r.userID, r.agentID )
		if IsDefined( results ) and Length( results ) > 0
			schedule = Assoc.FromRecord( results[1] )
			ret.schedule = Assoc.FromRecord( results[1] )
		else
			ret.schedule = schedule
		end		
		settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDNOTIFICATIONS', 'ExtendetAgentsData')
		if( settings )
			ret.extData = settings
		end
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		return undefined
	end
end
