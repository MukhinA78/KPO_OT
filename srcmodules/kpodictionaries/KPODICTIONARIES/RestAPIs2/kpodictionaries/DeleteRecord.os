package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object DeleteRecord inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "DeleteRecord"
	
	override function List GetPrototypes()
		
		List	prototypes
		prototypes = {@prototypes,
			{'dictTableName', StringType, 'dictTableName', true, undefined},
			{'pk', StringType, 'pk', true, undefined},
			{'recordId', StringType, 'recordId', true, undefined}
		}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		Assoc res = $KPODICTIONARIES.Utils.DeleteRecordOfDictionary(
			self.fPrgCtx, self.fEnvelope.dictTableName, self.fEnvelope.pk, self.fEnvelope.recordId)
		
		.result(self, "", res)
	end
end