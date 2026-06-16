package KPOFIN::RestAPIs2

public Object checkOffset inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "checkOffset"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{ 'PostingYear',	StringType,	'PostingYear',	false },
			{ 'FI',				StringType,	'FI',			false },
			{ 'userAcc',		StringType,	'user account',	true }
		}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		Object logger = $kpofin.Logger
		objRef	prgCtx = self.fPrgCtx
		//Object		prgCtx = .PrgSession()
		Assoc retVal = Assoc{"ok":true, "status":Undefined}
		String requestGuid = GUID.ToString(GUID.CreateRandom())
		String inputParams = Str.Format("RequestGuid: %1, %2", requestGuid, .getInputParamsAsString(self))
		logger.logInfo("REST/checkOffset:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid})
	
		Assoc res = $KPOFIN.Utils.getInvoiceByYearAndFI(prgCtx, self.fEnvelope.PostingYear, self.fEnvelope.FI, 144)
		if !res.ok
			retVal = res
			logger.logError("REST/checkOffset->getInvoiceByYearAndFI. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result(self, retVal)
			return
		end
		
		Record mainDocRec = res.data
		
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		
		res = $PAWDATTRIBUTES.Utils.getAttrValue(
			prgCtx,
			mainDocRec.DataID, settings.FinanceInvoicesCategoryID, settings.IsOffsetAttributeID)
		
		if !res.ok
			retVal = res
			logger.logError("REST/checkOffset->getAttrValue(IsOffsetAttributeID). %message%. %inputParams%", assoc{'message':res.errMsg, 'nodeid': mainDocRec.DataID, 'inputParams':inputParams, 'guid':requestGuid})
			.result(self, retVal)
			return
		end
		
		if (res.value[1] == 1)
			retVal.status = true
		else
			retVal.status = false
		end
		.result(self, retVal)
		logger.logInfo("REST/checkOffset:Finish. RequestGuid: %guid%. NodeID: %nodeid%, Offset: %status%", assoc{'guid':requestGuid, 'nodeid': mainDocRec.DataID, 'status':retVal.status})
	end
end
