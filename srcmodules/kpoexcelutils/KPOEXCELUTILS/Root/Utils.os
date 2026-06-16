package KPOEXCELUTILS::Root

public object Utils inherits KPOEXCELUTILS::KpoexcelutilsRoot
	
	public function Assoc getOtcsUrl(Object prgCtx)
		
		assoc res
		dynamic dbr = $LLAgent.Utils.ConfigLoad(prgCtx.fDBConnect.fConnection, 100)
		res.ok = true
		res.otcsUrl = dbr.URL
		
		return res
	end
	
	function String newUUID()
		
		dynamic joUID = JavaObject.InvokeStaticMethod("java.util.UUID", "randomUUID", {})
		string uuid = joUID.InvokeMethod("toString", {})
		
		return uuid
	end
	
	function void test()
		
		/*
		assoc actionRes
		object fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
		actionRes = fileReader.openFile("C:\Temp\TestExcel.xlsx")
		actionRes = fileReader.readNextRow()
		actionRes = fileReader.readNextRow()
		echo(actionRes)
		fileReader.closeFile()
		OS.Delete(fileReader) */
		
		echo('Hello OpenText')
	end
	
end
