package KPOINTEGRATIONS::AdminLLRequestHandler::EMOC

public object runSynchronizationEmocAgent inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret
		
		ret = $KPOINTEGRATIONS.EmocUtils.runSynchronizationAgent( prgCtx )
		String 		resultStr = $SSCOMMON.Utils.toJSON( ret )
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
