package PAWDATTRIBUTES::RestAPIs2::pawdattributes

public object GetSAPTableData inherits PAWDATTRIBUTES::RestAPIs2::pawdattributes::pawdattributes

	override	String	fAction = "GetSAPTableData"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'SAPSystemID', StringType, 'SAPSystemID', FALSE },
						{ 'RFCName', StringType, 'RFCName', FALSE },
						{ 'RFCOutputParam', StringType, 'RFCOutputParam', FALSE },
						{ 'RFCInputParam', StringType, 'RFCInputParam', FALSE },  
						{ 'RFCInputAttributeValue', IntegerType, 'RFCInputAttributeValue', FALSE },
						{ 'RFCInputCategoryValue', IntegerType, 'RFCInputCategoryValue', FALSE },
						{ 'objID', IntegerType, 'objID', FALSE },
						{ 'locationCurrentObj', BooleanType, 'locationCurrentObj', FALSE },
						{ 'LinkAttrInCurCat', BooleanType, 'LinkAttrInCurCat', FALSE },
						{ 'cacheID', IntegerType, 'cacheID', FALSE }
					 }
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		ObjRef		prgCtx = self.fPrgCtx
		Dynamic		apiError
		String		errMsg = ""
		Assoc		envelope	= this.fEnvelope
		assoc ret = $PAWDATTRIBUTES.Utils.getSAPTableData( prgCtx, envelope, false )
		
		if ( true )
			self.fResult = ret//ret.data
			self.fStatusCode = 200
		else
			self.SetError( errMsg, Undefined, 400, apiError )
			self.fStatusCode = 400
		end
	end
end