package KPOMARKETING::Functions

public Object CdtsApiUtils inherits KPOMARKETING::KPOMarketingRoot
	
	Dynamic _BaseUrl = undefined
	String _preficsUrl = "https://"
	Boolean _isStub = FALSE
	String _Login = undefined
	String _Pass = undefined
	Object _Logger = undefined
	Boolean _DebugLogOn = undefined
	
	function New(Assoc settings)
		Object obj = OS.NewTemp( this )
		obj._Login = settings.Login
		obj._Pass = settings.Password
		obj._BaseUrl = settings.BaseUrl
		obj._DebugLogOn = settings.DebugLogOn	
		string logPrefix = IsDefined(settings.LogPrefix) ?  settings.LogPrefix : "kpomarketing_cdts_integration"
		obj._Logger = $KPOMARKETING.Logger.New(settings.DebugLogOn ? Logging.LEVEL_DEBUG :Logging.LEVEL_ERROR, logPrefix)
		
		//default
		if(!IsDefined(obj._BaseUrl) || obj._BaseUrl == '')
			obj._BaseUrl = 'cdtsapitst'
		end		
		
		if( !IsDefined(obj._Login) || obj._Login == '')
			obj._Login = 'ECM'
		end		
		
		if( !IsDefined(obj._Pass) || obj._Pass == '')
			obj._Pass = '54634rhgdfh@$$dsfdJHKGK'
		end
		
		return obj
	end
	
	function UpdateSettings(Assoc settings)
		._Login = settings.Login
		._Pass = settings.Password
		._BaseUrl = settings.BaseUrl
		._DebugLogOn = settings.DebugLogOn
		._Logger.SetLevel(settings.DebugLogOn ? Logging.LEVEL_DEBUG :Logging.LEVEL_ERROR)
	end	
	
	//https://cdtsapitst/ReplicationJournal/2?startFromNext=2
	function Assoc GetReplicationJournal(Object prgCtx, Dynamic lastSuccessId = undefined)
						
		string url = "/ReplicationJournal"	
				
		if (IsDefined(lastSuccessId) && lastSuccessId != '')
			
			url += '?startFromNext=' + str.Format("%1", lastSuccessId)
			
		end
		
		if(._isStub)
			List testData = {}
			
			Assoc item1 
			item1.Id = 92
			item1.Tenant = 'Cpc'
			item1.ActionDate = ._UTCStringToDate("2005-03-14T11:56:10.38+00:00")
			item1.ModifyType = "Create"
			item1.Type = "Act"
			item1.DocumentId = 518
			testData = {@testData, item1}
			
			Assoc item2 
			item2.Id = 2
			item2.Tenant = 'Cpc'
			item2.ActionDate = Date.now()
			item2.ModifyType = "Create"
			item2.Type = "Invoice"
			item2.DocumentId = 92
			testData = {@testData, item2}
			
			return .OK(testData)
		end
		
		Assoc res = ._GetJsonDataByUrl(prgCtx, url)
		
		if(!res.ok)
			
			return res
			
		end
		
		dynamic data = res.value
		List cdtsData = {}
		
		if( IsDefined(data) && Length( data ) > 0 )
			
			integer i
			for( i = 1; i<=Length( data ); i+=1 )
				Assoc item				  
				item.Id = data[i].id
				item.Tenant = data[i].tenant
				item.ActionDate = ._UTCStringToDate(data[i].createDate)
				item.ModifyType = data[i].modifyType
				item.Type = data[i].documentType
				item.DocumentId = data[i].documentId
				cdtsData = List.SetAdd( cdtsData, item )
			end
			
		end
		
		return .OK(cdtsData)
	end	
		
	//https://cdtsapitst/SalesInvoice/Smr/1/AttachmentAsJson
	function Assoc GetAttachment(Object prgCtx, Dynamic id, Dynamic tenant)
		
		string url = "/SalesInvoice/" +	tenant + "/" + str.Format("%1", id) + "/AttachmentAsJson"
		
		if(._isStub)
			
			Assoc testData
			testData.Base64 = "QXR0YWNobWVudCAtIENwYyAtIDky"
			testData.ContentType = "text/plain; charset=UTF-8"
			testData.FileName = "test.txt"
			return .OK(testData)
		end
		
		Assoc res = ._GetJsonDataByUrl(prgCtx, url)
		if(!res.ok)
			return res
		end
		
		dynamic data = res.value
		Assoc cdtsData
		cdtsData.Base64 = data.base64content
		cdtsData.ContentType = data.contentType
		cdtsData.FileName = data.fileName
		
		return .OK(cdtsData)
	end	
	
	//https://cdtsapitst/AcceptanceAct/10
	function Assoc GetAcceptanceAct( Object prgCtx, Dynamic id )
		
		string url = "/AcceptanceAct/" + str.Format("%1", id)
		if(._isStub)
			
			Assoc testData  
			testData.Id = 200
			testData.ActNumber = 2
			testData.ActDate = ._UTCStringToDate("2007-02-20T19:00:00+00:00")
			testData.ContractorNameEng = "Condensate JSC"
			testData.ContractNumber = "8"
			testData.NetVolume = 13483
			testData.DateOfAcceptance = ._UTCStringToDate("2007-02-20T19:00:00+00:00")
			testData.ActType = undefined
			testData.DeliveryInMonth = 2
			testData.DeliveryInYear = 2007	
			testData.DeliveryDecade = 2	
			return .OK(testData)
			
		end
		
		Assoc res = ._GetJsonDataByUrl(prgCtx, url)
		if(!res.ok)
			return res
		end
		
		dynamic data = res.value
		Assoc cdtsData
		cdtsData.Id = data.id
		cdtsData.ActNumber = data.actNumber
		cdtsData.ActDate = ._UTCStringToDate(data.actDate)
		cdtsData.ContractorNameEng = data.contractorNameEng
		cdtsData.ContractNumber = data.contractNumber	
		cdtsData.NetVolume = data.netVolume
		cdtsData.DateOfAcceptance = ._UTCStringToDate(data.dateOfAcceptance)
		cdtsData.ActType = data.actType
		cdtsData.DeliveryInMonth = data.deliveryInMonth
		cdtsData.DeliveryInYear = data.deliveryInYear
		cdtsData.DeliveryDecade = data.deliveryDecade
		
		return .OK(cdtsData)
	end	
	
	//https://cdtsapitst/SalesInvoice/Smr/1
	function Assoc GetSalesInvoice(Object prgCtx, Dynamic id, Dynamic tenant)
		
		string url = "/SalesInvoice/" + tenant + "/" + str.Format("%1", id)
		
		if(._isStub)
			Assoc testData
			testData.Id = id
			testData.InvoiceNumber = 12
			testData.InvoiceAmount = str.Format("%1", 39.406)
			testData.InvoiceDate = ._UTCStringToDate("2005-01-20T19:00:00+00:00")
			testData.DueDate = ._UTCStringToDate("2005-02-17T19:00:00+00:00")
			testData.Volume = 405760
			testData.TurnoverDate = ._UTCStringToDate("0001-01-01T00:00:00+00:00", true)
			testData.CargoValue = "15989378.5600"
			return .OK(testData)
		end
		
		Assoc res = ._GetJsonDataByUrl(prgCtx, url)
		if(!res.ok)
			return res
		end
		
		dynamic data = res.value
		Assoc cdtsData
		cdtsData.Id = data.id
		cdtsData.InvoiceNumber = data.invoiceNumber
		cdtsData.InvoiceAmount = data.invoiceAmount
		cdtsData.InvoiceDate = ._UTCStringToDate(data.invoiceDate)
		cdtsData.DueDate = ._UTCStringToDate(data.dueDate)
		cdtsData.Volume = data.volume
		cdtsData.TurnoverDate = ._UTCStringToDate(data.turnoverDate)
		cdtsData.CargoValue = data.cargoValue
		cdtsData.CompanyName = data.companyName
		
		return .OK(cdtsData)
	end	
	
	function Assoc _GetJsonDataByUrl(Object prgCtx, string url)
		
		string resultStr, baseUrl = ._preficsUrl + str.Format("%1", ._BaseUrl)
		Dynamic  jsonData, serviceRes = $KPOHR.Utils.HttpsRequest("", baseUrl + url, ._Login, ._Pass)
		
		if( !serviceRes.ok )
			._Logger.DebugLog( Str.Format("Error get request from: '%1', responce: '%2'", url, serviceRes))
			return serviceRes
		end
		
		resultStr = serviceRes.data	
		jsonData = web.fromJSON( resultStr )
		if(Type( jsonData ) == Assoc.AssocType || Type( jsonData ) == ListType)
			._Logger.DebugLog( Str.Format("Get Request from: '%1', responce: '%2'", url, serviceRes.data))
			return .OK(jsonData)
		end
		
		Assoc retVal = Assoc{ 'ok': FALSE, 'errMsg': resultStr }
		retVal.NotFound  = ._ContainsString(resultStr, "FileNotFoundException")
		._Logger.DebugLog( Str.Format("Error get request from: '%1', responce: '%2'", url, resultStr))
		return retVal
		
	end
	
	//for tests
	function void _SetDefaultSettings()
		//default
		if(!IsDefined(._BaseUrl) || ._BaseUrl == '')
			._BaseUrl = 'cdtsapitst'
		end
		
		if( !IsDefined(._Login) || ._Login == '')
			._Login = 'ECM'
		end
		
		if( !IsDefined(._Pass) || ._Pass == '')
			._Pass = '54634rhgdfh@$$dsfdJHKGK'
		end
		._Logger = $KPOMARKETING.Logger.New(Logging.LEVEL_DEBUG, "kpomarketing_cdts_integration")
	end
	
	function void _TestGetReplicationJournal()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		._SetDefaultSettings()
		Assoc res = .GetReplicationJournal(prgCtx, 2000)
		//Assoc res = .GetReplicationJournal(prgCtx, 100000000000000000)
		if(res.ok)
			echo( Str.Format("test GetReplicationJournal: %1", Length(res.value)))
		end
		echo("test GetReplicationJournal")
	end
	
	function void _TestGetAttachment()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		._SetDefaultSettings()
		Assoc res = .GetAttachment(prgCtx, 2804, 'Org')
		if(!res.ok)
			echo("test fail")
			return
		end
		echo("test GetAttachment")
	end
	
	function void _TestGetAcceptanceAct()
		._SetDefaultSettings()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .GetAcceptanceAct( prgCtx, 4553 )
		if(!res.ok)
			echo("test fail")
			return
		end
		echo("test GetAcceptanceAct")
	end
	
	function void _TestGetSalesInvoice()
		._SetDefaultSettings()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .GetSalesInvoice(prgCtx, 2603, 'Org')
		if(!res.ok)
			echo("test fail")
			return
		end	
		echo("test GetSalesInvoice")
	end
	
	function Boolean _ContainsString(string source, string search)
		Integer res = Str.Locate(source, search)
		return IsDefined(res)
	end
	
	function Date _UTCStringToDate(string dateVal, Boolean isOnlyDate = FALSE)
		
		if("0001-01-01T00:00:00+00:00" == dateVal)
			return undefined
		end
		
		Integer	offset = 0
		if(!isOnlyDate)
			offset = ( Date.Now() - Date.UTNow() )
		end	 
		return Date.StringToDate( dateVal, "%Y-%m-%dT%H:%M:%S" ) + offset
	end
	
end