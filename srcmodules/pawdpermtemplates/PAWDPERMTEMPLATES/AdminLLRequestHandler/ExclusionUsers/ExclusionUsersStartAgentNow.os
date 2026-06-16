package PAWDPERMTEMPLATES::AdminLLRequestHandler::ExclusionUsers

public object ExclusionUsersStartAgentNow inherits SSCOMMON::AdminRequestHandlers::AgentScheduleSetup
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'PAWDPERMTEMPLATES'
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Assoc res = Assoc.CreateAssoc()
		res.ok = true
		res.errMsg = ""
		res.value = "Agent executed!"
			
		Assoc	result
		Object	manualAgent
			
		manualAgent = OS.NewTemp( $PAWDPERMTEMPLATES.ExclusionUsersAgent )
		
		result = manualAgent.Execute()
			
		OS.Delete( manualAgent )
			
		//result.nextUrl = .Url() + '?func=admin.index'
			
		//.fData = result
			
		res.ok = result.ok
		res.errMsg = result.errMsg
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res) );
	end
end
