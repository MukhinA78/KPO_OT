package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object SaveDictionaryStructure inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "SaveDictionaryStructure"
	
	override function List GetPrototypes()
		
		List	prototypes
		prototypes = {@prototypes, {'DictData', StringType, 'DictData', true, undefined}}
		
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		.result(self, "",
		$KPODICTIONARIES.Utils.SaveDictionaryStructure(
			self.fPrgCtx,
			self.fEnvelope.DictData))
	end
end