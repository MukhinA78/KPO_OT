package KPODDM::RestAPI::DisciplinesExtended

public Object UpdateDisciplineExtended inherits KPODDM::RestAPI::RestAPIs2
	
	override 	String fAction = 'UpdateDisciplineExtended'
	
	override function List GetPrototypes()
		List prototypes = {}
		
		prototypes = 	{@prototypes, 
							{'ID', IntegerType, 'ID of Discipline', false},
							{'data', StringType, 'JSON data for discipline', false}
						}
		
		return prototypes
	end
	
	override function Void SubclassExecute(ObjRef self)
		ObjRef prgCtx = self.fPrgCtx
		Integer ID = self.fEnvelope.ID != 'null' ? self.fEnvelope.ID : undefined
		String dataJSON = self.fEnvelope.data != 'null' ? self.fEnvelope.data : ''
		Dynamic data = Web.FromJSON(dataJSON)
		if (isError(data))
			self.SetError(data)
			return
		end
		
		Assoc result = $KPODDM.DisciplinesExtendedUtils.UpdateDisciplineExtended(prgCtx, ID, data)
		if ( !result.ok )
			self.SetError(result.errMsg)
		else
			self.fResult = result.value
		end
	end
end
