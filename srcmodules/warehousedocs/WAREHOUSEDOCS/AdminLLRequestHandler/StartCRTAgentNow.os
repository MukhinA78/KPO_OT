package WAREHOUSEDOCS::AdminLLRequestHandler

public Object StartCRTAgentNow inherits WAREHOUSEDOCS::AdminLLRequestHandler::AdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= $sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret
				
		ret = $WAREHOUSEDOCS.UtilsNew.runAgentCRTQueueToSap(prgCtx)
		
		String		resultStr = $SSCOMMON.Utils.toJSON( ret )
		return		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr ) 
	end
end
