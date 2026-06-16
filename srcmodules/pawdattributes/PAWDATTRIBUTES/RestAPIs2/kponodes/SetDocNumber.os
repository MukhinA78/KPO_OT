package PAWDATTRIBUTES::RestAPIs2::kponodes

public object SetDocNumber inherits PAWDATTRIBUTES::RestAPIs2::kponodes::kponodes

	override	String	fAction = "SetDocNumber"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'objID', IntegerType, 'Object id', true, undefined },
						{ 'parentID', IntegerType, 'if objID is undefined', true, undefined },
						{ 'cacheID', IntegerType,  'if objID is undefined', true, undefined },
						{ 'value', StringType,  'value', true, undefined }
					 }
		return prototypes
	end
	
	
	override function void SubclassExecute( ObjRef self )

		assoc		data
		boolean		ok = true
		ObjRef		prgCtx = self.fPrgCtx
		Dynamic		apiError
		string		errMsg
		
		assoc		envelope	= this.fEnvelope
		assoc 		isUinque = $pawdattributes.AttrPrivateUtils.checkUnique( prgCtx, envelope.objID, envelope.parentID, envelope.value ) 
		
		ok = isUinque.ok
		errMsg = isUinque.errMsg
		
		if( ok )
			data = $pawdattributes.AttrPrivateUtils.setRegValueToDB( prgCtx, envelope.objID, envelope.parentID, envelope.cacheID, envelope.value )
		end
		
		ok = data.ok
		errMsg = data.errMsg
		
		if ( ok )
			self.fResult = data
			self.fStatusCode = 200
		else
			self.SetError( errMsg, Undefined, 400, apiError )
			self.fStatusCode = 400
		end
	end
end
