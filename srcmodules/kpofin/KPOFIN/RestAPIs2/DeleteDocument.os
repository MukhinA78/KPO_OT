package KPOFIN::RestAPIs2

public Object DeleteDocument inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "DeleteDocument"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = {@prototypes,
			{'userAcc',		StringType,	'user account',	false},
			{'DocumentID'		, IntegerType	, 'DocumentID'	, false},
			{'ruleGUID'		, StringType	, 'ruleGUID'	, false}
		}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		Assoc res, retVal = Assoc{"ok":true, "status":Undefined}
		String requestGuid = GUID.ToString(GUID.CreateRandom())
		String inputParams = Str.Format("RequestGuid: %1, %2", requestGuid, .getInputParamsAsString(self))
		Object logger = $kpofin.Logger
		logger.logInfo("REST/DeleteDocument:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid, 'nodeid':self.fEnvelope.DocumentID})
		
		integer DocumentID = self.fEnvelope.DocumentID
		Dynamic		dsettings	=	CAPI.IniGet(.fPrgCtx.fDbConnect.fLogin, 'kpofin', 'DownloadServiceSettings')
		
		if(isDefined(dsettings) && isNotError(dsettings) && dsettings.isActive)
			dynamic r, ruleRow
			for r in dsettings.rows
				
				if(r.ruleGUID == self.fEnvelope.ruleGUID)
					ruleRow = r
					break
				end
			end
			
			if(!ruleRow)
				retVal.ok = false
				retVal.errMsg = "Error. Rule guid is not correct."
				logger.logError("REST/DeleteDocument->Wrong ruleGUID. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
				.result(self, retVal)
				return
			end
			
			logger.logInfo("REST/DeleteDocument. ruleRow.serviceUserID: %serviceUserID%, prgCtx.fUserID: %fUserID%. %inputParams%", 
			assoc{'serviceUserID':ruleRow.serviceUserID, 'fUserID':prgCtx.fUserID, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
			
			if(Str.StringToInteger(ruleRow.serviceUserID) != prgCtx.fUserID)
				retVal.ok = false
				retVal.errMsg = "Error. GUID is not matched with performer user."
				logger.logError("REST/DeleteDocument->Wrong UserID. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
				.result(self, retVal)
				return
			end
			// check areas
			string areasStr = ""
			integer i = 1
			for r in  ruleRow.areas
				if(i != 1)
					areasStr += ", "
				end
				areasStr += r.rootID
				i+=1
			end
			string sqlCheck = str.format("select top 1 DataID from DTreeAncestors where AncestorID in (%1) and DataID = %2", areasStr, DocumentID)
			res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlCheck, false)
			if !res.ok
				retVal = res
				logger.logError("REST/DeleteDocument->execSQL. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
				.result(self, retVal)
				return
			end
			if (length(res.data) == 0)
				retVal.ok = false
				retVal.errMsg = "Error. Deleted document does not belong to available areas."
				logger.logError("REST/DeleteDocument->Wrong area. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
				.result(self, retVal)
				return
			end
		end
		
		res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !res.ok
			retVal = res
			.result(self, retVal)
			return
		end
		
		prgCtx = res.data
		
		dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), DocumentID)

		if(isError(node))
			retVal.ok = false
			retVal.errMsg = str.format("Error getting node by ID = %1. (%2)", DocumentID, Error.ErrorToString(node))
			logger.logError("REST/DeleteDocument->GetNodeByID. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
			.result(self, retVal)
			return
		end
		
		dynamic del = DAPI.DeleteNode((node))
		if IsError(del)
			
			retVal.ok = false
			retVal.errMsg = str.format("Error deleting document ID = %1. (%2)", DocumentID, Error.ErrorToString(del))
			logger.logError("REST/DeleteDocument->DeleteNode. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
			.result(self, retVal)
			return
		end
			
		retVal.status = Str.Format("Success! DocID: %1, Name: %2 successfully deleted.", node.pID, node.pName)
		logger.logInfo("REST/DeleteDocument. %message%. RequestGuid: %guid%, %status%", assoc{'message':retVal.status, 'guid':requestGuid, 'status':retVal.status, 'nodeid':DocumentID})
		.result(self, retVal)
		return
	end

end
