package KPODICTIONARIES::AdminRequestHandler

public object AdminRequestHandler inherits WEBADMIN::AdminLLRequestHandler
	
	override	String	fFuncPrefix = 'kpodictionaries'
	
	function assoc ok(Dynamic ctxOut, dynamic data = undefined, string errMsg = "")
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(assoc{"ok" : true, "success" : true, "data" : data, "errMsg": errMsg}))
	end
	
	function assoc err(Dynamic ctxOut, string message)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(assoc{"ok" : false, "errMsg": message}))
	end
	
	function assoc _ok(dynamic data = undefined)
		
		return assoc{"ok" : true, "data" : data, "errMsg" : ""}
	end
	
	function assoc _err(string message)
		
		return assoc{"ok" : false, "data" : undefined, "errMsg" : message}
	end
end