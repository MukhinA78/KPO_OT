package KPODDM::RestAPI::DisciplinesExtended

public Object GetDisciplinesForMatrix inherits KPODDM::RestAPI::RestAPIs2

	override 	String fAction = 'GetDisciplinesForMatrix'
	
	override function List GetPrototypes()
		List prototypes = {}
		
		prototypes = 	{@prototypes, 
							{'ID', IntegerType, 'ID of DDM Matrix', false}
						}
		
		return prototypes
	end
	
	override function Void SubclassExecute(ObjRef self)
		ObjRef prgCtx = self.fPrgCtx
		Integer ID = self.fEnvelope.ID != 'null' ? self.fEnvelope.ID : undefined
		Assoc result = $KPODDM.DisciplinesExtendedUtils.GetDisciplinesForDDM(prgCtx, ID)
		if ( !result.ok )
			self.SetError(result.errMsg)
		else
			self.fResult = result.value
		end
	end
end
