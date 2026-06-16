package KPOHR::AdminRequestHandlers::Settings::Run

public object runPersonnelRegisterAgent inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	=	.PrgSession()
		Assoc		ret
		
		ret = $KPOHR.Utils.runSynchronizationAgent( prgCtx, 9016 );
		String	resultStr = $SSCOMMON.Utils.toJSON( ret );
		return	$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr );
	end
end
