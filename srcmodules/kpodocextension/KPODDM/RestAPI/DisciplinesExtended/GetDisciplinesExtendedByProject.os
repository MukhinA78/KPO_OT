package KPODDM::RestAPI::DisciplinesExtended

public Object GetDisciplinesExtendedByProject inherits KPODDM::RestAPI::RestAPIs2

override 	String fAction = 'GetDisciplinesExtendedByProject'
	
	override function List GetPrototypes()
		List Prototypes = {}
		
		prototypes = {@prototypes, {'ID', IntegerType, 'ID of project', true}}
		
		return Prototypes
	end
	
	override function Void SubclassExecute(ObjRef self)
		ObjRef prgCtx = self.fPrgCtx
		Integer ID = self.fEnvelope.ID != 'null' ? self.fEnvelope.ID : undefined
		Assoc result = $KPODDM.DisciplinesExtendedUtils.GetDisciplinesExtendedByProject(prgCtx, ID)
		if ( !result.ok )
			self.SetError(result.errMsg)
		else
			self.fResult = result.value
		end
	end
end
