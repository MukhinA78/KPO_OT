package KPOINTEGRATIONS::AdminLLRequestHandler::PSR

public object PermissionsByerAgentStartNow inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Assoc res = Assoc.CreateAssoc()
		res.ok = true
		res.errMsg = ""
		
		Assoc	result
		Object	manualAgent
		/*
		$resubmission.AgentLog(	\
			Str.Format( [RESUBMISSION_AGENTLOG.ManualRunningOfTheFollowUpAgentBy], .fPrgCtx.USession().fUserName ), \
			UNDEFINED, UNDEFINED, UNDEFINED, UNDEFINED, FALSE)
		*/
		manualAgent = OS.NewTemp( $KPOINTEGRATIONS.PermissionsByerAgent )
		
		result = manualAgent.Execute()
		
		OS.Delete( manualAgent )
		
		//result.nextUrl = .Url() + '?func=admin.index'
		
		//.fData = result
		
		res.value = result.value
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res) )
	end
end
