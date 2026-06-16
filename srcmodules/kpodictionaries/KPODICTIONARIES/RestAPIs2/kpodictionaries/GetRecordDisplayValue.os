package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetRecordDisplayValue inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override String fAction = "GetRecordDisplayValue"
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = {@prototypes,
			{'dictionaryID', IntegerType, 'Dictionary id', true, undefined},
			{'id', IntegerType, 'Record id', true, undefined},
			{'dictionaryTableName', StringType, 'Dictionary table name', true, undefined},
			{'currentPrimaryKey', StringType, 'Primary key', true, undefined},
			{'tableFieldName', StringType, 'TableFieldName', true, undefined}}
			
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		ObjRef prgCtx = self.fPrgCtx
		assoc res = $KPODICTIONARIES.Utils.GetAttrDisplayValue(
			prgCtx, self.fEnvelope.dictionaryID,
			self.fEnvelope.id, self.fEnvelope.dictionaryTableName,
			self.fEnvelope.currentPrimaryKey,
			isFeature(self.fEnvelope, "tableFieldName") ? self.fEnvelope.TableFieldName : undefined)
		
		.result(self, "", (res.ok) ? assoc{"ok" : true, "data" : res.value} : assoc{"ok" : false, "errMsg":res.errMsg})
	end
end