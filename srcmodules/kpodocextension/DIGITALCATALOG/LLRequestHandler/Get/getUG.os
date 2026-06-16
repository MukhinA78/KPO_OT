package DIGITALCATALOG::LLRequestHandler::Get

public object getUG inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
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
		
		String		sqlStr
		if( r.ugID )
			sqlStr = "select ID [id], case when Type = 1 then Name when Type = 0 then ISNULL(LastName,'') + ' ' + ISNULL(FirstName,'') + ' (' +ISNULL(Name,'') + ')' end [name], Type from KUAF where ID = %1 and Deleted = 0 "
			sqlStr = str.format( sqlStr, r.ugID )
		else
			if( r.type == 0 ) 
				sqlStr =  " select top 20 * from ( "
				sqlStr += " select ID [id], ISNULL(LastName,'') + ' ' + ISNULL(FirstName,'') + ' (' +ISNULL(Name,'') + ')'  [name], Type from KUAF where Type = 0 and Deleted = 0 "
				sqlStr += " ) q WHERE upper([name]) like upper('%" + r.query + "%')"
			elseif( r.type == 1 )
				sqlStr =  " select top 20 * from ( "
				sqlStr += " select ID [id], Name, Type [name] from KUAF where Type = 1 and Deleted = 0 "
				sqlStr += " ) q WHERE upper(q.[Name]) like upper('%" + r.query + "%')"
			elseif( r.type == 2 )
				sqlStr =  " select top 20 * from ( "
				sqlStr += " select ID [id], Name, Type [name] from KUAF where Deleted = 0 "
				sqlStr += " ) q WHERE upper(q.[Name]) like upper('%" + r.query + "%')" 
			end
		end
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			
			return .err( ctxOut, "RH::getUG[ Execute ] Error: " + res.errMsg )
		end
		return .ok( ctxOut, res.data )
	end
end
