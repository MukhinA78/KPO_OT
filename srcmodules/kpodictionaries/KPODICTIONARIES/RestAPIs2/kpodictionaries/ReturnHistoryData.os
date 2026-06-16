package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object ReturnHistoryData inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "ReturnHistoryData"
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = {@prototypes, {'attribute_value'	, IntegerType	, 'attribute value'	, true	, undefined}}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		assoc data = $KPODICTIONARIES.Utils.returnHistoryData(
				prgCtx,
				self.fEnvelope.attribute_value )
		.result(self, "", data)
	end
end