package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetPrimaryDicts inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "getPrimaryDicts"
	
	override function List GetPrototypes()
		
		List	prototypes
		prototypes = {@prototypes, {'dict_id', IntegerType, 'DictID', true, undefined}}
		
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		.result(self, "",
		$KPODICTIONARIES.CascadeUtils.getPrimaryDicts(
			self.fPrgCtx,
			self.fEnvelope.dict_id))
	end
end