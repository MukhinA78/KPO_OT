package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public Object getTasksListByCompoundID inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { \
		{ 'compdocID', IntegerType, 'compdocID', FALSE }, \
		{ 'transmittalID', IntegerType, 'transmittalID', FALSE }
	}
	

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx	 = .PrgSession() //TODO check getting list on test User 
		UAPISESSION uSession = prgCtx.Usession().fSession
		Object		dbConnect = prgCtx.fDBConnect
		Dynamic		resultSQL, rec
		String 		textSQL
		Assoc 		rtnVal
		Integer		transmittalID, compDocID
		
		rtnVal.errMsg = ''
		rtnVal.ok = true
		
		if ( IsFeature( request, 'compdocID' ) && IsFeature( request, 'transmittalID' ))
			compDocID = request.compdocID
			transmittalID = request.transmittalID
			
			//TODO .fError
		end
		
		//TODO 1) Returned tasks in Audit 2) to handle events from Audit (new, edit, add...)
		
		textSQL = "Select D.DocID as DocID, DT.Name as DocName, TT.Name as TaskName, A.TaskID as TaskID, TT.DateAssigned, TT.DateCompleted" + \ 
				" ,case when TT.Status=0 then 'Pending' when TT.Status=1 then 'In Process' when TT.Status=2 then 'Issue' when TT.Status=3 then 'On Hold'" + \ 
				" when TT.Status=-1 then 'Completed' when TT.Status=-2 then 'Cancelled' else 'Undefined' end as TaskStatus" + \ 
				" ,RD.isreturned, A.EventCode, A.RoleCode as Role, A.isActual, A.Discipline" + \
				" ,(select STRING_AGG( CONVERT( NVARCHAR(max), ISNULL( ( ISNULL(U.FirstName, '') + ' ' + ISNULL(U.LastName, '') ), '' ) ), ', ' )) as strPerformersNames" + \
				" from KPO_EDPM_Transmittal_Audit A" + \
				" inner join KPO_EDPM_Transmittal_Audit_Docs D on D.AuditID = A.ID and D.RevisionID=%2" + \
				" inner join KPO_EDPM_Transmittal_Audit_Recipients R on R.AuditID = A.ID" + \
				" left join DTree DT on DT.DataID = D.DocID" + \
				" left join DTree TT on A.TaskID = TT.DataID" + \
				" left join KPO_EDPM_DCCReturnedDocuments RD on A.NodeID=RD.transId and D.DocID=RD.docid" + \
				" left join KUAF U on R.UserID = U.ID" + \
				" where A.NodeID = %1 and A.isActual = 1 and A.TaskID <> 0" + \
				" group by D.DocID, DT.Name, TT.Name, A.TaskID, TT.DateAssigned, TT.DateCompleted, TT.Status, RD.isreturned, A.EventCode, A.RoleCode, A.isActual, A.Discipline"

		textSQL = Str.Format( textSQL, transmittalID, compDocID )
		
		resultSQL = CAPI.Exec(dbConnect.fConnection,textSQL)	
		
		if isError( resultSQL )
			
			rtnVal.ok = false
			rtnVal.errMsg = Error.ErrorToString(resultSQL)
			.fError = Str.Format("Cannot get task list of the compound document. Error text: %1", rtnVal.errMsg) //TODO properties file
			
			return Undefined
		end
		
		rtnVal.data = resultSQL
		rtnVal.totalCount = length( resultSQL ) 

		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( rtnVal ) )

	end

end
