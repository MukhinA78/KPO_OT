package KPOHR::AdminRequestHandlers::Settings

public object exportAttibutesOfXMLMap inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		//assoc		ret = $KPOHR.XMLUtils.exportAttibutesOfXMLMap( prgCtx )
		assoc		ret = $KPOHR.XMLUtils.UploadCVsFromDisc( prgCtx )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
