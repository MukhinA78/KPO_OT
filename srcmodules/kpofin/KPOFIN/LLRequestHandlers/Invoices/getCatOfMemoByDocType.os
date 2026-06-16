package KPOFIN::LLRequestHandlers::Invoices

public object getCatOfMemoByDocType inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "docType", IntegerType, "docType", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		Dynamic		res
		
		string sqlStr = "select Attr_RecordID ID, Attr_MemoCategory [Category] from KPO_FIN_CategoriesOfMemo " + \
						"where Attr_MemoType = (select Attr_MemoType from KPO_FIN_Memo_Types where Attr_RecordID = %1)"
		sqlStr = str.format( sqlStr, r.docType )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
	
end
