package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object importDictionaryDataFromFile inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "importDictionaryDataFromFile"
	
	override function List GetPrototypes()
		
		List	prototypes
		prototypes = { @prototypes,
			{'base64content', StringType, 'document', true, undefined},
			{'fileName', StringType, 'document', true, undefined},
			{'header', StringType, 'DictionaryData', true, undefined}}
		return prototypes 
	end
	
	override function void SubclassExecute(ObjRef self)
		
		List parts = Str.Elements(self.fEnvelope.base64content, ";") 
		List parts2 = Str.Elements(parts[2], ",")
		Bytes data = Bytes.FromBase64(parts2[2])
		Assoc header = Web.FromJSON(self.fEnvelope.header)
		
		dynamic sysParams = this.fRequest.("LLSYSPARAMS_ASSOC")
		String dir = $Kernel.SystemPreferences.GetPathGeneral('UploadDirectory', sysParams.("_uploadPath"))
		String filePath = dir + self.fEnvelope.fileName
		File.Create(filePath)
		File f = File.Open(filePath, File.WriteBinMode)
		File.WriteBytes(f, data)
		File.Close(f)
		
		assoc res = $KPODICTIONARIES.ImportUtils.importDictionaryDataFromFile(self.fPrgCtx, header, filePath)
		File.Delete(f)
		.result(self, "", res)
	end
end