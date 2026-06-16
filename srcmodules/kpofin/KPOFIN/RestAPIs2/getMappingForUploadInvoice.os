package KPOFIN::RestAPIs2

public Object getMappingForUploadInvoice inherits KPOFIN::RestAPIs2::FinRestAPIs2
	override 	String	fAction = "getMappingForUploadInvoice"
	
	override	function void SubclassExecute( ObjRef self )
			
		objRef	prgCtx = self.fPrgCtx
		assoc retVal = Assoc{ "ok" : true, "errMsg":Undefined, "data" : Undefined }
		Assoc	BTPIntegrationSettings = $KPOFIN.Utils.getBTPIntegrationSettings( prgCtx )
		Dynamic attrsMapping = Web.FromJson(BTPIntegrationSettings.attrsMapping)
		if isUndefined(attrsMapping) or Type(attrsMapping) != ListType
			retVal.errMsg = 'Incorrect attributes mapping setup'
			$kpofin.Logger.logError("REST/getMappingForUploadInvoice->attrsMapping. %message%.", assoc{'message': retVal.errMsg}) 
			.result( self, retVal )
			return
		end
		retVal.data = attrsMapping
		.result( self, retVal )
		return
	end
	
	
end
