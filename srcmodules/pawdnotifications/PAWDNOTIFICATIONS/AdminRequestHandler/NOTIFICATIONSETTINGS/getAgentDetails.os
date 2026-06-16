package PAWDNOTIFICATIONS::AdminRequestHandler::NOTIFICATIONSETTINGS

// Get information about agent by id

public object getAgentDetails inherits PAWDNOTIFICATIONS::AdminRequestHandler::AdminRequestHandler
	override	List	fPrototype = { { 'agentId', IntegerType, 0, FALSE, 0 } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = Assoc{'ok':true, 'data':'', 'errMsg':''}
		Dynamic		el
		List		allAgents = $PAWDNOTIFICATIONS.Utils.getAllAgentsData( prgCtx )
		
		for	el in allAgents
			if( el.id == r.agentId )
				ret.data = el
				break
			end
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
