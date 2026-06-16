package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object SaveValue inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	override	String	fAction = "SaveValue"
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = {
			@prototypes,
			{'pkValue', IntegerType, 'pkValue', true}, \
			{'pk', StringType, 'Primary key', true}, \
			{'Data', StringType, 'Record data', true}}
			
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		assoc	res = $KPODICTIONARIES.Utils.SaveValueToDictionary(prgCtx, Web.FromJSON(self.fEnvelope.data), self.fEnvelope.pk, self.fEnvelope.pkValue)
		.result(self, "", res)
	end
end