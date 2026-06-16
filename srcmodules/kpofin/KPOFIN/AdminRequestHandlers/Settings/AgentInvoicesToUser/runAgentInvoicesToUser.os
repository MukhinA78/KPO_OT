package KPOFIN::AdminRequestHandlers::Settings::AgentInvoicesToUser

public object runAgentInvoicesToUser inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object	prgCtx	= .PrgSession()
		assoc	ret = $KPOFIN.Utils.runAgentInvoicesToUser( prgCtx )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
