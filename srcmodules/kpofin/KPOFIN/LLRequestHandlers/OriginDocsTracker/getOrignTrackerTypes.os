package KPOFIN::LLRequestHandlers::OriginDocsTracker

public object getOrignTrackerTypes inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{ "query",StringType, "search query", true, Undefined }
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		ret
		
		string		query = ( r.query )?r.query:""
		ret = $Kpofin.Utils.getOrignTrackerTypes( prgCtx, query, 20 )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
