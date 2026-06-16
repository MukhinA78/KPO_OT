package KPOEDPM::LLRequestHandlers::SQ

public Object getSQDetails inherits KPOEDPM::LLRequestHandlers::LLRequestHandler

	override	List	fPrototype = { \
							{ "DocSQID", IntegerType, "DocSQID", TRUE, undefined }, \ 
							{ "DocSQAID", IntegerType, "DocSQAID", TRUE, undefined }, \ 
							{ "DocSQCOID", IntegerType, "DocSQCOID", TRUE, undefined }
									}
	
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx = .PrgSession()
		Assoc 		ret
		String 		sqlStr
		Dynamic 	status
		List		IDs = {}
		
		ret.ok = true
		
		sqlStr = "select DataID, ParentID, Name from DTreeCore where ParentID in %1 and Deleted = 0 and SubType = 144 and Ordering <> 0"
		
		if isFeature( request, "DocSQID" ) && isDefined( request.DocSQID ) && ( request.DocSQID != 0 )
			IDs = List.SetAdd( IDs, request.DocSQID )
		end
		if isFeature( request, "DocSQAID" ) && isDefined( request.DocSQAID ) && ( request.DocSQAID != 0 )
			IDs = List.SetAdd( IDs, request.DocSQAID )
		end
		if isFeature( request, "DocSQCOID" ) && isDefined( request.DocSQCOID ) && ( request.DocSQCOID != 0 )
			IDs = List.SetAdd( IDs, request.DocSQCOID )
		end
		
		sqlStr = Str.Format( sqlStr, Str.SQLString( IDs ) )
		
		status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
		if IsError(status)
			ret.ok = false
			ret.errMsg = 'SQL Error: ' + Error.ErrorToString( status ) 
		else
			ret.data = status
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
