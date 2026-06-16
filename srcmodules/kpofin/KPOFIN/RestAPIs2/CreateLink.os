
package KPOFIN::RestAPIs2

public Object CreateLink inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override	String	fAction = "CreateLink"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{ 'originalNodeId',	IntegerType,	'originalNodeId',	true },
			{ 'parentNodeId',	IntegerType,	'parentNodeId',	true },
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
		logger.logInfo("REST/CreateLink:Start. %1", {inputParams})
		Assoc res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !res.ok
			retVal = res
			logger.logError("REST/CreateLink->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result(self, retVal)
			return
		end
		
		//prgCtx = res.data
		prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		res = $KPOFIN.Utils.CreateLinkById(prgCtx, self.fEnvelope.originalNodeId, self.fEnvelope.parentNodeId)
		if !res.ok
			retVal = res
			logger.logError("REST/CreateLink->CreateLinkById: %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid})
			.result(self, retVal)
			return
		end
		retVal.status = res.data
		.result(self, retVal)
		logger.logInfo("REST/CreateLink:Finish. RequestGuid: %guid%. %status%", assoc{'guid':requestGuid, 'status':retVal.status})
	end
end
