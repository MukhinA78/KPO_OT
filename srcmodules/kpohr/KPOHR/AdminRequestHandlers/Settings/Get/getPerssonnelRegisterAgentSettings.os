package KPOHR::AdminRequestHandlers::Settings::Get

public object getPerssonnelRegisterAgentSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object	prgCtx	= .PrgSession()
		Dynamic	settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'SynchronizationAgentSettings' )
		Dynamic sched 		= $SSCOMMON.Utils.getDefaultSchedule();
		
		if( settings && sched )
			settings.DMask = (settings.DMask)?settings.DMask:sched.DayMask
			settings.HMask = (settings.HMask)?settings.HMask:sched.HourMask
			settings.MMask = (settings.MMask)?settings.MMask:sched.MinuteMask
		end
		
		assoc ret = ( settings )?settings:Assoc.CreateAssoc()
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
