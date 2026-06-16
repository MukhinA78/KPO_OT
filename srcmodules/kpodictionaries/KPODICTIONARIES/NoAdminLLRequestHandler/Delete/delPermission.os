package KPODICTIONARIES::NoAdminLLRequestHandler::Delete

public object delPermission inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = {\
		{'dictID', 2, 'dictID', false}, \
		{'recordID', 2, 'recordID', false}, \
		{'RoleID', 2, 'dictID', false} \
	}
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON($KPODICTIONARIES.Utils.DelDictionaryPermissions(.PrgSession(), r.dictID, r.RecordID, r.RoleID)))
	end
end