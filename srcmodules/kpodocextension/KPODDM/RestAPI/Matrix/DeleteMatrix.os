package KPODDM::RestAPI::Matrix

public Object DeleteMatrix inherits KPODDM::RestAPI::RestAPIs2

	override 	String fAction = 'DeleteMatrix'
	
	override function List GetPrototypes()
		List prototypes = {}
		
		prototypes = {@prototypes, {'ID', IntegerType, 'ID of DDM Matrix', false}}
		
		return prototypes
	end
	
	override function Void SubclassExecute(ObjRef self)
		ObjRef prgCtx = self.fPrgCtx
		Integer ID = self.fEnvelope.ID != 'null' ? self.fEnvelope.ID : undefined
		
		Assoc result = $KPODDM.DDMUtils.DeleteDDM(prgCtx, ID)
		if !result.ok
			self.SetError(result.errMsg)
			return
		end
		
		self.fResult = result.value
	end
end