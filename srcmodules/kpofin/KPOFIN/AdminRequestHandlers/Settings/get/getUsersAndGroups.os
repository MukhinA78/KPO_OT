package KPOFIN::AdminRequestHandlers::Settings::get

public object getUsersAndGroups inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	override 	List fPrototype = \
		{ \
			{ "query",StringType, "search query", true, Undefined }
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		ret
		
		string		query = ( r.query )?r.query:""
		ret = $KPOFIN.Utils.getTopUsersAndGroups( prgCtx, query, 10 ) 
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end