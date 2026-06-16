package SSCOMMON::AdminRequestHandlers

public object getAgentSchedule inherits SSCOMMON::SSCommonAdminLLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { \
		{ 'agentID', 2, 'agentID', FALSE }, \
		{ 'userID', 2, 'userID', FALSE }, \
		{ 'agentName', -1, 'agentName', FALSE } \
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		= $sscommon.Utils.GetAdminPrgCtx()
		Assoc 		schedule 	= $sscommon.Utils.getDefaultSchedule( r.userID, r.agentID, r.agentName )
		Object		uSession 	= prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		Dynamic results = $AgentUtils.ScheduleGet(capiSession, r.userID,r.agentID )
		if IsDefined( results ) and Length( results ) > 0
			schedule = Assoc.FromRecord( results[1] )
		end		
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( schedule ) );
		return undefined
	end

end
