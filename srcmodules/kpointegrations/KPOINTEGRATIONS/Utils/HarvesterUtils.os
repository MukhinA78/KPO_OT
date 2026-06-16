package KPOINTEGRATIONS::Utils

public Object HarvesterUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	function assoc getAuthToken(
		object prgCtx = $SSCommon.Utils.getAdminPrgCtx(),
		String url = "",
		String clientID = "ClientForWHU",
		String clientSecret = "JNuMT8TiDl8h7aOfn#pc8TLVvE2fCZ"
	)
		if (!isDefined(url))
			return .err("Autorization URL is undefined.")
		end
		
		if (!isDefined(clientID))
			return .err("Error getting Autorization token ClientID is undefined.")
		end
		
		if (!isDefined(clientSecret))
			
			return .err("Error getting Autorization token ClientSecret is undefined.")
		end
		
		JavaObject  wsClient = JavaObject.New("ru.kporestpackage.RestCall", {})
		if IsError(wsClient)
			return .err("ru.kporestpackage.RestCall not finded.")
		end
		Dynamic jRes = wsClient.InvokeMethod("call", {
				url,
				undefined,
				"POST", 
				undefined,
				assoc{"username":clientID, "password":clientSecret},
				undefined,
				undefined})
		
		return .getResponse(jRes)
	end
	
	function assoc getXLSXDataFromIndex(object prgCtx, String authorizationCode, assoc fileInfo, assoc cs, assoc xs)
		
		integer headerRowIndex = xs.headerRowIndex
		
		String url = cs.DocHarvesterURL
		JavaObject wsClient = JavaObject.New("ru.kporestpackage.RestCall", {})
		
		if IsError(wsClient)
			
			return .err("ru.kporestpackage.RestCall not finded.")
		end
		
		Object		sysPrefs = $Kernel.SystemPreferences
		String		uploadDir = sysPrefs.GetPathGeneral('UploadDirectory')
		
		Dynamic jRes = wsClient.InvokeMethod("call", {
			url + "/harvesterFileApi/v1/getXLSXDataFromIndex",
			assoc{"Authorization" : authorizationCode},
			"POST", 
			undefined,
			assoc{"rowIndex" : Str.String(headerRowIndex)},
			assoc{"file" : fileInfo.file},
			uploadDir })
		if(!jRes.ok)
			
			return jRes
		end
		dynamic parsedData = Web.FromJSON(jRes.data.body)
		if(isUndefined(parsedData))
			
			String errMessage = ""
			switch (jRes.data.code)
				case (400)
					
					errMessage = "HTTP Status 400 – Bad Request."
				end
			end
			
			return assoc{"ok" : false, "errMsg" : errMessage}
		end
		
		if(!parsedData.ok)
			
			return parsedData
		end
		
		return assoc{"ok" : true, "data" : parsedData}
	end
	
	function assoc getHeaderRowFromXLSX(object prgCtx, String authorizationCode, assoc fileInfo, assoc cs, assoc xs)
		
		Integer headerRowIndex = xs.headerRowIndex
		String url = cs.DocHarvesterURL
		JavaObject wsClient = JavaObject.New("ru.kporestpackage.RestCall", {})
		
		if IsError(wsClient)
			
			return .err("ru.kporestpackage.RestCall not finded.")
		end
		
		Object	sysPrefs = $Kernel.SystemPreferences
		String	uploadDir = sysPrefs.GetPathGeneral('UploadDirectory')
		
		Dynamic	jRes = wsClient.InvokeMethod("call", {
			url + "/harvesterFileApi/v1/getXLSXRowByIndex",
			assoc{"Authorization" : authorizationCode},
			"POST", 
			undefined,
			assoc{"rowIndex" : Str.String(headerRowIndex)},
			assoc{"file" : fileInfo.file},
			uploadDir })
		if(!jRes.ok)
			
			return jRes
		end
		dynamic parsedData = Web.FromJSON(jRes.data.body)
		if(isUndefined(parsedData))
			
			String errMessage = ""
			switch (jRes.data.code)
				
				case (400)
					
					errMessage = "HTTP Status 400 – Bad Request."
				end
			end
			
			return assoc{"ok" : false, "errMsg" : errMessage}
		end
		if(!parsedData.ok)
			
			return parsedData
		end
		
		list resList, columns = Assoc.Keys(parsedData.data)
		dynamic c 
		for c in columns
			
			resList = List.SetAdd(resList, assoc{"name" : c, "index" : parsedData.data.(c)})
		end
		
		return assoc{"ok" : true, "data" : resList}
	end
	
	function assoc createXLSX(object prgCtx, String authorizationCode, String JSONdata)
		
		dynamic	ts = $KPOFIN.Utils.getFCOrigDocTrackSettings(prgCtx)
		String url = ts.DocHarvesterURL
		JavaObject  wsClient = JavaObject.New("ru.kporestpackage.RestCall", {})
		
		if IsError(wsClient)
			
			return .err("ru.kporestpackage.RestCall not finded.")
		end
		
		Dynamic jRes = wsClient.InvokeMethod("call", {
				url + "/harvesterFileApi/v1/createXLSX",
				assoc{ "Authorization" : authorizationCode },
				"POST", 
				undefined,
				assoc{ "data" : JSONdata },
				undefined,
				undefined })
		return .getResponse(jRes)
	end
	
	function assoc createXLSXofQuery(
		object prgCtx,
		String authorizationCode,
		String query,
		String callBackFunc,
		String jsonDisplayedColumns,
		String jsonAdditionalParams,
		Integer userId,
		String userName,
		String url,
		Dynamic otParentID)
		
		JavaObject wsClient = JavaObject.New("ru.kporestpackage.RestCall", {})
		
		if IsError(wsClient)
			
			return .err("ru.kporestpackage.RestCall not finded.")
		end
		
		Dynamic jRes = wsClient.InvokeMethod("call", {
				url + "/harvesterFileApi/v1/createXLSXofQuery",
				assoc{"Authorization" : authorizationCode },
				"POST",
				undefined,
				assoc{"query" : query,
					"otParentID" : str.string(otParentID),
					"async": "true",
					"userAcc": userName,
					"callBackFunc" : callBackFunc,
					"displayedColumns" : jsonDisplayedColumns,
					"additionalParams" : jsonAdditionalParams},
				undefined,
				undefined})
		
		return .getResponse(jRes)
	end
	
	function assoc getResponse(assoc res)
		
		if(!res.ok)
			return .err(res.errMsg)
		end
		
		dynamic body = Web.FromJSON(res.data.body)
		if(isError(body) || IsUndefined(body))
			
			return .err("Bad request response.")
		end
		if(!body.ok)
			
			if(body.errMsg)
				
				return .err(body.errMsg)
			else
				
				return .err(body.message)
			end
		end
		
		return .ok(body.data)
	end
end
