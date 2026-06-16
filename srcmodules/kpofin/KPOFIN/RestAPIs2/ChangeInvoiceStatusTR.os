package KPOFIN::RestAPIs2

public Object ChangeInvoiceStatusTR inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override	String	fAction = "ChangeInvoiceStatusTR"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{ 'EmployeeID',			StringType,	'EmployeeID',		false },
			{ 'TravelRequestId', 	StringType,	'TravelRequestId',	false },
			{ 'userAcc',		StringType,	'user account',	true },
			{ 'Status',			StringType,	'Status',		true }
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
		logger.logInfo("REST/ChangeInvoiceStatusTR:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid})
		
		Assoc res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !res.ok
			retVal = res
			logger.logError("REST/ChangeInvoiceStatusTR->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result(self, retVal)
			return
		end
		
		prgCtx = res.data
		
		Assoc isPermsData = $KPOFIN.Utils.checkUserPermsForChangeStatus(prgCtx, self.fEnvelope.Status)
		
		if (!isPermsData.ok)
			
			retVal = isPermsData
			logger.logError("REST/ChangeInvoiceStatusTR->checkUserPermsForChangeStatus. %message%. %inputParams%", assoc{'message':isPermsData.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result(self, retVal)
			return
		end
		
		if (isPermsData.ok && !isPermsData.data)
			
			retVal.ok = false
			retVal.errMsg = "Selected User not have sufficient permission for change status."
			logger.logError("REST/ChangeInvoiceStatusTR->checkUserPermsForChangeStatus. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result(self, retVal)
			return
		end
		
		res = $KPOFIN.Utils.getInvoiceByEmployeeIDAndTravelRequestId(prgCtx, self.fEnvelope.EmployeeID, self.fEnvelope.TravelRequestId, 144)
		if !res.ok
			retVal = res
			logger.logError("REST/ChangeInvoiceStatusTR->getInvoiceByEmployeeIDAndTravelRequestId. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result(self, retVal)
			return
		end
		
		Record mainDocRec = res.data
		res = $kpofin.Utils.changeInvoiceStatus(prgCtx, mainDocRec.DataID, self.fEnvelope.Status, 1)
		
		if !res.ok
			retVal = res
			logger.logError("REST/ChangeInvoiceStatusTR->changeInvoiceStatus. %message%. NodeID: %nodeid%. %inputParams%",
						assoc{	'message':res.errMsg,
								'inputParams':inputParams,
								'guid':requestGuid,
								'nodeid': mainDocRec.DataID})
								
			if Str.LocateI(res.errMsg, "DELETE FROM DBrowseAncestorsCore")
				Integer i, attemptCount = 3
		
				for (i = 2; i <= attemptCount; i+=1)
					System.Sleep(2000)
					res = $kpofin.Utils.changeInvoiceStatus(prgCtx, mainDocRec.DataID, self.fEnvelope.Status, 1)
					retVal = res
					if res.ok
						logger.logWarning(
							"REST/ChangeInvoiceStatusTR->changeInvoiceStatus (Attempt %attemptNumber% ). %message%. NodeID: %nodeid%. %inputParams%",
							assoc{	'message':"Success",
									'inputParams':inputParams,
									'guid':requestGuid,
									'nodeid': mainDocRec.DataID,
									'attemptNumber': i})
						break
					else
						logger.logError(
							"REST/ChangeInvoiceStatusTR->changeInvoiceStatus (Attempt %attemptNumber% ). %message%. NodeID: %nodeid%. %inputParams%",
							assoc{	'message':res.errMsg,
									'inputParams':inputParams,
									'guid':requestGuid,
									'nodeid': mainDocRec.DataID,
									'attemptNumber': i})
					end					
				end
				if !res.ok
					.result(self, retVal)
					return
				end
			elseif Str.LocateI(res.errMsg, 'You do not have permission.')
				prgCtx = $sscommon.Utils.getAdminPrgCtxProxy(prgCtx)				
				res = $kpofin.Utils.changeInvoiceStatus(prgCtx, mainDocRec.DataID, self.fEnvelope.Status, 1)
		
				if !res.ok
					retVal = res
					logger.logError("REST/ChangeInvoiceStatusTR->changeInvoiceStatus (by Admin). %message%. NodeID: %nodeid%. %inputParams%",
								assoc{	'message':res.errMsg,
										'inputParams':inputParams,
										'guid':requestGuid,
										'nodeid': mainDocRec.DataID})
					.result(self, retVal)
					return
				end
			else
				.result(self, retVal)
				return
			end
		end
		
		retVal.ok = true
		retVal.status = Str.Format("Success! Main DocID: %1, Name: %2",  mainDocRec.DataID, mainDocRec.Name)
		logger.logInfo("REST/ChangeInvoiceStatusTR:Finish. RequestGuid: %guid%. %status%", assoc{'guid':requestGuid, 'nodeid': mainDocRec.DataID, 'status':retVal.status})
		.result(self, retVal)
		return
		
	end
end
