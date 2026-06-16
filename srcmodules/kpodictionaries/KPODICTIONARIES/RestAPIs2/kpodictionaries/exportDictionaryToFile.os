package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object exportDictionaryToFile inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "exportDictionaryToFile"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{'dict_id', IntegerType, 'Dictionary id', true, undefined}
		}
		return prototypes 
	end
	
	override function void SubclassExecute(ObjRef self)
		
		assoc res = $KPODICTIONARIES.Utils.exportDictionaryToFile(self.fPrgCtx, self.fEnvelope.dict_id)
		if (res.ok)
			.WebFileBytes(this.fRequest.ctxOut, res.data.filePath, "application/octet-stream", res.data.newFileName)
		end
		.result(self, "", res)
	end
end