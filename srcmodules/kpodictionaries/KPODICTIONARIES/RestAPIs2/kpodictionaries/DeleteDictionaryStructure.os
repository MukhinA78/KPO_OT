package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object DeleteDictionaryStructure inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "DeleteDictionaryStructure"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = {@prototypes,
			{'dict_id', IntegerType, 'DictID', true, undefined},
			{'table_name', StringType, 'TableName', true, undefined}
		}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		.result(self, "",
			$KPODICTIONARIES.Utils.DeleteDictionary(
				self.fPrgCtx,
				self.fEnvelope.dict_id,
				self.fEnvelope.table_name))
	end
end