package DIGITALCATALOG::LLRequestHandler::Get

public object getUGDisciplines inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	List	fPrototype = { 
		{ 'type', IntegerType, 'type', true },
		{ 'ugID', IntegerType, 'ugID', true }
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \ 
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		res
		
		
		dynamic		xs = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
		if( !isFeature( xs, "reviewersGroupID") || isUndefined( xs.reviewersGroupID ) ||
			!isFeature( xs, "approversGroupID") || isUndefined( xs.approversGroupID )
		)
			return .err( ctxOut, "RH::getUGDisciplines[ getXLSXSettings ] Error: " + "Incorrect settings. Field 'reviewersGroupID/approversGroupID' not filled." )
		end
		String		sqlStr
		r.query = (  r.query ) ?  r.query : ''
		sqlStr = "with t as ( "
		sqlStr += "select k.ID [id], ISNULL(LastName,'') + ' ' + ISNULL(FirstName,'') + ' (' +ISNULL(Name,'') + ')' [name], Type from KUAF k " + 
			"inner join KUAFChildren c on c.ChildID = k.ID and c.ID in ( %1, %2 ) "
		sqlStr += ") "
		sqlStr += "select * from t where upper(t.name) like upper('%%" + r.query + "%%');"
		sqlStr = str.format( sqlStr, xs.reviewersGroupID, xs.approversGroupID )
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			
			return .err( ctxOut, "RH::getUGDisciplines[ Execute ] Error: " + res.errMsg )
		end
		
		return .ok( ctxOut, res.data )
	end
end
