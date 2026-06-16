package KPOFIN::RestAPIs2

public Object DownloadDocument inherits KPOFIN::RestAPIs2::FinRestAPIs2
	
	override 	String	fAction = "DownloadDocument"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = {@prototypes,
			{'userAcc',		StringType,	'user account',	false},
			{'DocumentID'		, IntegerType	, 'DocumentID'	, false},
			{'ruleGUID'		, StringType	, 'ruleGUID'	, true}
		}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		Assoc res, retVal = Assoc{"ok":true, "status":Undefined}
		String requestGuid = GUID.ToString(GUID.CreateRandom())
		String inputParams = Str.Format("RequestGuid: %1, %2", requestGuid, .getInputParamsAsString(self))
		Object logger = $kpofin.Logger
		logger.logInfo("REST/DownloadDocument:Start. %message%", assoc{'message':inputParams, 'guid':requestGuid, 'nodeid':self.fEnvelope.DocumentID})
				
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
				logger.logError("REST/DownloadDocument->Wrong ruleGUID. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
				.result(self, retVal)
				return
			end
			
			logger.logInfo("REST/DownloadDocument. ruleRow.serviceUserID: %serviceUserID%, prgCtx.fUserID: %fUserID%. %inputParams%", 
			assoc{'serviceUserID':ruleRow.serviceUserID, 'fUserID':prgCtx.fUserID, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
			
			if(Str.StringToInteger(ruleRow.serviceUserID) != prgCtx.fUserID)
				retVal.ok = false
				retVal.errMsg = "Error. GUID is not matched with performer user."
				logger.logError("REST/DownloadDocument->Wrong UserID. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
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
				logger.logError("REST/DownloadDocument->execSQL. %message%. %inputParams%", assoc{'message':res.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
				.result(self, retVal)
				return
			end
			if (length(res.data) == 0)
				retVal.ok = false
				retVal.errMsg = "Error. Downloaded document does not belong to available areas."
				logger.logError("REST/DownloadDocument->Wrong area. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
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
			logger.logError("REST/DownloadDocument->GetNodeByID. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
			.result(self, retVal)
			return
		end
		dynamic	version = DAPI.GetVersion(node, DAPI.VERSION_GET_CURRENT )
		if IsError(version)
			
			retVal.ok = false
			retVal.errMsg = str.format("Error getting version by ID = %1. (%2)", DocumentID, Error.ErrorToString(version))
			logger.logError("REST/DownloadDocument->GetVersion. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
			.result(self, retVal)
			return
		end
		
		// Run excel utils 
		string uuid = Str.String(Date.DateInteger(Date.Now())) + "_" + Str.String(Math.Random(10000)) + "_" + Str.String(Math.Random(10000))
		
		string filePath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
		dynamic status = DAPI.FetchVersion(version, filePath)
		if IsError(status)
			
			retVal.ok = false
			retVal.errMsg = str.format("Failed to fetch version to file by ID = %1. (%2)", DocumentID, Error.ErrorToString(status))
			logger.logError("REST/DownloadDocument->FetchVersion. %message%. %inputParams%", assoc{'message':retVal.errMsg, 'inputParams':inputParams, 'guid':requestGuid, 'nodeid':DocumentID})
			.result(self, retVal)
			return
		end
		object ctxOut = this.fRequest.ctxOut
		File fr = File.Open(filePath, File.ReadBinMode)
		Web.Write(ctxOut, "Pragma: no-cache" + Web.CRLF)
		Web.Write(ctxOut, "Cache-Control: no-cache" + Web.CRLF)
		Web.Write(ctxOut, "Access-Control-Allow-Origin : *" + Web.CRLF)
		Web.Write(ctxOut, Str.Format("Content-Length: %1", fr.pSize) + Web.CRLF)
		Web.Write(ctxOut, Str.Format("Content-Disposition: attachment; filename=%1", node.pName) + Web.CRLF)
		Web.Write(ctxOut, Str.Format("Content-Type: %1", "application/octet-stream") + Web.CRLF)
		Web.Write(ctxOut, "Status: 200" + Web.CRLF)
		Web.Write(ctxOut, "Status-Code: 200" + Web.CRLF)
		Web.Write(ctxOut, Web.CRLF)
		Bytes		b		 = File.ReadBytes(fr, 32000)
		while (!isError(b))
			Web.Write(ctxOut, b)
			b = File.ReadBytes(fr, 32000)
		end
		Socket.Close(ctxOut)
		File.Close(fr)
		File.Delete(fr)
		logger.logInfo("REST/DownloadDocument:Finish. RequestGuid: %guid%", assoc{'guid':requestGuid, 'nodeid':DocumentID})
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
