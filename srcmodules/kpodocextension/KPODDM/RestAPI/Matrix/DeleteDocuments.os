package KPODDM::RestAPI::Matrix

public Object DeleteDocuments inherits KPODDM::RestAPI::RestAPIs2

	override 	String fAction = 'DeleteDocuments'
	
	override function List GetPrototypes()
		List prototypes = {}
		
		prototypes = 	{@prototypes, 
							{'DDMID', IntegerType, 'ID of DDM Matrix', false},
							{'documents', ListType, 'List ID of DDM Document', true},
							{'deleteAll', BooleanType, 'Flag of deleting all matrix documents', true}
						}

		
		return prototypes
	end
	
	override function Void SubclassExecute(ObjRef self)
		ObjRef prgCtx = self.fPrgCtx
		Integer DDMID = self.fEnvelope.DDMID != 'null' ? self.fEnvelope.DDMID : undefined
		List documents = self.fEnvelope.documents != 'null' ? self.fEnvelope.documents : {}
		Boolean deleteAll= self.fEnvelope.deleteAll != 'null' ? self.fEnvelope.deleteAll : false
		Assoc result = $KPODDM.DDMUtils.DeleteDDMDocuments(prgCtx, DDMID, documents, deleteAll)
		if ( !result.ok )
			self.SetError(result.errMsg)
		else
			self.fResult = result.value
		end
	end
end
