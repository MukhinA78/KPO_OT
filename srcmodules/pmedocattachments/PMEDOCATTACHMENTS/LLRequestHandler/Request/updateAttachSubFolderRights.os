package PMEDOCATTACHMENTS::LLRequestHandler::Request

public object updateAttachSubFolderRights inherits PMEDOCATTACHMENTS::LLRequestHandler::LLRequestHandler
	override	List	fPrototype = { { 'attchFolderID', IntegerType, 0, FALSE, 0 } }
	override	function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 	=	$sscommon.Utils.GetAdminPrgCtx()
		Assoc		ret = $PMEDOCATTACHMENTS.Utils.updateAttachSubFolderRights( prgCtx, r.attchFolderID )
		$SSCOMMON.Utils.sendJSON(ctxOut, this, Web.toJSON( ret ) )
		return undefined
	end
end