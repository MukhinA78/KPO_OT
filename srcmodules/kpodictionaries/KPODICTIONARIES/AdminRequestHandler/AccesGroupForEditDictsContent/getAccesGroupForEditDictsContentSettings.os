package KPODICTIONARIES::AdminRequestHandler::AccesGroupForEditDictsContent

public object getAccesGroupForEditDictsContentSettings inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic	ctxIn, \
		Dynamic	ctxOut, \
		Record	r)
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = $KPODICTIONARIES.Utils.getAccesGroupForEditDictsContentSettings(prgCtx)
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
end