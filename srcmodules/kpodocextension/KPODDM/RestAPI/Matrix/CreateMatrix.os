package KPODDM::RestAPI::Matrix

public Object CreateMatrix inherits KPODDM::RestAPI::RestAPIs2

	override 	String fAction = 'CreateMatrix'
	
	override function List GetPrototypes()
		List prototypes = {}
		
		prototypes = 	{@prototypes, 
							{'data', StringType, 'JSON data for matrix', false}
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
		
		result = $KPODDM.DDMUtils.CreateDDM(prgCtx, result.value.data)
		if !result.ok
			self.SetError(result.errMsg)
			return
		end
			
		self.fResult = result.value
	end
	
	function Assoc Validate(ObjRef self)
		String dataJSON = self.fEnvelope.data != 'null' ? self.fEnvelope.data : ''
		Dynamic data = Web.FromJSON(dataJSON)
		if (isError(data))
			return $KPODDM.err(data)
		end
		
		if $KPODDM.isEmpty(data, 'ProjectID')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'ProjectID'})
		end
		if $KPODDM.isEmpty(data, 'ContractorID')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'ContractorID'})
		end
		if $KPODDM.isEmpty(data, 'ContractID')
			return $KPODDM.err([KPODDM_ERROR.RequiredFieldEmpty], {'ContractID'})
		end
		
		return $KPODDM.ok(assoc{"data": data})
	end
end