package KPOBRAVAEXTENSION::AdminRequestHandlers::Settings::save

public Object addUserToBravaUsers inherits KPOBRAVAEXTENSION::AdminRequestHandlers::AdminRequestHandler
	override	List fPrototype =\
		{\
			{ "userID", IntegerType, "userID", false }
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		boolean success = $KPOBRAVAEXTENSION.Utils.addBravaUser( prgCtx, r.userID )
		
		if( success )
			return .ok( ctxOut )
		else
			return .err( ctxOut, "Error! The user has not been added." )
		end
	end
end
