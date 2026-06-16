package KPODDM::RestAPI::Matrix

public Object DeleteDocument inherits KPODDM::RestAPI::RestAPIs2

	override 	String fAction = 'DeleteDocument'
	
	override function List GetPrototypes()
		List prototypes = {}
		
		prototypes = 	{@prototypes, 
							{'DDMID', IntegerType, 'ID of DDM Matrix', false},
							{'ID', IntegerType, 'ID of DDM Document', false}
						}
		
		return prototypes
	end
	
	override function Void SubclassExecute(ObjRef self)
		ObjRef prgCtx = self.fPrgCtx
		Integer ID = self.fEnvelope.ID != 'null' ? self.fEnvelope.ID : undefined
		Integer DDMID = self.fEnvelope.DDMID != 'null' ? self.fEnvelope.DDMID : undefined
		Assoc result = $KPODDM.DDMUtils.DeleteDDMDocument(prgCtx, DDMID, ID)
		if ( !result.ok )
			self.SetError(result.errMsg)
		else
			self.fResult = result.value
		end
	end
end
