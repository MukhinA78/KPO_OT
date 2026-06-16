package KPOHR::AdminRequestHandlers::Settings::Get

public object getUpdatePermissionsFromOrgChartChangesAgent inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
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
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'UpdatePermissionsFromOrgChartAgentSettings' )
		if isUndefined(settings)
			settings = assoc{}
		end
		Dynamic	defaultSched	= $SSCOMMON.Utils.getDefaultSchedule()
		Dynamic	agentSched		= $AgentUtils.ScheduleGet( \
											capiSession, \
											1000, \
											9036 )[1]
		if( defaultSched && defaultSched )
			settings.agentEnabled = ( agentSched.Enabled ) ? !!true: !!false
			settings.DMask = (agentSched.DayMask) ? agentSched.DayMask : defaultSched.DayMask
			settings.HMask = (agentSched.HourMask) ? agentSched.HourMask : defaultSched.HourMask
			settings.MMask = (agentSched.MinuteMask) ? agentSched.MinuteMask : defaultSched.MinuteMask
		else
			ret = assoc{ "ok":false, "errMsg": "Scheduler ID=9036 is not exist" }
		end
		ret.settings = settings
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
