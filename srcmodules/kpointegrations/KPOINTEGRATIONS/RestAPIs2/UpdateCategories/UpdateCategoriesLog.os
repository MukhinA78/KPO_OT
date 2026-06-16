package KPOINTEGRATIONS::RestAPIs2::UpdateCategories

public Object UpdateCategoriesLog inherits KPOINTEGRATIONS::RestAPIs2::UpdateCategories::RestAPIs2
	
	override	String	fAction = "UpdateCategoriesLog"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = {
			@prototypes,
			{'currentPage', IntegerType, 'currentPage', true},
			{'countRecordOnPage', IntegerType, 'countRecordOnPage', true},
			{'status', IntegerType, 'status', true}
		}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		integer	countRecordOnPage = ( self.fEnvelope.countRecordOnPage ) ? self.fEnvelope.countRecordOnPage : 20
		integer startRow = 1, endRow = countRecordOnPage
		endRow = (self.fEnvelope.currentPage) ? self.fEnvelope.currentPage * countRecordOnPage : 20
		startRow = (self.fEnvelope.countRecordOnPage) ? endRow - countRecordOnPage : 1
		
		Assoc ret = $KPOINTEGRATIONS.UpgradeUtils.getUpdateCategoriesLog(self.fPrgCtx, startRow, endRow, countRecordOnPage, self.fEnvelope.currentPage, self.fEnvelope.status)
		.result(self, ret)
	end
end
