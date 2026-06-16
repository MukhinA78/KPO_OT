package KPOFIN::RestAPIs2

public Object getInvoicesByVendorCode inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "getInvoicesByVendorCode"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = {@prototypes,
						{ 'VendorCode'		,StringType	, 'VendorCode'	, false }, \
						{ 'InvoiceDateYear'	,StringType	, 'InvoiceDateYear'	, false }, \
						{ 'userAcc'			,StringType,	'user account',	false } \
					}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		String requestGuid = GUID.ToString(GUID.CreateRandom())
		String inputParams = Str.Format("RequestGuid: %1, %2", requestGuid, .getInputParamsAsString(self))
		Object logger = $kpofin.Logger
		logger.logInfo("REST/getInvoicesByVendorCode:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid})
		
		Assoc res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !res.ok
			.result(self, res)
			logger.logError("REST/getInvoicesByVendorCode->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			return
		end
		
		prgCtx = res.data
		
		res = $KPOFIN.Utils.getInvoicesByVendorCode(prgCtx, self.fEnvelope.VendorCode, self.fEnvelope.InvoiceDateYear)
		if !res.ok
			.result(self, res)
			logger.logError("REST/getInvoicesByVendorCode->getInvoicesByVendorCode. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			return
		end
		
		.result(self, res)
		logger.logInfo("REST/getInvoicesByVendorCode:Finish. RequestGuid: %guid%, rows: %rows%", assoc{'guid':requestGuid, 'rows': length(res.data)})
		return
	end
end
