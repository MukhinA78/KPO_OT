package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object GetDictionaries inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object	prgCtx	= .PrgSession()
		String	nameFilterData
		if (isFeature(r, 'nameFilterData'))
			
			nameFilterData = r.nameFilterData
		end
		
		Boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		Assoc res = $KPODICTIONARIES.Utils.GetDictionarys(prgCtx, undefined, nameFilterData, !isAdmin)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(res.value))
	end
end