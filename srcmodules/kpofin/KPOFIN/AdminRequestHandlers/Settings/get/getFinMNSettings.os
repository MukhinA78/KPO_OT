package KPOFIN::AdminRequestHandlers::Settings::get

public object getFinMNSettings inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		Object		prgCtx	 = .PrgSession()
		Object		uSession = prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		Dynamic		settings = CAPI.IniGet(.fPrgCtx.fDbConnect.fLogin, 'kpofinmn', 'archiveAgentSettings')
		Dynamic		defaultSched = $SSCOMMON.Utils.getDefaultSchedule()
		Dynamic		agentSched = $AgentUtils.ScheduleGet(capiSession,	1000, 9035)[1]
		
		if(settings && agentSched && defaultSched)
			settings.agentEnabled = (agentSched.Enabled)
			settings.DMask = (agentSched.DayMask) ? agentSched.DayMask : defaultSched.DayMask
			settings.HMask = (agentSched.HourMask) ? agentSched.HourMask : defaultSched.HourMask
			settings.MMask = (agentSched.MinuteMask) ? agentSched.MinuteMask : defaultSched.MinuteMask
		end
		
		assoc ret = (settings)?settings:Assoc.CreateAssoc()
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
end
