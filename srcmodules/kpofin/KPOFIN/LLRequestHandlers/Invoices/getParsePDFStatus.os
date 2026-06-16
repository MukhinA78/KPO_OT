package KPOFIN::LLRequestHandlers::Invoices

public Object getParsePDFStatus inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "sessionID", StringType, "sessionID", false } \
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		Dynamic res

		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "status":Undefined, "stop":false}
			
		res = $KPOFIN.Utils.getParsePDFInvoices(prgCtx, r.sessionID)
		
		if !res.ok
			$SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		
		Assoc data = res.data
		
		//error
		if data.status < 0
			retVal.ok = false
			retVal.errMsg = data.statusText
			retVal.stop = true
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		//success
		if data.status > 0
			retVal.ok = true
			retVal.status = data.statusText
			retVal.stop = true
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		if IsDefined(data.parsedDate)
			//all documents parsed, but not processed to compound
			retVal.ok = true
			retVal.status = data.statusText
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		else		
			//documents still parsing and uploading to cs
			res = .getChildsCountFromGUIDFolder(prgCtx, r.sessionID)
			if !res.ok
				$SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
			end 
			
			retVal.ok = true
			retVal.status = res.statusText
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
	end 
	
	
	function assoc getChildsCountFromGUIDFolder(Object prgCtx, String sessionID)
		
		Assoc retVal = Assoc{"ok":true, "errMsg":Undefined}
		String stmt = Str.Format("select count(*) as countN from DTreeCore dt " +
			" inner join DTreeCore dtp on dtp.DataID = dt.ParentID " +
			" where dtp.Name = '%1' and dtp.SubType = 0 and dt.Deleted = 0 and dt.SubType = 144", Str.Upper(sessionID))
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false)
		if !res.ok
			return res
		end
		
		if length(res.data) == 0
			return assoc{"ok":false, "errMsg": Str.Format("Unknown status for session %1", sessionID)}
		end
				
		retVal.statusText = Str.Format("Uploading files... %1", res.data[1].countN)
		return retVal
	end
end
