package KPOFIN::RestAPIs2

public Object SetInvoicePerformersTR inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "SetInvoicePerformersTR"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{ 'EmployeeID',			StringType,	'EmployeeID',		false },
			{ 'TravelRequestId', 	StringType,	'TravelRequestId',	false },
			{ 'userAcc',			StringType,	'user account',		false },
			{ 'Accountant',			StringType,	'Accountant',		true },
			{ 'SrAccountant',		StringType,	'SrAccountant',		true },
			{ 'SectionHead',		StringType,	'SectionHead',		true }
		}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		//Object		prgCtx = .PrgSession()
		Assoc retVal = Assoc{"ok":true, "status":Undefined}
		String requestGuid = GUID.ToString(GUID.CreateRandom())
		String inputParams = Str.Format("RequestGuid: %1, %2", requestGuid, .getInputParamsAsString(self))
		Object logger = $kpofin.Logger
		logger.logInfo("REST/SetInvoicePerformersTR:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid})
			
		Assoc res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !res.ok
			retVal = res
			logger.logError("REST/SetInvoicePerformersTR->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result(self, retVal)
			return
		end
		
		prgCtx = res.data
		
		res = $KPOFIN.Utils.getInvoiceByEmployeeIDAndTravelRequestId(prgCtx, self.fEnvelope.EmployeeID, self.fEnvelope.TravelRequestId, 144)
		if !res.ok
			retVal = res
			logger.logError("REST/SetInvoicePerformersTR->getInvoiceByEmployeeIDAndTravelRequestId. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result(self, retVal)
			return
		end
		
		Record mainDocRec = res.data
		
		res = $kpofin.Utils.setInvocePerformers(prgCtx, mainDocRec.DataID, self.fEnvelope.Accountant, self.fEnvelope.SrAccountant, self.fEnvelope.SectionHead)
		
		if !res.ok
			retVal = res
			logger.logError("REST/SetInvoicePerformersTR->setInvocePerformers. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':mainDocRec.DataID})
			.result(self, retVal)
			return
		end
		
		retVal.ok = true
		retVal.status = Str.Format("Success! Main DocID: %1, Name: %2",  mainDocRec.DataID, mainDocRec.Name)
		.result(self, retVal)
		logger.logInfo("REST/SetInvoicePerformersTR:Finish. RequestGuid: %guid%. %status%", assoc{'guid':requestGuid, 'nodeid': mainDocRec.DataID, 'status':retVal.status})

	end
end
