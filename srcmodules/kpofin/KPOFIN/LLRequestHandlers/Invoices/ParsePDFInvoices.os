package KPOFIN::LLRequestHandlers::Invoices

public Object ParsePDFInvoices inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "dataID", IntegerType, "dataID", true }, \
				{ "rootID", IntegerType, "root folder ID", true }, \
				{ 'testMode', BooleanType, 'test mode without create compounds', true, false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		Assoc retVal = assoc{"ok" : true }
		
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, r.dataID )
		if( isError( node ) )
			retVal = assoc{ "ok":false, "errMsg" : "Incorrect node ID = " + str.string( r.dataID ) }
			$SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		dynamic sessionID = node.pGUID
		
		// create folder for return result
		Dynamic res = $KPOFIN.Utils.createFolder( prgCtx, Str.Format("%1", sessionID), r.rootID, true )
		if ( !res.ok  ) 
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		
		Dapinode parentFolder = res.node
		string delSql = "delete from [SAPDM_DOC_TEMP_AUX] where [Guid] = N'%1'"
		delSql = str.format( delSql, sessionID )
		assoc sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, delSql, true )
		
		string insSql = "insert into [SAPDM_DOC_TEMP_AUX ] ( Guid, Data, CreateDate, Processed, Extension ) " + 
						"values( :A1, convert(binary,:A2,0), GETDATE(), :A3, :A4 )"
		
		sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, insSql, true, {sessionID, "", 0, "pdf"} )
		if ( !sqlRes.ok  ) 
			retVal = assoc{"ok":false, "errMsg":"SQL error SAPDM_DOC_TEMP_AUX"}
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		
		res = $KPOFIN.Utils.getParsePDFInvoices(prgCtx, Str.Format("%1", sessionID))
		if ( !res.ok && Str.LocateI(res.errMsg, "Unknown status") > 0 )
			//empty, insert
			res = $KPOFIN.Utils.InsertParsePDFInvoices(prgCtx, Str.Format("%1", sessionID), r.dataID)
			if ( !res.ok  ) 
				retVal = assoc{"ok":false, "errMsg":"SQL error KPO_FIN_ParsePDFInvoces"}
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
			end
		elseif res.ok
			// not empty, update
			Assoc updateInfo = Assoc{"status":0, "statusText":"Processing...", "parsedDate": Undefined, "completeDate": Undefined, \
																		"dataIDs":Undefined, "sessionID": Str.Format("%1", sessionID)}
			res = $KPOFIN.Utils.UpdateParsePDFInvoices(prgCtx, updateInfo)
			if (!res.ok)
				
				retVal = assoc{"ok":false, "errMsg":"SQL error KPO_FIN_ParsePDFInvoces"}
				return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(retVal))
			end
		else
			//real error
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(res))
		end
		
		prgCtx.fDBConnect.EndTrans(true)
		
		dynamic fcApprovalSettings = $Kpofin.Utils.getFCApprovalSettings(prgCtx)
		assoc urlParts = $KPOFIN.Utils.parseURL(fcApprovalSettings.splitParsePdfServiceURL)
		String url = "%1?sessionID=%2&dataID=%3&parentID=%4"
		
		if IsFeature(r, "testMode") && r.testMode
			url += "&testMode=true"
		end
		
		url = str.format( url, urlParts.actionPart, sessionID, r.dataID, parentFolder.pID )
		//String response = $SAPDMUTILS.HttpUtils.HttpRequest( serverName , url, 80 )
		
		res = $KPOINTEGRATIONS.WebUtils.Request(urlParts.protocol, urlParts.serverName, Undefined, url , "GET")
		
		if !res.ok
			retVal = assoc{"ok":false, "errMsg":res.errMsg}
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(retVal))
		end
		
		if !((res.data.code == 200 && res.data.codeDescr == 'OK') || 
			(res.data.code == 'OK' && res.data.codeDescr == 200))
			
			retVal = assoc{"ok":false, "errMsg":Str.Format("%1 %2: %3", res.data.code, res.data.codeDescr, res.data.body)}
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		Assoc bodyRes = Web.FromJson(res.data.body)
		retVal.ok = bodyRes.Ok
		retVal.errMsg = bodyRes.ErrorMessage
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
	end
end
