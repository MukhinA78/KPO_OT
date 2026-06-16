package KPOHR::AdminRequestHandlers::Settings::Get

public object getUsersAndGroups inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override 	List fPrototype =\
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
		ret = $KPOHR.Utils.getTopUsersAndGroups( prgCtx, query, 7 )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
