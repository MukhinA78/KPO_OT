package KPODDM::RestAPI::DisciplinesExtended

public Object GetDisciplineExtendedData inherits KPODDM::RestApi::RestAPIs2
	
	override 	String fAction = 'GetDisciplineExtendedData'
	
	override function List GetPrototypes()
		List prototypes = {}
		
		prototypes = {@prototypes, {'ID', IntegerType, 'ID of Discipline', false}}
		
		return prototypes
	end
	
	override function Void SubclassExecute(ObjRef self)
		ObjRef prgCtx = self.fPrgCtx
		Integer ID = self.fEnvelope.ID != 'null' ? self.fEnvelope.ID : undefined
		Assoc result = $KPODDM.DisciplinesExtendedUtils.GetDisciplineExtended(prgCtx, ID)
		if ( !result.ok )
			self.SetError(result.errMsg)
		else
			self.fResult = result.value
		end
	end
end