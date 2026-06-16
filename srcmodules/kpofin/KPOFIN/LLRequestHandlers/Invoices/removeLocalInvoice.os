package KPOFIN::LLRequestHandlers::Invoices

public object removeLocalInvoice inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	
	override	Boolean	fEnabled = true
	
	override	List fPrototype =\
	{\
		{ "invNodeID", IntegerType, "invNodeID", false }, \
		{ "xmlNodeID", IntegerType, "xmlNodeID", false }, \
		{ "sessionID", StringType, "sessionID", false }, \
		{ "regNum", StringType, "regNum", false } \
	}
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )

		Object		prgCtx = .PrgSession()
		DAPINODE	invNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, r.invNodeID),
					xmlNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, r.xmlNodeID)
		dynamic		invLLNode,xmlLLNode
		boolean		xmlNodeError = true, invNodeError = true
		if( isNotError( invNode ) )
			invNodeError = false
			invLLNode = $LLIAPI.LLNodeSubsystem.GetItem( invNode.pSubType )
		end
		if( isNotError( xmlNode ) )
			xmlNodeError = false
			xmlLLNode = $LLIAPI.LLNodeSubsystem.GetItem( xmlNode.pSubType )
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		assoc res
		
		if( !xmlNodeError )
			if( !isError( invNode ) )
				res = invLLNode.NodeDelete( invNode )
				if ( !res.ok )
					CAPI.EndTransaction( con, CAPI.rollback )
					return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok":false, "errMsg": res.errMsg} ) )
				end
			end
		end
		
		if( !invNodeError )
			if( !isError( xmlNode ) )
				res = xmlLLNode.NodeDelete( xmlNode )
				if ( !res.ok )
					CAPI.EndTransaction( con, CAPI.rollback )
					return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok":false, "errMsg": res.errMsg} ) )
				end
			end
		end
		
		string sqlStr = "delete from [KPO_FIN_InvoiceAndXml] where [registrationNumber]=N'%1' and [sessionID] = '%2'"
		sqlStr = str.format( sqlStr, r.regNum, r.sessionID )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if ( !res.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok":false, "errMsg": res.errMsg} ) )
		end
			
		CAPI.EndTransaction( con, CAPI.COMMIT )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok":true, "errMsg": ""} ) )
		
	end
end
