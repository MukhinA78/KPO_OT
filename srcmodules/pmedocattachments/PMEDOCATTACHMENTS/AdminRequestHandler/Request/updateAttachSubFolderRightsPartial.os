package PMEDOCATTACHMENTS::AdminRequestHandler::Request

public object updateAttachSubFolderRightsPartial inherits PMEDOCATTACHMENTS::AdminRequestHandler::AdminRequestHandler
	
	override	List	fPrototype = { { 'row', ListType, "", FALSE, "" } }
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = $PMEDOCATTACHMENTS.Utils.updateAttachSubFolderRightsPartial( prgCtx, r.row )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
