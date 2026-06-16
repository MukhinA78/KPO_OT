package KPOWFEXTENTION::RequestHandlers

public object getPacketsSummaryRemarks inherits KPOWFEXTENTION::RequestHandlers::RequestHandler

	public		String	data
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'summaryRemarks.html'
	override	List	fPrototype = { { 'workID', integerType, 'workID', FALSE } }
	public		String	resLine
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			Integer		workID = request.workID
			String 		resLine, data
				
			Object			prgCtx	= .PrgSession()
			Object			dbConnect	=	prgCtx.fDbConnect
			CAPICONNECT		LLConnect	=	dbConnect.fConnection
			Dynamic			dbResults
			
			String			sqlStr = "select files.[ID] as id, files.[fileName] as fileName, (LastName + SPACE(1) + FirstName) as userName,"+\
										"files.[comment] as remark, files.[commentDate] as remarkDate "+\
										"from [PMEDocs_pakage_comments_files] as files "+\
										"join [PMEDocs_pakage_comments_title] as title on files.titleId = title.ID "+\
										"left join KUAF as users on files.[userId] = users.ID "+\
										"where title.workId = :A1 "	
			
			if isDefined(workID)
				if ( dbConnect.StartTrans() )
					dbResults = CAPI.Exec( LLConnect, sqlStr, workID)
					dbConnect.EndTrans( IsNotError( dbResults ) )
				end
			
				if( IsNotError( dbResults )&& Length(dbResults) > 0 )
					data = Web.ToJSON(dbResults)
				elseif (Length(dbResults) == 0)
					resLine = [KPOWFEXTENTION.resLine_noRemarks]
				else
					resLine = [KPOWFEXTENTION.resLine_dbError]
				end
			else
				resLine = [KPOWFEXTENTION.resLine_dbError]
			end
			.data = data
			.resLine = resLine
			
			return Undefined
		end
end
