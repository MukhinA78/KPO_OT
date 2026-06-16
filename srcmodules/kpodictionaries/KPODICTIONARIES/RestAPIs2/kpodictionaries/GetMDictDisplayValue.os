package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetMDictDisplayValue inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries

	override	String	fAction = "GetMDictDisplayValue"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = {@prototypes,
			{'dict_id'		, IntegerType	, 'Dictionary id'	, true	, undefined},
			{'dict_table'	, StringType	, 'Table name'		, false	, undefined},
			{'pk'			, StringType	, 'Table PK'		, false	, undefined},
			{'page'			, IntegerType	, 'number page'		, true	, undefined},
			{'limit'		, IntegerType	, 'limit page'		, true	, undefined},
			{'attribute_value'		, IntegerType	, 'attribute value'			, true	, undefined}}
		return prototypes 
	end
	
	override function void SubclassExecute(ObjRef self)
		
		assoc res = $KPODICTIONARIES.MultyUtils.GetMDictDisplayValue(\
				self.fPrgCtx, \
				self.fEnvelope.dict_id, \
				self.fEnvelope.attribute_value, \
				self.fEnvelope.pk)
		
		.result(self, "", res)
	end
end