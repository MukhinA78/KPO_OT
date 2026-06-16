package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object DelPermissionsForRecord inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "DelPermissionsForRecord"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = {@prototypes,
			{'dictId', IntegerType, 'dictId', true, undefined},
			{'recordId', IntegerType, 'recordId', true, undefined},
			{'roleID', IntegerType, 'roleID', true, undefined}
		}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		.result(self, "", $KPODICTIONARIES.Utils.DelDictionaryPermissions(self.fPrgCtx, self.fEnvelope.dictId, self.fEnvelope.recordId, self.fEnvelope.roleId))
	end
end