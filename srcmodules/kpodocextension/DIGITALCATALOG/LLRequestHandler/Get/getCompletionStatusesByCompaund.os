package DIGITALCATALOG::LLRequestHandler::Get

public Object getCompletionStatusesByCompaund inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "compaundID", IntegerType, "compaundID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		assoc data = $DIGITALCATALOG.CompletionUtils.getStatus( prgCtx, r.compaundID )
		if( !data.ok )
			return .err( ctxOut, "RH::getCompletionStatusesByCompaund[ getStatus ] Error: " + data.errMsg )
		end
		integer i = 1
		assoc res
		for( i = 1; i <= length( data.data ); i+=1 )
			if( !isFeature( res, data.data[ i ].StatusID ) )
				res.( data.data[ i ].StatusID ) =  data.data[ i ]
			end
		end
		return .ok( ctxOut, res )
	end
end
