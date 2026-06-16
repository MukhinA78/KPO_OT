package KPOFIN::AdminRequestHandlers::Settings::FillClearAndArchivedDate

public object getFillClearAndArchivedDate inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		Object		uSession = prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpofin', 'agentFillClearAndArchivedDate' )
		Dynamic 	defaultSched	= $SSCOMMON.Utils.getDefaultSchedule()
		Dynamic 	agentSched		= $AgentUtils.ScheduleGet( capiSession,	1000, 9032)[1]
		
		if( settings && agentSched && defaultSched )
			settings.agentEnabled = !!(agentSched.Enabled)
			settings.DMask = (settings.DMask)?settings.DMask:defaultSched.DayMask
			settings.HMask = (settings.HMask)?settings.HMask:defaultSched.HourMask
			settings.MMask = (settings.MMask)?settings.MMask:defaultSched.MinuteMask
		end
		
		assoc ret = ( settings )?settings:Assoc.CreateAssoc()
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
