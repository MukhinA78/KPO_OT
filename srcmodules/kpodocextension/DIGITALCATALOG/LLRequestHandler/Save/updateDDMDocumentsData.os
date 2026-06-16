package DIGITALCATALOG::LLRequestHandler::Save

public Object updateDDMDocumentsData inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	List fPrototype =\
		{\
			{ "ddmID", IntegerType, "ddmID", false }, \
			{ "documents", StringType, "documents", false } \
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object	prgCtx = .PrgSession()
		assoc	res
		dynamic	rec, documentsData = Web.FromJSON( r.documents )
		string	message
		
		for rec in documentsData.rows
			string sqlStr = "select Locked from [KPO_EDPM_DDMDocumentsList] where ID=%1"
			sqlStr = str.format( sqlStr, rec.ID )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok || length( res.data ) == 0 || ( length( res.data ) > 0 && res.data[ 1 ].Locked ) )
				message = "Some values ​​is blocked for change."
				continue
			end
			res = $DIGITALCATALOG.DDMUtils.updateDDMDocument( prgCtx, rec )
			if( !res.ok )
				message = "Some values ​​could not be updated. Perhaps data is not unique."
				continue
			end
		end
		return .ok( ctxOut, message )
	end
end
