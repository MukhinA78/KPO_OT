package PAWDATTRIBUTES::RestAPIs2::pawdattributes

public object GetSearchLinkedObjects inherits PAWDATTRIBUTES::RestAPIs2::pawdattributes::pawdattributes
	
	override	String	fAction = "GetSearchLinkedObjects"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'objID', IntegerType, 'Object id', true, 0 },
						{ 'parentID', IntegerType, 'if objID is 0', true, 0 },
						{ 'nickname', StringType,  'if nickname is undefined', true, '' },
						{ 'parentClassifications', IntegerType,  'if objID is undefined', true, undefined },
						{ 'withVersions', IntegerType, 'if withVersions is 0', true, 0 },
						{ 'documentname', StringType,  'if documentname is undefined', true, '' },
						{ 'data', StringType,  'value', true, undefined }
					 }
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		Boolean		ok = true
		ObjRef		prgCtx = self.fPrgCtx
		Dynamic		apiError
		String		errMsg
		Assoc		data, envelope	= this.fEnvelope
		
		assoc	ret = $PAWDATTRIBUTES.Utils.getSearchLinkedObjects(
			prgCtx,
			envelope.objID,
			envelope.parentID,
			envelope.parentClassifications,
			envelope.nickname,
			envelope.documentname,
			envelope.withVersions,
			envelope.data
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