package KPOFIN::RestAPIs2

public Object getNodeInfo inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "getNodeInfo"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = {@prototypes,
			{'userAcc',		StringType,	'user account',	true},
			{'deep',		IntegerType,	'Inheritance deep',	true},
			{'NodeID'		, IntegerType	, 'NodeID'	, false}
		}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		Object logger = $kpofin.Logger
		String location = "", inputParams = .getInputParamsAsString(self)
		logger.logInfo("REST/getNodeInfo:Start. %1 ", {inputParams})
		
		Assoc res = $KPOFIN.Utils.getUserSession(prgCtx, self.fEnvelope.userAcc)
		
		if !res.ok
			.result( self, res )
			logger.logError("REST/getNodeInfo->getUserSession. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams})
			return
		end
		
		prgCtx = res.data
		
		Assoc retVal = Assoc{"ok":true, "status":Undefined}
		integer deep = 3
		list locationParts = {}
		dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), self.fEnvelope.NodeID)
		if (isError(node))
			
			retVal.ok = false
			retVal.errMsg = Error.ErrorToString(node)
			logger.logError("REST/getNodeInfo->Can't get node by initial NodeID. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams})
				.result(self, retVal)
				return
		end
		locationParts = {@locationParts, node.pName}
		location = node.pName
		if(self.fEnvelope.deep)
			
			deep = self.fEnvelope.deep
		end
		
		integer i
		for (i = 1; i <= deep; i+=1)
			
			node = DAPI.GetNodeByID(prgCtx.DapiSess(), node.pParentID)
			if (isError(node))
				
				break
			end
			location = node.pName + "::" + location
			locationParts = {@locationParts, node.pName}
		end
		
		retVal.status = assoc{"locationParts": locationParts, "locationStr":location}
		.result(self, retVal)
		logger.logInfo("REST/getNodeInfo:Finish. %status%", assoc{'status':retVal.status})
		return
	end
	
	/*
	 * This function sets up the extra headers that every REST API object needs
	 * Function calls .SetupExtraHeadersPost() at the end. Use SetupExtraHeadersPost()
	 * to modify the .fExtraHeaders for your specific needs.
	 */
	override function Void SetupExtraHeaders()

		// Cache-Control: HTTP 1.1
		// Pragma: HTTP 1.0
		// Expires: Proxies
		.fExtraHeaders = Assoc{
			"Cache-Control" : "no-cache, no-store, must-revalidate, max-age=0",
			"Pragma" : "no-cache",
			"Expires" : "0"
			}

		.SetupExtraHeadersPost()

	end

end
