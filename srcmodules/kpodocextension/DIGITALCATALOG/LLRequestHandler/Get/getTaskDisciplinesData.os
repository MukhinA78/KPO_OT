package DIGITALCATALOG::LLRequestHandler::Get

public Object getTaskDisciplinesData inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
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
		assoc	res = $DIGITALCATALOG.DDMUtils.getTaskDisciplinesData( prgCtx, r.workID, r.subWorkID, r.taskID )
		
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::getDDMDocumentsDataForTask[ execute $DIGITALCATALOG.DDMUtils.getDDMDocumentsDataByTask ] Error: ( %1 )", res.errMsg ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end