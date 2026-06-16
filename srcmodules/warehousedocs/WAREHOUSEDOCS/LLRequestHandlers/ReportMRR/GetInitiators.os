package warehousedocs::LLRequestHandlers::ReportMRR

public Object GetInitiators inherits warehousedocs::LLRequestHandlers::LLRequestHandler

override	Boolean	fEnabled = true



	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		res
		String		query
		dynamic 	dbr
		query = " select k2.ID as userID " + \
				" , k2.Name as userLogin " + \
				" , CONCAT_WS (' ', k2.LastName, k2.FirstName) as LastName " + \
				" , k2.MailAddress " + \
				" from KUAF k2 " + \
				" where k2.ID in ( " + \
					" Select distinct(ww.Work_OwnerID) from WWork ww) " + \
				" and k2.Deleted = 0 "
			

		dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
		if (dbr)&& Length(dbr)>0
			res.ok = true
			res.values = dbr
		else
			res.ok = false
			res.errMsg = [WAREHOUSEDOCS_ERRMSG.DBError]
		end
		
		
		//res.recordID = r.recordID
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.toJSON( res ) )
	end
	
	
end