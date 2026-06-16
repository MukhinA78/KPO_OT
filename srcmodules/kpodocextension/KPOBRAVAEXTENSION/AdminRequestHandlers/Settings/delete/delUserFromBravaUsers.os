package KPOBRAVAEXTENSION::AdminRequestHandlers::Settings::delete

public Object delUserFromBravaUsers inherits KPOBRAVAEXTENSION::AdminRequestHandlers::AdminRequestHandler
	override	List fPrototype =\
		{\
			{ "userID", IntegerType, "userID", false }
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		boolean success = $KPOBRAVAEXTENSION.Utils.deleteBravaUser( prgCtx, r.userID )
		
		if( success )
			return .ok( ctxOut )
		else
			return .err( ctxOut, "Error! The user has not been deleted." )
		end
	end
end
