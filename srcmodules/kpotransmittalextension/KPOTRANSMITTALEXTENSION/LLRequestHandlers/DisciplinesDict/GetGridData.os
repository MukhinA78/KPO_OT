package KPOTRANSMITTALEXTENSION::LLRequestHandlers::DisciplinesDict

public object GetGridData inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

override	Boolean	fEnabled = true



	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		res
		String		query
		dynamic 	dbr

		
			query = Str.Format("Select * from  KPO_EDPM_DisciplinesForProjects kdp where kdp.disciplineID = %1 and kdp.projectID = %2"
																							,r.DisciplineID
																							,r.ProjectID)
			dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
			if (dbr)
				res.ok = true
				res.values = dbr
			end																
	
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.toJSON( res ) )
	end
	
	
end