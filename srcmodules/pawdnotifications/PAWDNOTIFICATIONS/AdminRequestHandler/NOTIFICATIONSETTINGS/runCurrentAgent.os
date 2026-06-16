package PAWDNOTIFICATIONS::AdminRequestHandler::NOTIFICATIONSETTINGS

// Run agent manual
 
public object runCurrentAgent inherits PAWDNOTIFICATIONS::AdminRequestHandler::AdminRequestHandler
	override	List	fPrototype = { { 'agentId', IntegerType, 0, FALSE, 0 } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = $PAWDNOTIFICATIONS.Utils.runAgent( prgCtx, r.agentId, true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
