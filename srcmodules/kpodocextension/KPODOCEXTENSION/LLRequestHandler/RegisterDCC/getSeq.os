package KPODOCEXTENSION::LLRequestHandler::RegisterDCC

public object getSeq inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic	ctxIn, Dynamic		ctxOut,	Record	r )
			
		
		Assoc 	res
		
		res = KPODOCEXTENSION::Utils::BulkUtils.getSeqDCCReg(r)
	
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end
