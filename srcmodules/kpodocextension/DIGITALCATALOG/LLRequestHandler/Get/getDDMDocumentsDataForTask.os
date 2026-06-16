package DIGITALCATALOG::LLRequestHandler::Get

public Object getDDMDocumentsDataForTask inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "workID", IntegerType, "workID", false }, \
				{ "subWorkID", IntegerType, "subWorkID", false }, \
				{ "taskID", IntegerType, "taskID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object	prgCtx = .PrgSession()
		assoc	res = $DIGITALCATALOG.DDMUtils.getDDMDocumentsDataByTask( prgCtx, r.workID, r.subWorkID, r.taskID )
		
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::getDDMDocumentsDataForTask[ execute $DIGITALCATALOG.DDMUtils.getDDMDocumentsDataByTask ] Error: ( %1 )", res.errMsg ) )
		end
		
		dynamic d
		integer ddmid = res.data[ 1 ].DDMID.value
		assoc	dis, disciplinesRes = $DIGITALCATALOG.DDMUtils.getDisciplineUsersForDDM( prgCtx, ddmid )
		
		for d in disciplinesRes.data
			
			if( !dis.( d.disciplineID ) ) 
				dis.( d.disciplineID ) = assoc{}
			end
			dis.( d.disciplineID ).( d.userID ) = d
		end
		
		return .ok( ctxOut, assoc{ "documents" : res.data, "disciplines" : dis } )
	end
end