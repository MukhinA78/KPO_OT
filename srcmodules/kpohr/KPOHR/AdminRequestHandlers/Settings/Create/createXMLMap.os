package KPOHR::AdminRequestHandlers::Settings::Create

public object createXMLMap inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object	prgCtx	= .PrgSession()
		assoc	ret = $KPOHR.XMLUtils.CreateXMLDictionariesFile( prgCtx )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
