package PMEDOCATTACHMENTS::LLRequestHandler::Request

public object updateDublicateNickName inherits PMEDOCATTACHMENTS::LLRequestHandler::LLRequestHandler
	
	override	function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	$sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret = $PMEDOCATTACHMENTS.Utils.updateDublicatedNikName( prgCtx )
		$SSCOMMON.Utils.sendJSON(ctxOut, this, Web.toJSON( ret ) )
		return undefined
	end
end