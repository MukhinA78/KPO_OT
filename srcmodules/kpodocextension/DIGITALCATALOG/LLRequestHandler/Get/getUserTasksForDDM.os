package DIGITALCATALOG::LLRequestHandler::Get

public Object getUserTasksForDDM inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = { 
		{ 'ddmID', IntegerType, 'ddmID', false }
	}
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		list		mapIDs
		integer		userID = prgCtx.fUserID
		
		dynamic res = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
		
		if( !isDefined( res ) || !isNotError( res ) )
			
			return .err( ctxOut, str.format( "RH::getUserTasksForDDM[ execute $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings ] Error: ( %1 )", res.errMsg ) )
		end
		
		mapIDs = { res.DDMFillingWFMapID, res.DDMFillingControllerWFMapID }
		res = $DIGITALCATALOG.WFUtils.getUserTasksForDDM( prgCtx, mapIDs, r.ddmID, userID )
		
		if( !res.ok )
			
			return .err( ctxOut, str.format( "RH::getUserTasksForDDM[ execute $DIGITALCATALOG.WFUtils.getUserTasksForDDM ] Error: ( %1 )", res.errMsg ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end