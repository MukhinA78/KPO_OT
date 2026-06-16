package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetDictionaryDataForUI inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	override	String	fAction = "GetDictionaryDataForUI"
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = {@prototypes,
			{'dict_id'			, IntegerType	, 'Dictionary id'	, true	, undefined},
			{'dict_table'		, StringType	, 'Table name'		, false	, undefined},
			//{'filters'		, Assoc.AssocType	, 'filters'		, true	, undefined},
			{'pk'				, StringType	, 'Table PK'		, false	, undefined},
			{'page'			, IntegerType	, 'number page'		, true	, undefined},
			{'limit'			, IntegerType	, 'limit page'		, true	, undefined},
			{'attribute_value'	, IntegerType	, 'attribute value'	, true	, undefined}}
		return prototypes 
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		assoc res = $KPODICTIONARIES.Utils.getCurrentDictionaryDataForUI(
			prgCtx, assoc{
				"cascadeParemeters": (isFeature(self.fEnvelope, "cascadeParemeters")) ? self.fEnvelope.cascadeParemeters : undefined,
				"currentDictionaryID": (isFeature(self.fEnvelope, "dict_id")) ? self.fEnvelope.dict_id : undefined,
				"filtersData": (isFeature(self.fEnvelope, "filtersData")) ? self.fEnvelope.filtersData : undefined,
				"cascadeAttrsParemeters": (isFeature(self.fEnvelope, "cascadeAttrsParemeters")) ? self.fEnvelope.cascadeAttrsParemeters : undefined,
				"sort": (isFeature(self.fEnvelope, "sort")) ? self.fEnvelope.sort : undefined,
				"IsAttribute": (isFeature(self.fEnvelope, "IsAttribute")) ? self.fEnvelope.IsAttribute : undefined,
				"IsSearch": (isFeature(self.fEnvelope, "IsSearch")) ? self.fEnvelope.IsSearch : undefined,
				"page": (isFeature(self.fEnvelope, "page")) ? self.fEnvelope.page : undefined,
				"limit": (isFeature(self.fEnvelope, "limit")) ? self.fEnvelope.limit : undefined
			}, "/otcs/cs.exe")
				
		.result( self, "", assoc{"ok":true, "data":res}) 
	end
end