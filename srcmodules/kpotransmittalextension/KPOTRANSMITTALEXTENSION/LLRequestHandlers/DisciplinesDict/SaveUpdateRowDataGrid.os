package KPOTRANSMITTALEXTENSION::LLRequestHandlers::DisciplinesDict

public object SaveUpdateRowDataGrid inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

override	Boolean	fEnabled = true



	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		res
		String		query
		dynamic 	dbr, sequense
		

		if (isFeature(r, 'rowID') && r.rowID != '')
			query= Str.Format("Select * from KPO_EDPM_DisciplinesForProjects kpd where  " +
				   "kpd.Attr_RecordID = %1 and kpd.disciplineID = %2 and kpd.projectID = %3"
														,r.rowID
				   										,r.DisciplineID
														,r.ProjectID
				   			  )
			dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)	
			if Length(dbr) > 0
				query= Str.Format("update KPO_EDPM_DisciplinesForProjects " +
						"set userLogin = '%1', userName = '%2', userID = %3, MailAddress = '%4' " +
				   		"where Attr_RecordID = %5 and disciplineID = %6 and projectID = %7"
														,r.userLogin
				   										,r.userName
														,r.userID
				   										,r.MailAddress
														,r.rowID
				   										,r.DisciplineID
														,r.ProjectID
				   			  )
				dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
			else
				res.ok = false
				res.errMSG = "Error can't find row with an ID: " + r.rowID
			end					
		else
			//get seq for row
			query=	"select max(kdp.Attr_RecordID)+1 as seq from KPO_EDPM_DisciplinesForProjects kdp"
			dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
			if isNotError(dbr)
				if isDefined(dbr[1].seq)
					sequense = dbr[1].seq
				else
					sequense = 1
				end
				query = Str.Format("insert into KPO_EDPM_DisciplinesForProjects values (%1,%2,%3,'%4','%5',%6,'%7')"	
									,sequense
									,r.DisciplineID
									,r.ProjectID
									,r.userLogin
									,r.userName
									,r.userID
									,r.MailAddress)
				dbr = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)	
				if dbr == 1
					res.ok = true
				else
					res.ok = false
					res.errMSG = "Error adding a new Row, SQL request failed"
				end		
			else
				res.ok = false
				res.errMSG = "Error getting sequens for row"
			end		
			
		end

		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.toJSON( res ) )
	end
	
	
end