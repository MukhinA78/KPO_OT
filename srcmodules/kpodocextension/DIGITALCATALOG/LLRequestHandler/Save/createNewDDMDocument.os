package DIGITALCATALOG::LLRequestHandler::Save

public Object createNewDDMDocument inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	List fPrototype =\
		{\
			{ "ddmID", IntegerType, "ddmID", false }, \
			{ "document", StringType, "document", false }, \
			{ "projectName", StringType, "projectName", false }, \
			{ "tableName", StringType, "tableName", false }, \
			{ "refTableName", StringType, "refTableName", false } \
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object	prgCtx = .PrgSession()
		dynamic	rec = Web.FromJSON( r.document )
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		assoc res = $DIGITALCATALOG.DDMUtils.createNewDDMDocument( prgCtx, r.ddmID, rec.rows[ 1 ] )
		if( res.ok )
			string projectName = r.projectName
			dynamic xs = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
			string sqlStr
			sqlStr = "insert into %1( %2, %3 ) values( ( select Attr_RecordID from %6 where %2 = N'%4' ), N'%5' )"
			sqlStr = str.format( sqlStr,
				r.tableName,
				xs.dependency.ProjectNameField,
				xs.dependency.PONumField,
				projectName,
				rec.rows[1].ContractorDocNum,
				r.refTableName
			)
			
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return .err( ctxOut, res.errMsg )
			end
			CAPI.EndTransaction( con, CAPI.COMMIT )
			return .ok( ctxOut )
		else
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( ctxOut, res.errMsg )
		end
	end
end
