package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetDictionaryFieldsForUI inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	override	String	fAction = "GetDictionaryFieldsForUI"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = {
			@prototypes,
			{'pkValue', StringType, 'pkValue', true}, \
			{'pk', StringType, 'Primary key', true}, \
			{'dictID', IntegerType, 'dictID', true}, \
			{'dictTableName', StringType, 'dictTableName', true}}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		assoc	res = $KPODICTIONARIES.Utils.GetDictionaryFieldsForUI(
			prgCtx, self.fEnvelope.dictID, self.fEnvelope.pk, self.fEnvelope.pkValue, self.fEnvelope.dictTableName)
		.result(self, "", res)
	end
end