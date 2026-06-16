package KPOWFEXTENTION::RequestHandlers

public object getLiveReportValues inherits KPOWFEXTENTION::RequestHandlers::RequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { { 'workID', integerType, 'workID', FALSE } }
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
		
		Object				prgCtx	= .PrgSession()
		Object				dbConnect	=	prgCtx.fDbConnect
		CAPICONNECT			LLConnect	=	dbConnect.fConnection
		
		String				sqlStr = "select lr.ID as id, dtree.Name as fileName, "+\
									"CASE WHEN sender.[Type] = 1 THEN  sender.Name ELSE (sender.LastName + SPACE(1) + sender.FirstName) END AS sender, "+\
									"CASE WHEN receiver.[Type] = 1 THEN  receiver.Name ELSE (receiver.LastName + SPACE(1) + receiver.FirstName) END AS receiver, dateSend as dateSend "+\
								  "from [PMEDocs_LiveReport] as lr "+\
									"join DTreeCore as dtree on lr.docId = dtree.DataID "+\
									"left join KUAF as sender on lr.sender = sender.ID "+\
									"left join KUAF as receiver on lr.receiver = receiver.ID "+\
								  "where workId = :A1 "	
		
		String				headerString = "Pragma: no-cache" + Web.CRLF + \
									"Cache-Control: no-cache" + Web.CRLF + \
									"Content-Type: application/json; charset=utf-8" + ( Web.CRLF + Web.CRLF )
		
		Integer				workID = request.workID
		String 				outStr, dateFrom = request.dateFrom, dateTo = request.dateTo
		Assoc				retValue
		Dynamic				dbResults
		
		if IsDefined(dateFrom) && IsNotError(dateFrom) && Length(dateFrom) > 0
			sqlStr+= " and dateSend >= '" + dateFrom +" 00:00:01'"
		end
		
		if IsDefined(dateTo) && IsNotError(dateTo) && Length(dateFrom) > 0
			sqlStr+= " and dateSend <= '" + dateTo + " 23:59:59'"
		end
		
		if isDefined(workID)
			if ( dbConnect.StartTrans() )
				dbResults = CAPI.Exec( LLConnect, sqlStr, workID) 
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
			retValue.errMsg = 'Error. No Such Argument (undefuned): workId ' +Str.String(workID)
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
