package KPOINTEGRATIONS::LLRequestHandlers

public object JOCRedirect inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#

	override	Boolean	fEnabled = true

	override	Dynamic	fPrototype = {\
					{ "key", StringType, "Key for search redirect URl in cache", TRUE, Undefined },\
					{ "parentID", IntegerType, "ParentID", TRUE, Undefined}\
				}

	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )

		//Object		prgCtx		 = .PrgSession()
		String defaultLocation = "/otcs/llisapi.dll?func=llworkspace"
		
		String location = Undefined
		
		location = $KPOINTEGRATIONS.Utils.fCacheForJocRedirect.(.fArgs.key)
		if IsDefined(location)
			Assoc.Delete($KPOINTEGRATIONS.Utils.fCacheForJocRedirect, .fArgs.key)
		else
			location = "/otcs/llisapi.dll?func=ll&objId=" + Str.String(.fArgs.parentID) + "&objAction=browse&viewType=1"
		end
		
		if IsUndefined(location)
			location = defaultLocation
		end
		.fLocation = location
		
		if IsFeature(request, "clearAll")
			$KPOINTEGRATIONS.Utils.fCacheForJocRedirect = Assoc{}
		end
		
		return Undefined
	end


end

