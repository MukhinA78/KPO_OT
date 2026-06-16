package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetDictionaryStructure inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "GetDictionaryStructure"
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = {@prototypes, {'dict_id'	, IntegerType	, 'Dictionary id'	, false	, undefined}}
		
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		assoc	res = $KPODICTIONARIES.Utils.GetCurrentDictionaryStructure(prgCtx, self.fEnvelope.dict_id)
		.result(self, "", res)
	end
end