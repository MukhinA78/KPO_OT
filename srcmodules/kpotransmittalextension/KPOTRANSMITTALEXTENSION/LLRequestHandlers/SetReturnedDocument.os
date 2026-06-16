package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object SetReturnedDocument inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx		 = .PrgSession()
		Assoc  		retval, findRes, updateRes 
		String 		sqlStr
		Integer		isreturned
		String		errorMsg = " func: kpotransext.SetReturnedDocument  Please contact your system administrator"
		retval.ok = false
		
		if(request.isreturned == 'true')
			isreturned = 1
		else
			isreturned = 0		
		end
		
		sqlStr = Str.Format("select * from KPO_EDPM_DCCReturnedDocuments dr where dr.transId = %1 and dr.docid = %2",
																						request.transid, request.docid)
		findRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		if findRes.ok && Length(findRes.data)>0 
	
			sqlStr = Str.Format("update KPO_EDPM_DCCReturnedDocuments set isreturned = %1  where transId = %2 and docid = %3",
																			isreturned, request.transid, request.docid)
		elseif findRes.ok && Length(findRes.data) == 0 
			
			sqlStr = Str.Format("insert into KPO_EDPM_DCCReturnedDocuments values (%1, %2, %3)",
													request.transid, request.docid, isreturned)
		elseif !(findRes.ok)
			
			retval.errMsg = findRes.errMsg + errorMsg
		end

		updateRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if (updateRes.ok)
			retval.ok = true
		else
			retval.errMsg = updateRes.errMsg + errorMsg
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( retval ) )
	end
end
