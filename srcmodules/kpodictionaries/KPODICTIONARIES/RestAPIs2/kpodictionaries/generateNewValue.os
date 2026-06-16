package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object generateNewValue inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	override	String	fAction = "generateNewValue"
	
	override function List GetPrototypes()
		
		List	prototypes
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		dynamic data = $KPODICTIONARIES.MultyUtils.generateUniqueMValue(prgCtx)
		.result(self, "", (data) ? assoc{"ok" : true, "data" : data} : assoc{"ok" : false, "errMsg" : "Can't generate value."})
	end
end