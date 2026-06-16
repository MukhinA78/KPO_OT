package KPOTRANSMITTALEXTENSION::LLRequestHandlers::DisciplinesDict

public object GetProjects inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

override	Boolean	fEnabled = true



	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		res
		String		query
		dynamic 	dbr
		query = "Select pn.Attr_RecordID, pn.Attr_Description  from KPO_EDPM_ProjectNames pn"
				
		dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
		if (dbr)&& Length(dbr)>0
			res.ok = true
			res.values = dbr
		else
			res.ok = false
			res.errMsg = "Error geting project names"
		end
		
		
		//res.recordID = r.recordID
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.toJSON( res ) )
	end
	
	
end