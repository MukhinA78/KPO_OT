package KPODICTIONARIES::RestAPIs

public object kpodictionaries inherits RESTIMPL::RestAPIs
	
	override string fResource = 'kpodictionaries'
	override boolean fEnabled = true
	
	List fPrototypeGetAdditionalRegionsSettings = {{'type', IntegerType, 'type', false}}
	
	function Assoc GetAdditionalRegionsSettings(Object prgCtx, Record r)
		
		Dynamic	data
		
		if (r.type == 1)
			data = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PMEDOCSDICTIONARYS', 'MultiDictRegionsSettings')
		else
			data = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PMEDOCSDICTIONARYS', 'MultiDictRegionsIndexingSettings')
		end
		
		return Assoc{"ok":true, "errMsg":"", "statusCode": 200, "data":Assoc{"ok":true, "data":data}}
	end
end