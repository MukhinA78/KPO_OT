package KPOFIN::Utils

public object PDFUtils inherits KPOFIN::KpofinRoot
	
	public function Assoc readESFNumber(String filePath)
		
		JavaObject wsClient = JavaObject.New("ru.kpopackage.PDFCheck", {})
		if IsError(wsClient)
			return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + Str.String(wsClient) }
		end 
		
		Dynamic jRes = wsClient.InvokeMethod("getESFNumbers", {filePath})
		if IsError(jRes)
			return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + Str.String(jRes) }
		end
		
		if (!jRes.ok)
			return Assoc{"ok":false, "errMsg":"Error reading ESF number from file." }
		end
		
		List esFsDataKeys = assoc.keys(jRes.data)
		String esfNumber = jRes.data.(esFsDataKeys[1])
		
		return Assoc{"ok":true, "data":esfNumber}
	end
end
