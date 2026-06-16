package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object RemoveValuesToMultiDictAttribute inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	override	String	fAction = "RemoveValuesToMultiDictAttribute"
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = {@prototypes,
			{'dict_id'			, IntegerType	, 'Dictionary id'	, false	, undefined},
			{'attribute_value'	, IntegerType	, 'attribute value'	, true	, undefined},
			{'filtersSql'		, stringType	, 'filtersSql'		, true	, undefined},
			{'data'				, listType		, 'Values'			, true	, undefined}}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		assoc data
		if(self.fEnvelope.data && Length(self.fEnvelope.data) > 0)
			
			data = $KPODICTIONARIES.Utils.deleteAttrMultiValue(
				prgCtx, 
				self.fEnvelope.dict_id,
				self.fEnvelope.attribute_value,
				self.fEnvelope.data) 
		else
			
			data = $KPODICTIONARIES.Utils.deleteAllAttrMultiValue(
				prgCtx, 
				self.fEnvelope.dict_id,
				self.fEnvelope.attribute_value,
				self.fEnvelope.filtersSql) 
		end
		.result(self, "", data)
	end
end