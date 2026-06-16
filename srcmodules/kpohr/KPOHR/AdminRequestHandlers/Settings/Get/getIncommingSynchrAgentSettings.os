package KPOHR::AdminRequestHandlers::Settings::Get

public object getIncommingSynchrAgentSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	//public		Dynamic	fResponse
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Object		uSession = prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		Assoc		ret = assoc{"ok":true, "settings":assoc{}}
		
		Dynamic	defaultSched	= $SSCOMMON.Utils.getDefaultSchedule()
		Dynamic	agentSched		= $AgentUtils.ScheduleGet( \
											capiSession, \
											1000, \
											9073 )[1]
		if( defaultSched && defaultSched )
			ret.ok = true
			ret.settings.agentEnabled = ( agentSched.Enabled ) ? !!true: !!false
			ret.settings.DMask = (agentSched.DayMask) ? agentSched.DayMask : defaultSched.DayMask
			ret.settings.HMask = (agentSched.HourMask) ? agentSched.HourMask : defaultSched.HourMask
			ret.settings.MMask = (agentSched.MinuteMask) ? agentSched.MinuteMask : defaultSched.MinuteMask
		else
			ret = assoc{ "ok":false, "errMsg": "Scheduler ID=9073 is not exist" }
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
