package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object commentReject inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx		 = .PrgSession()
		Assoc		ret
		Dynamic		status
		
		ret.ok = true
		
		if IsFeature( request, 'id' )
			String sqlStr = 'update trans_recip_response set comment_accepted = 0 where id = :A1'
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, request.id)
			if IsError(status)
				ret.ok = false
				ret.errMsg = Str.Format( 'SQL ERROR: Could not change comment status [%1, :A1 = %2]', sqlStr, request.id )
			end
		else
			ret.ok = false
			ret.errMsg = 'There is no parameter "id" in request'
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
