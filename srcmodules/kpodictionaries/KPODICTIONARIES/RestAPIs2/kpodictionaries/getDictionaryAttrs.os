package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object getDictionaryAttrs inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "getDictionaryAttrs"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
			{'dict_id', IntegerType, 'Dictionary id', true, undefined}}
		
		return prototypes 
	end
	
	override function void SubclassExecute( ObjRef self )
		
		.result(self, "", $KPODICTIONARIES.Utils.GetDictionaryAttrs(self.fPrgCtx, self.fEnvelope.dict_id))
	end
end