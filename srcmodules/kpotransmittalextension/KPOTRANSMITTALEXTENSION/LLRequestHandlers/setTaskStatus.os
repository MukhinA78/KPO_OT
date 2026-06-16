package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object setTaskStatus inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx		 = .PrgSession()
		Assoc		ret
		Dynamic		status
		
		ret.ok = true
		
		if !IsFeature( request, 'status' )
			ret.ok = false
			ret.errMsg = 'There is no parameter "ststus" in request'
		end
		
		if !IsFeature( request, 'id' )
			ret.ok = false
			ret.errMsg = 'There is no parameter "id" in request'
		end
		
		if ret.ok
			String sqlStr = 'update DTreeCore set Status = :A1 where DataID = :A2'
			status = CAPI.Exec( prgCtx.fDBConnect.fConnection, sqlStr, request.status, request.id )
			if IsError(status)
				ret.ok = false
				ret.errMsg = Str.Format('SQL ERROR: Could not change comment status [%1, :A1 = %2, :A2 = %3]', sqlStr, request.ststus, request.id)
			end
		end
		
		if ret.ok && request.status == '1'
			String sqlStr = 'update DTreeCore set DateStarted = GETDATE() where DataID = :A1'
			status = CAPI.Exec( prgCtx.fDBConnect.fConnection, sqlStr, request.id )
			if IsError(status)
				ret.ok = false
				ret.errMsg = Str.Format( 'SQL ERROR: Could not change task Start Date [%1, :A1 = %2]', sqlStr, request.id )
			end
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end