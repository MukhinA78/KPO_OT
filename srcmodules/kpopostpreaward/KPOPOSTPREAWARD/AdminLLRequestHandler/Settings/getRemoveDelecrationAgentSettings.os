package KPOPOSTPREAWARD::AdminLLRequestHandler::Settings

public object getRemoveDelecrationAgentSettings inherits KPOPOSTPREAWARD::AdminLLRequestHandler::AdminLLRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		
		Object		prgCtx		=	.PrgSession()
		Object		uSession	=	prgCtx.uSession()
		Dynamic		capiSession	=	uSession.fDbConnect.fConnection
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'KPORemoveDelegationAgentSettings' )
		Dynamic 	defaultSched	= $SSCOMMON.Utils.getDefaultSchedule()
		Dynamic 	agentSched		= $AgentUtils.ScheduleGet( capiSession,	1000, 9034 )[1]
		
		if( settings && agentSched && defaultSched )
			if( agentSched.Enabled )
				settings.agentEnabled = true
			else
				settings.agentEnabled = false
			end
			settings.DMask = (settings.DMask)?settings.DMask:defaultSched.DayMask
			settings.HMask = (settings.HMask)?settings.HMask:defaultSched.HourMask
			settings.MMask = (settings.MMask)?settings.MMask:defaultSched.MinuteMask
		end
		
		return .ok( ctxOut, ( settings ) ? settings : Assoc.CreateAssoc() )
	end
end
