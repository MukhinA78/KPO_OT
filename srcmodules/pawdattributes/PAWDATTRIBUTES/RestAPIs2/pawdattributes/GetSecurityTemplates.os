package PAWDATTRIBUTES::RestAPIs2::pawdattributes

public object GetSecurityTemplates inherits PAWDATTRIBUTES::RestAPIs2::pawdattributes::pawdattributes
	
	override	String	fAction = "GetSecurityTemplates"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'query', StringType, 'Search Query', TRUE, undefined },
						{ 'limit', IntegerType, 'Number of search results to return', TRUE, 10 }
					}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		Assoc		data
		Boolean		ok = true
		ObjRef		prgCtx = self.fPrgCtx
		Dynamic		apiError
		String		errMsg
		Assoc		envelope	= this.fEnvelope
		assoc	ret = $PAWDATTRIBUTES.Utils.getSecurityTemplates(
			prgCtx,
			envelope.query,
			envelope.limit
		)
		
		ok = true
		errMsg = ""
		
		if( ret.ok )
			data = assoc{"ok":true, "errMsg":"", "data": ret }
		else
			data = assoc{"ok":true, "errMsg":"", "data": assoc{ "data":{} } }
		end
		
		ok = data.ok
		errMsg = data.errMsg
		
		if ( ok )
			self.fResult = data.data
			self.fStatusCode = 200
		else
			self.SetError( errMsg, Undefined, 400, apiError )
			self.fStatusCode = 400
		end
	end
end