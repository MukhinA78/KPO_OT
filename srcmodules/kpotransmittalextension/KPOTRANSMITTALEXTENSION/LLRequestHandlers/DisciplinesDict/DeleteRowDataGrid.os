package KPOTRANSMITTALEXTENSION::LLRequestHandlers::DisciplinesDict

public object DeleteRowDataGrid inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

override	Boolean	fEnabled = true



	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		retVal = assoc{"ok": true, "errMsg":Undefined}
		String		query
		dynamic 	dbr
		if isFeature(r, "rowID")
			query = Str.Format("delete from KPO_EDPM_DisciplinesForProjects where Attr_RecordID = %1"
							,r.rowID
							   )
			dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
			if IsError(dbr)
				retVal.ok = false
				retVal.errMsg = "Error deleting row"
			end																
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.toJSON( retVal ) )
	end
	
	
end