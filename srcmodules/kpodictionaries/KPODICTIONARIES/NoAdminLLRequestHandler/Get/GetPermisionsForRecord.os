package KPODICTIONARIES::NoAdminLLRequestHandler::Get

public object GetPermisionsForRecord inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {\
		{'dictID', 2, 'dictID', false}, \
		{'recordID', 2, 'recordID', false} \
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object	prgCtx	= .PrgSession()
		Assoc	res = $KPODICTIONARIES.Utils.GetDictionaryPermissions(prgCtx, r.dictID, r.recordID)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(res))
	end
end