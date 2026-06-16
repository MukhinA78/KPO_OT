package KPOINTEGRATIONS::RestAPIs2::PSR

public Object setPermissionsBuyer inherits KPOINTEGRATIONS::RestAPIs2::PSR::RestAPIs2
	
	override	String	fAction = "setPermissionsBuyer"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = { @prototypes,
			{ 'nodeID', IntegerType,	'nodeID', true },
			{ 'requisitionNumber', StringType,	'requisitionNumber', true },
			{ 'logins', ListType,	'logins', true }
		}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		ObjRef	prgCtx = self.fPrgCtx
		Integer nodeID = self.fEnvelope.nodeID
		String requisitionNumber = self.fEnvelope.requisitionNumber
		List logins = (self.fEnvelope.logins)?self.fEnvelope.logins:{}
		String inputParams = Str.Format("nodeID: %1, requisitionNumber: %2, logins: %3", nodeID, requisitionNumber, logins)
		Object logger = $kpointegrations.Logger
		Assoc loggerParams = assoc{'inputParams':inputParams}
		logger.logInfo("REST/setPermissionsBuyer started. %inputParams%", loggerParams)
		
		Assoc res = $KPOINTEGRATIONS.PsrUtils.SetPermBuyerFromRequest(prgCtx, nodeID, requisitionNumber, logins)
		if (!res.ok)
			
			logger.logError(str.format("REST/setPermissionsBuyer. Error: %1", res.errMsg))
		end
		
		.result(self, res)
		logger.logInfo("REST/setPermissionsBuyer finished. %inputParams%", loggerParams)
		
		return
	end
end
