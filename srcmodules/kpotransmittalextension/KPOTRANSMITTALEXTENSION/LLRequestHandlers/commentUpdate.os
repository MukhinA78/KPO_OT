package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object commentUpdate inherits KPOTRANSMITTALEXTENSION::LLRequestHandler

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
		
		ret.ok = true
		
		if !IsFeature(request, 'id')
			ret.ok = false
			ret.errMsg = 'There is no parameter "id" in request'
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		
		if !IsFeature(request, 'reference')
			ret.ok = false
			ret.errMsg = 'There is no parameter "reference" in request'
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		
		if !IsFeature(request, 'response')
			ret.ok = false
			ret.errMsg = 'There is no parameter "response" in request'
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		
		if !IsFeature(request, 'REMOTE_HOST')
			ret.ok = false
			ret.errMsg = 'There is no parameter "REMOTE_HOST" in request'
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		
		if !IsFeature(request.prgCtx, 'fUserID')
			ret.ok = false
			ret.errMsg = 'There is no parameter "fUserID" in request'
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		
		Date current_date = Date.Now()
		
		string sqlCheck = "select top 1 [response], [reference] from [trans_recip_response_hist] where [comment_originator_id] = %1 order by comment_originator_id, receipt_time desc"
		sqlCheck = str.format( sqlCheck, request.prgCtx.fUserID )
		status = CAPI.Exec(
			prgCtx.fDBConnect.fConnection, 
			sqlCheck )
			
		if IsError(status)
			ret.ok = false
			ret.errMsg = Str.Format('SQL ERROR: Could not change comment status [%1]', sqlCheck )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
		end
		
		if!( length( status ) == 0 || ( length( status ) > 0 && (status[1].response != request.response || status[1].reference != request.reference)) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		
		String sqlStr =  "insert into trans_recip_response_hist  values (:A1, :A2, :A3, :A4, :A5, :A6)"
		
		status = CAPI.Exec(
			prgCtx.fDBConnect.fConnection, 
			sqlStr,
			request.id,
			request.response,
			request.REMOTE_HOST,
			request.reference,
			request.prgCtx.fUserID,
			current_date) 
		
		if IsError(status)
			ret.ok = false
			ret.errMsg = Str.Format('SQL ERROR: Could not change comment status [%1, :A1 = %2, :A2 = %3, :A3 = %4]', sqlStr, request.id)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) );
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end

end
