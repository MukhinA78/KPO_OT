package KPOFIN::AdminRequestHandlers::Settings::FillClearAndArchivedDate

public object runFillClearAndArchivedDate inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object	prgCtx	= .PrgSession()
		assoc	ret = $KPOFIN.Utils.runAgentFillClearAndArchivedDate( prgCtx )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
