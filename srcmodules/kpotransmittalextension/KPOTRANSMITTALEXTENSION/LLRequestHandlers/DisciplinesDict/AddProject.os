package KPOTRANSMITTALEXTENSION::LLRequestHandlers::DisciplinesDict

public object AddProject inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

override	Boolean	fEnabled = true



	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		res
		String		query
		dynamic 	dbr
		query = Str.Format("select * from KPO_EDPM_ProjectNames kep where kep.Attr_Description = '%1'", r.NewProject)
				
		dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
		if (dbr)&& Length(dbr)>0
			res.ok = false
			res.errMsg = "Name is already available in the project dictionary"
		else
			query = Str.Format("insert into KPO_EDPM_ProjectNames (Attr_Description, showInAttr, showInSearch) values('%1', 1, 1)"
									, r.NewProject)
			dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
			if (dbr==1)
				res.ok = true		
			end						
		end
		
		
		//res.recordID = r.recordID
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.toJSON( res ) )
	end
	
	
end