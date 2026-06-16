package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object AddPermission inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "AddPermission"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = {@prototypes,
			{'dictId', IntegerType, 'dictId', true, undefined},
			{'recordId', IntegerType, 'recordId', true, undefined},
			{'roleID', IntegerType, 'roleID', true, undefined},
			{'roleName', StringType, 'roleName', true, undefined}
		}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		.result(self, "",
			$KPODICTIONARIES.Utils.AddPermission(
				self.fPrgCtx,
				self.fEnvelope.dictId,
				self.fEnvelope.recordId,
				self.fEnvelope.roleId,
				self.fEnvelope.roleName))
	end
end