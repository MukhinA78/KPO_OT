package PAWDATTRIBUTES::RestAPIs2::pawdattributes

public object GetSAPRequestValue inherits PAWDATTRIBUTES::RestAPIs2::pawdattributes::pawdattributes
	
	override	String	fAction = "GetSAPRequestValue"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'RFCInputAttributeValue', StringType, 'RFCInputAttributeValue', true, 0 },
						{ 'RFCInputCategoryValue', StringType, 'RFCInputCategoryValue', true, 0 },
						{ 'SAPSystemID', StringType, 'SAPSystemID', true, 0 },
						{ 'RFCName', StringType, 'RFCName', true, 0 },
						{ 'objID', StringType, 'Object id', true, 0 },
						{ 'RFCOutputData', StringType, 'RFCOutputData', true, 0 },
						{ 'RFCInputParam', StringType, 'RFCInputParam', true, 0 },
						{ 'parentID', StringType, 'parentID', true, 0 }
					 }
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		Boolean		ok = true
		ObjRef		prgCtx = self.fPrgCtx
		Dynamic		apiError
		String		errMsg = ""
		Assoc		envelope	= this.fEnvelope
		
		assoc		ret = $PAWDATTRIBUTES.Utils.getValueForSAPAttr( prgCtx, envelope )
		
		ok = ret.ok
		errMsg = ret.errMsg 
		
		if ( ok )
			self.fResult = ret.data
			self.fStatusCode = 200
		else
			self.SetError( errMsg, Undefined, 400, apiError )
			self.fStatusCode = 400
		end
	end
end