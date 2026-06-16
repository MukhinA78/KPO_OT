package KPOTRANSMITTALEXTENSION::LLRequestHandlers::DisciplinesDict

public object GetEDPMUsers inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

override	Boolean	fEnabled = true



	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		res
		String		query
		dynamic 	dbr
		query = "select k2.ID as userID, k2.Name as userLogin, CONCAT_WS (' ', k2.LastName, k2.FirstName) as LastName, k2.MailAddress from KUAF k2 " + 
				 "where k2.ID in ( " + 
					"Select kch2.ChildID from [dbo].[KUAFChildren] kch2 where kch2.ID IN ( " +
												"Select kch.ChildID from [dbo].[KUAFChildren] kch where kch.ID = ( " +
												"Select k.ID from KUAF k where k.Name = 'PED : EDPM'))) " +
				 "and k2.Deleted = 0"
			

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