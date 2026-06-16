package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetDictionaryColumns inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	override	String	fAction = "GetDictionaryColumns"
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = {@prototypes,
			{'dict_id'		, IntegerType	, 'Dictionary id'	, true	, undefined},
			{'dict_table'	, StringType	, 'Table name'		, false	, undefined},
			{'pk'			, StringType	, 'Table PK'		, false	, undefined}}
		return prototypes 
	end
	
	override function void SubclassExecute(ObjRef self)
		
		assoc	colData = $KPODICTIONARIES.CSUIUItils.getDictionaryColumns(self.fPrgCtx, self.fEnvelope.dict_id, self.fEnvelope.pk)
		
		.result(self, "", colData)
	end
end