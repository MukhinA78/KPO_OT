package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetPermissionsForRecord inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "GetPermissionsForRecord"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = {@prototypes,
			{'dictId', IntegerType, 'dictId', true, undefined},
			{'recordId', IntegerType, 'recordId', true, undefined}}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		
		Assoc res = $KPODICTIONARIES.Utils.GetDictionaryPermissions( prgCtx, self.fEnvelope.dictId, self.fEnvelope.recordId )
		.result(self, "", res)
	end
end