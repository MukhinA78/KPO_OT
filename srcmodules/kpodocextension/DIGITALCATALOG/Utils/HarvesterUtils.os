package DIGITALCATALOG::Utils

public Object HarvesterUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	function assoc getAuthToken(
		object prgCtx = $SSCommon.Utils.getAdminPrgCtx(),
		String clientID = "ClientForWHU",
		String clientSecret = "JNuMT8TiDl8h7aOfn#pc8TLVvE2fCZ"
	)
		dynamic	cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		String url = cs.DocHarvesterURL + "/token"
		JavaObject  wsClient = JavaObject.New( "ru.kporestpackage.RestCall", {} )
		if IsError(wsClient)
			return .err( "ru.kporestpackage.RestCall not finded." )
		end
		Dynamic jRes = wsClient.InvokeMethod( "call", { 
				url,
				undefined,
				"POST", 
				undefined,
				assoc{"username":clientID, "password":clientSecret},
				undefined,
				undefined } )
		
		return .getResponse( jRes )
	end
	
	function assoc getXLSXDataFromIndex( object prgCtx, String authorizationCode, assoc fileInfo, assoc cs, assoc xs )
		
		integer headerRowIndex = xs.headerRowIndex
		
		String url = cs.DocHarvesterURL
		JavaObject  wsClient = JavaObject.New( "ru.kporestpackage.RestCall", {} )
		
		if IsError(wsClient)
			return .err( "ru.kporestpackage.RestCall not finded." )
		end
		
		Object		sysPrefs = $Kernel.SystemPreferences
		String		uploadDir = sysPrefs.GetPathGeneral( 'UploadDirectory' )
		
		Dynamic jRes = wsClient.InvokeMethod( "call", {
			url + "/harvesterFileApi/v1/getXLSXDataFromIndex",
			assoc{ "Authorization" : authorizationCode },
			"POST", 
			undefined,
			assoc{ "rowIndex" : Str.String( headerRowIndex ) },
			assoc{ "file" : fileInfo.file },
			uploadDir } )
		if( !jRes.ok )
			return jRes
		end
		dynamic parsedData = Web.FromJSON( jRes.data.body )
		if( isUndefined( parsedData ) )
			String errMessage = ""
			switch ( jRes.data.code )
				case ( 400 )
					errMessage = "HTTP Status 400 – Bad Request."
				end
			end
			return assoc{ "ok" : false, "errMsg" : errMessage }
		end
		if( !parsedData.ok )
			return parsedData
		end
		
		return assoc{ "ok" : true, "data" : parsedData }
	end
	
	function assoc getHeaderRowFromXLSX( object prgCtx, String authorizationCode, assoc fileInfo, assoc cs, assoc xs )
		
		integer headerRowIndex = xs.headerRowIndex
		
		String url = cs.DocHarvesterURL
		JavaObject  wsClient = JavaObject.New( "ru.kporestpackage.RestCall", {} )
		
		if IsError(wsClient)
			return .err( "ru.kporestpackage.RestCall not finded." )
		end
		
		Object		sysPrefs = $Kernel.SystemPreferences
		String		uploadDir = sysPrefs.GetPathGeneral( 'UploadDirectory' )
		
		Dynamic jRes = wsClient.InvokeMethod( "call", {
			url + "/harvesterFileApi/v1/getXLSXRowByIndex",
			assoc{ "Authorization" : authorizationCode },
			"POST", 
			undefined,
			assoc{ "rowIndex" : Str.String( headerRowIndex ) },
			assoc{ "file" : fileInfo.file },
			uploadDir } )
		if( !jRes.ok )
			return jRes
		end
		dynamic parsedData = Web.FromJSON( jRes.data.body )
		if( isUndefined( parsedData ) )
			String errMessage = ""
			switch ( jRes.data.code )
				case ( 400 )
					errMessage = "HTTP Status 400 – Bad Request."
				end
			end
			return assoc{ "ok" : false, "errMsg" : errMessage }
		end
		if( !parsedData.ok )
			return parsedData
		end
		
		list resList, columns = Assoc.Keys( parsedData.data )
		dynamic c 
		for c in columns
			resList = List.SetAdd( resList, assoc{ "name" : c, "index" : parsedData.data.( c ) } )
		end
		
		return assoc{ "ok" : true, "data" : resList }
	end
	
	function assoc createXLSX( object prgCtx, String authorizationCode, String JSONdata )
		
		dynamic	cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		String url = cs.DocHarvesterURL
		JavaObject  wsClient = JavaObject.New( "ru.kporestpackage.RestCall", {} )
		
		if IsError(wsClient)
			return .err( "ru.kporestpackage.RestCall not finded." )
		end
		
		Dynamic jRes = wsClient.InvokeMethod( "call", { 
				url + "/harvesterFileApi/v1/createXLSX",
				assoc{ "Authorization" : authorizationCode },
				"POST", 
				undefined,
				assoc{ "data" : JSONdata },
				undefined,
				undefined } )
		return .getResponse( jRes )
	end
	
	function assoc getResponse( assoc res )
		
		if( !res.ok )
			return .err( res.errMsg )
		end
		dynamic body = Web.FromJSON( res.data.body )
		if( isError( body ) || IsUndefined( body ) )
			return .err( "Bad request response." )
		end
		if( !body.ok )
			if( body.errMsg )
				return .err( body.errMsg )
			else
				return .err( body.message )
			end
		end
		
		return .ok( body.data )
	end
	
	function String getTstJSON()
		
		String JSONdata = 
		"{ ""data"" : { " + \
			"""responseFormat"": ""base64"", " + \
			"""convertToPdf"" : { " + \
				"""yes"" : false, " + \
				"""sheetNumber"":0 " + \
			"}, " + \
			"""distanation"" : { " + \
				"""type"" : ""download"", " + \
				"""resultFileName"" : ""newTestDocument"", " + \
				"""otDistanationID"" : 0, " + \
				"""otParentID"" : 2170086, " + \
				"""addNewVersion"" : true " + \
			"}, " + \
			"""sheets"":[ { " + \
				"""settings"":{ " + \
					"""name"" : ""Sheet_1"" " + \
				"}, " + \
				"""header"": { " + \
					"""style"":{ " + \
						"""height"" : 720 " + \
					"}, " + \
					"""data"":[ " + \
					"{ ""name"" : ""Column1"", ""width"" : 4320,""backgroundColor"":""123,15,67"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true, ""font-family"": ""Courier New"", ""font-size"": 14 }, " + \
					"{ ""name"" : ""Column2"", ""width"" : 4320,""backgroundColor"":""123,15,67"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true, ""font-family"": ""Courier New"", ""font-size"": 14 }, " + \
					"{ ""name"" : ""Column3"", ""width"" : 4320,""backgroundColor"":""123,15,67"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true, ""font-family"": ""Courier New"", ""font-size"": 14 }, " + \
					"{ ""name"" : ""Column4"", ""width"" : 4320,""backgroundColor"":""123,15,67"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true, ""font-family"": ""Courier New"", ""font-size"": 14 } " + \
				"] }, " + \
				"""content"":[ " + \
					"[	{ ""data"" : ""Col1Data1\\ccc\\jjjj"",""hiperlink"" : ""https://ecm2.kio.kz/otcs/cs.exe"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col2Data1"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col3Data1"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Co41Data1"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  } ], " + \
					"[	{ ""data"" : ""Col1Data2"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col2Data2"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col3Data2"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Co41Data2"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  } ], " + \
					"[	{ ""data"" : ""Col1Data3"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col2Data3"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col3Data3"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Co41Data3"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  } ], " + \
					"[	{ ""data"" : ""Col1Data4"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col2Data4"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col3Data4"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Co41Data4"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  } ] " + \
			"] }, { " + \
				"""settings"":{ " + \
					"""name"" : ""Sheet_2"" " + \
				"}, " + \
				"""header"": { " + \
					"""style"":{ " + \
						"""height"" : 720 " + \
					"}, " + \
					"""data"":[ " + \
					"{ ""name"" : ""Column1"", ""width"" : 4320,""backgroundColor"":""123,15,67"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true, ""font-family"": ""Courier New"", ""font-size"": 14 }, " + \
					"{ ""name"" : ""Column2"", ""width"" : 4320,""backgroundColor"":""123,15,67"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true, ""font-family"": ""Courier New"", ""font-size"": 14 }, " + \
					"{ ""name"" : ""Column3"", ""width"" : 4320,""backgroundColor"":""123,15,67"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true, ""font-family"": ""Courier New"", ""font-size"": 14 }, " + \
					"{ ""name"" : ""Column4"", ""width"" : 4320,""backgroundColor"":""123,15,67"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true, ""font-family"": ""Courier New"", ""font-size"": 14 } ] " + \
				"}, " + \
				"""content"":[ " + \
					"[	{ ""data"" : ""Col1Data1"",""hiperlink"" : ""https://ecm2.kio.kz/otcs/cs.exe"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10 }, " + \
						"{ ""data"" : ""Col2Data1"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col3Data1"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Co41Data1"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  } ], " + \
					"[	{ ""data"" : ""Col1Data2"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col2Data2"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col3Data2"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Co41Data2"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  } ], " + \
					"[	{ ""data"" : ""Col1Data3"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col2Data3"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col3Data3"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Co41Data3"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  } ], " + \
					"[	{ ""data"" : ""Col1Data4"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col2Data4"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Col3Data4"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  }, " + \
						"{ ""data"" : ""Co41Data4"",""backgroundColor"":""200,150,200"", ""align"":""center"", ""valign"":""middle"", ""border"":2, ""font-bold"":true,""font-family"": ""Castellar"", ""font-size"": 10  } ] ] " + \
			"} ] " + \
		"} }"
		
		return JSONdata
	end
end
