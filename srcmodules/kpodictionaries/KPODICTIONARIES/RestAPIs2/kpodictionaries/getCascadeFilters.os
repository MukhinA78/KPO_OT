package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object getCascadeFilters inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "getCascadeFilters"
	
	override function List GetPrototypes()
		
		List	prototypes
		prototypes = {@prototypes,
			{'primary_dict_id', IntegerType, 'primary_dict_id', true, undefined},
			{'secondary_dict_id', IntegerType, 'secondary_dict_id', true, undefined}}
		
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		.result(self, "",
		$KPODICTIONARIES.Utils.GetCascadeFilters(
			self.fPrgCtx,
			self.fEnvelope.primary_dict_id,
			self.fEnvelope.secondary_dict_id))
	end
end