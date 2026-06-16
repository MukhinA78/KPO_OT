package KPODDM::RestAPI::DisciplinesExtended

public Object DeleteDisciplineProjectUser inherits KPODDM::RestAPI::RestAPIs2

	override 	String fAction = 'DeleteDisciplineProjectUser'
	
	override function List GetPrototypes()
		List prototypes = {}
		
		prototypes = 	{@prototypes, 
							{'ID', IntegerType, 'ID of Discipline Extended Project ID', true},
							{'DisciplineID', IntegerType, 'ID of Discipline', true},
							{'ProjectID', IntegerType, 'ID of Project', true},
							{'UserID', IntegerType, 'ID of User', true}
						}
		
		return prototypes
	end
	
	override function Void SubclassExecute(ObjRef self)
		ObjRef prgCtx = self.fPrgCtx
		Integer ID = self.fEnvelope.ID != 'null' ? self.fEnvelope.ID : undefined
		Integer DisciplineID = self.fEnvelope.DisciplineID != 'null' ? self.fEnvelope.DisciplineID : undefined
		Integer ProjectID = self.fEnvelope.ProjectID != 'null' ? self.fEnvelope.ProjectID : undefined
		Integer UserID = self.fEnvelope.UserID != 'null' ? self.fEnvelope.UserID : undefined
		Assoc result = $KPODDM.DisciplinesExtendedUtils.DeleteDisciplinesExtendedUser( prgCtx, ID, DisciplineID, ProjectID, {UserID})
		if ( !result.ok )
			self.SetError(result.errMsg)
		else
			self.fResult = result.value
		end
	end
end
