package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object getMainDictionaries inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "getMainDictionaries"
	
	override function List GetPrototypes()
		
		List	prototypes
		prototypes = {@prototypes, {'dict_id', IntegerType, 'dictId', true, undefined}}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		.result(self, "",
		$KPODICTIONARIES.Utils.GetMainDictionaries(
			self.fPrgCtx,
			self.fEnvelope.dict_id))
	end
end