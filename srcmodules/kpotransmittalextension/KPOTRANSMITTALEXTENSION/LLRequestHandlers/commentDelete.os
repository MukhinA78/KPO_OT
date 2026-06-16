package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object commentDelete inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx		 = .PrgSession()
		Assoc		ret
		Dynamic		status
		DAPINODE	attachment
		
		ret.ok = true
		
		if IsFeature(request, 'id')	
			
			String sqlStr = 'select * from trans_recip_response where id = :A1'
			status = CAPI.Exec( prgCtx.fDBConnect.fConnection, sqlStr, request.id )
			if IsError(status)
				ret.ok = false
			end
			
			if ret.ok && Length(status) > 0 && IsDefined( status[1].attachment_id )
				attachment = DAPI.GetNodeByID( prgCtx.fDSession.fSession, status[1].attachment_id )
				if IsNotError(attachment)
					status = DAPI.DeleteNode(attachment)
				end
			end
			
			sqlStr = 'delete trans_recip_response where id = :A1'
			status = CAPI.Exec( prgCtx.fDBConnect.fConnection, sqlStr, request.id )
			if IsError( status )
				ret.ok = false
				ret.errMsg = Str.Format( 'SQL ERROR: Could not delete comment [%1, :A1 = %2]', sqlStr, request.id )
			end
		else
			ret.ok = false
			ret.errMsg = 'There is no parameter "id" in request'
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
