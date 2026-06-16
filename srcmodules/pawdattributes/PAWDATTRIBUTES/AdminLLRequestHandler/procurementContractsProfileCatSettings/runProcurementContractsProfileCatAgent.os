package PAWDATTRIBUTES::AdminLLRequestHandler::procurementContractsProfileCatSettings

public object runProcurementContractsProfileCatAgent inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	.PrgSession()
		Assoc		ret
		
		ret = $PAWDATTRIBUTES.AgentUtils.runProcurementContractsProfileCatAgent( prgCtx, 9015 )
		String 		resultStr = $SSCOMMON.Utils.toJSON( ret )
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
