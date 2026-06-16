package KPODDM::RestAPI::DisciplinesExtended

public Object CreateDisciplineProject inherits KPODDM::RestAPI::RestAPIs2

	override 	String fAction = 'CreateDisciplineProject'
	
	override function List GetPrototypes()
		List prototypes = {}
		
		prototypes = 	{@prototypes, 
							{'ProjectID', IntegerType, 'ID of Project', false},
							{'DisciplinesIDs', StringType, 'JSON array with IDs of Disciplines ([1,2,3,...]) or single int value (999)', false}
						}
		
		return prototypes
	end

	override function Void SubclassExecute(ObjRef self)
		ObjRef prgCtx = self.fPrgCtx
		
		Assoc result = .Validate(self)
		if !result.ok
			self.SetError(result.errMsg)
			return
		end
	
		result = $KPODDM.DisciplinesExtendedUtils.CreateDisciplinesExtendedProjects(prgCtx, result.value.DisciplinesIDs, result.value.ProjectID)
		if !result.ok
			self.SetError(result.errMsg)
			return
		end
			
		self.fResult = result.value
	end
	
	function Assoc Validate(ObjRef self)
		Integer ProjectID = self.fEnvelope.ProjectID != 'null' ? self.fEnvelope.ProjectID : undefined
		String DisciplinesIDsJSON = self.fEnvelope.DisciplinesIDs != 'null' ? self.fEnvelope.DisciplinesIDs : undefined
		
		Dynamic DisciplinesIDs = Web.FromJSON(DisciplinesIDsJSON)
		if isError(DisciplinesIDs)
			return $KPODDM.err(DisciplinesIDs)
		end
		
		if $KPODDM.isInteger(DisciplinesIDs) 
			DisciplinesIDs = {DisciplinesIDs}
		elseif $KPODDM.isList(DisciplinesIDs)
			DisciplinesIDs = $KPODDM.cleanList(DisciplinesIDs, IntegerType, /*uniqueOnly*/true)
			if $KPODDM.isEmpty(DisciplinesIDs)
				return $KPODDM.err([KPODDM_ERROR.ArgumentEmpty], {"DisciplinesIDs"})
			end
		else
			return $KPODDM.err([KPODDM_ERROR.ArgumentIntArrayOrSingleIntInvalidFormat], {"DisciplinesIDs"})
		end
		
		return $KPODDM.ok(assoc{"ProjectID": ProjectID, "DisciplinesIDs": DisciplinesIDs})
	end
end
