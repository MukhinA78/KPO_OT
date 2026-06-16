package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object saveCascadeStructure inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "saveCascadeStructure"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = {@prototypes,
			{'dict_id', IntegerType, 'Dictionary id', true, undefined},
			{'json_data', StringType, 'JSON Data', true, undefined}}
		return prototypes 
	end
	
	override function void SubclassExecute( ObjRef self )
		
		.result(self, "", $KPODICTIONARIES.Utils.SaveCascadeStructure(self.fPrgCtx, self.fEnvelope.dict_id, self.fEnvelope.json_data))
	end
end