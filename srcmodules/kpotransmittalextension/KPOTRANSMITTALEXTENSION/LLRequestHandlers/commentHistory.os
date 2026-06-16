package KPOTRANSMITTALEXTENSION::LLRequestHandlers
public object commentHistory inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	/*
		* This is the method subclasses implement to provide their functionality.
		*
		* @param {Dynamic} ctxIn
		* @param {Dynamic} ctxOut
		* @param {Record} request
		*
		* @return {Dynamic} Undefined
		*/
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		Object		prgCtx		 = .PrgSession()
		Assoc		ret
		Dynamic		status
		DAPINODE	attachment
		
		ret.ok = true
		
		if IsFeature(request, 'id')&& isFeature(request, 'transId') 	
			
			String sqlStr = " SELECT trr.response , FORMAT(trr.receipt_time, 'dd/MM/yyyy HH:mm') as receipt_time, CONCAT(k.FirstName, ' ', k.LastName ) as name, trr.reference " + \
					" FROM trans_recip_response trr " + \
					" LEFT JOIN KUAF k ON k.ID = trr.comments_originator_id " + \
					" WHERE trr.trans_id=:A1 AND trr.id=:A2 " + \
					" UNION ALL " + \
					" SELECT trrh.response, FORMAT(trrh.receipt_time, 'dd/MM/yyyy HH:mm') as receipt_time, CONCAT(k.FirstName, ' ', k.LastName ) as name, trrh.reference " + \
					" FROM trans_recip_response_hist trrh " + \
					" LEFT JOIN KUAF k ON k.ID = trrh.comment_originator_id " + \
					" WHERE  trrh.id=:A3 " + \
					" order by (receipt_time) DESC"
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, request.transId, request.id, request.id) 
			if IsError(status)
				ret.ok = false
			end
			
		
					
			/*sqlStr = 'delete trans_recip_response where id = :A1'
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, request.id) 
			if IsError(status)
				ret.ok = false
				ret.errMsg = Str.Format('SQL ERROR: Could not delete comment [%1, :A1 = %2]', sqlStr, request.id)
			end*/
		else
			ret.ok = false
			ret.errMsg = 'There is no parameter "id" and "transId" in request'
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( status ) );
	end
end
