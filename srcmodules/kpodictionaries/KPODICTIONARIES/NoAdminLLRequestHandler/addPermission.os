package KPODICTIONARIES::NoAdminLLRequestHandler

public object addPermission inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {\
		{'dictID', 2, 'dictID', FALSE}, \
		{'recordID', 2, 'recordID', FALSE}, \
		{'RoleID', 2, 'dictID', FALSE}, \
		{'RoleName', StringType, 'RoleName', FALSE} \
	}
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object	prgCtx	 = .PrgSession()
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON($KPODICTIONARIES.Utils.AddPermission(
			prgCtx,
			r.dictId,
			r.recordId,
			r.RoleId,
			r.RoleName)))
	end
end