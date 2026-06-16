package KPOWFEXTENTION::RequestHandlers

public object getDocumentsRemarksValues inherits KPOWFEXTENTION::RequestHandlers::RequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { { 'workID', 2, 'workID', FALSE } }
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
			
		Object				prgCtx		= .PrgSession()
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		String				userLogin
		Integer				userID
		Dynamic				dbResults
		String				sqlStr = "SELECT files.comment,files.commentDate,files.fileName "+\	  
	  								"FROM PMEDocs_pakage_comments_title as title "+\
									"JOIN PMEDocs_pakage_comments_files as files on files.titleId = title.ID "+\
	  								"WHERE title.workId = :A1 and files.taskId = :A2",\
							outStr,\
							headerString = "Pragma: no-cache" + Web.CRLF + \
									"Cache-Control: no-cache" + Web.CRLF + \
									"Content-Type: application/json; charset=utf-8" + ( Web.CRLF + Web.CRLF )
		Assoc				retValue = Assoc.CreateAssoc()
		
		
		userID = prgCtx.fUSession.fUserId
		//$APIUser.GetUserIDByName(userLogin)
			
				
		if isDefined(userID)
			if ( dbConnect.StartTrans() )
				dbResults = CAPI.Exec( LLConnect, sqlStr, r.workID, r.taskId )
				dbConnect.EndTrans( IsNotError( dbResults ) )
			end
		
			if( IsNotError( dbResults )&& Length(dbResults) > 0 )
				retValue.OK = TRUE
				retValue.value = dbResults
			elseif (Length(dbResults) == 0)
				retValue.OK = FALSE
				retValue.errMsg = 'Could not find remarks'
			else	
				retValue.OK = FALSE
				retValue.errMsg = 'Error while fetching Remarks values.'
			end
		else
			retValue.OK = FALSE
			retValue.errMsg = 'Error while fetching user id for login: ' +Str.String(userLogin)
		end
		
		outStr = Web.ToJSON( retValue );
		
		Web.Write( ctxOut, headerString + outStr + ( Web.CRLF + Web.CRLF ) )
		
		if ( Type( ctxOut ) == Socket.SocketType )
			
			Socket.Close( ctxOut )
			.fSocketClosed = TRUE	
		end
		
		return Undefined
	end
end
