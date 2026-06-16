package KPOJOC::AdminRequestHandler::Settings::UsersProxy

public object getUsersProxyAgentSettings inherits KPOJOC::AdminRequestHandler::AdminRequestHandler
	override	String	fHTMLFile = 'UsersProxy\agent.html'
	public		Dynamic	fSettings
	public		Dynamic	fExistsClassifications
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 	=	.PrgSession()
		Object		uSession = prgCtx.uSession()
		Dynamic		capiSession = 	uSession.fDbConnect.fConnection
		Dynamic 	defaultSched	= $SSCOMMON.Utils.getDefaultSchedule()
		Dynamic 	agentSched		= $AgentUtils.ScheduleGet( \
											capiSession, \
											$KPOJOC.UserProxyAgent.fUserID, \
											$KPOJOC.UserProxyAgent.fAgentID )[1]
		assoc ret = assoc{"ok" : true, "errMsg" : "", "data" : assoc.createAssoc(), "settings" : assoc.createAssoc() }
		if( defaultSched && defaultSched )
			ret.data.ScheduleEnabled = ( agentSched.Enabled ) ? !!true: !!false
			ret.settings.DMask = (agentSched.DayMask) ? agentSched.DayMask : defaultSched.DayMask
			ret.settings.HMask = (agentSched.HourMask) ? agentSched.HourMask : defaultSched.HourMask
			ret.settings.MMask = (agentSched.MinuteMask) ? agentSched.MinuteMask : defaultSched.MinuteMask 
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
