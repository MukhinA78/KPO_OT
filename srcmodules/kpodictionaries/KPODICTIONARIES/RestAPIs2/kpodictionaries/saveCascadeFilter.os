package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object saveCascadeFilter inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "saveCascadeFilter"
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = { @prototypes, {'json_data', StringType, 'JSON Data', true, undefined}}
		return prototypes 
	end
	
	override function void SubclassExecute(ObjRef self)
		
		.result(self, "", $KPODICTIONARIES.Utils.saveCascadeFilters(self.fPrgCtx, self.fEnvelope.json_data))
	end
end