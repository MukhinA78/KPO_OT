package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object PutValuesToMultiDictAttribute inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	override	String	fAction = "PutValuesToMultiDictAttribute"
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = {@prototypes,
			{'dict_id'			, IntegerType	, 'Dictionary id'	, false	, undefined},
			{'data'			, ListType		, 'Values'			, true	, undefined},
			{'attribute_value'	, IntegerType	, 'attribute value'	, true	, undefined},
			{'filtersSql'		, stringType	, 'filtersSql'		, true	, undefined},
			{'node_id'			, integerType	, 'Node ID'			, true	, undefined}}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		string filteredSql = self.fEnvelope.filtersSql
		assoc data = $KPODICTIONARIES.Utils.putValuesToMultiDictAttribute(
				prgCtx, 
				self.fEnvelope.dict_id, 
				self.fEnvelope.attribute_value,
				self.fEnvelope.data,
				filteredSql/*,
				self.fEnvelope.node_id*/)
		if !data.ok
			.result(self, "", data)
			return
		end
		
		if (self.fEnvelope.node_id)
			
			dapinode _node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, self.fEnvelope.node_id)
			if isError(_node)
				.result(self, "", assoc{"ok":false, "errMsg":Str.String(_node)})
				return
			end
			DAPI.TouchNode(_node)
		end
		
		.result(self, "", data) 
	end
end