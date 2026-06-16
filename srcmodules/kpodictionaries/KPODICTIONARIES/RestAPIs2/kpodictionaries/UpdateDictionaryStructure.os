package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object UpdateDictionaryStructure inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "UpdateDictionaryStructure"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = {@prototypes,
			{'dict_id', IntegerType, 'dictId', true, undefined},
			{'DictData', StringType, 'DictData', true, undefined},
			{'OldDictData', StringType, 'OldDictData', true, undefined}}
		
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		.result(self, "",
		$KPODICTIONARIES.Utils.UpdateDictionaryStructure(
			self.fPrgCtx,
			self.fEnvelope.dict_id,
			self.fEnvelope.DictData,
			self.fEnvelope.OldDictData))
	end
end