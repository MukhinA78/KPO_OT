package KPOINTEGRATIONS::RestAPIs2::UpdateCategories

public Object UpdateCategoriesProcess inherits KPOINTEGRATIONS::RestAPIs2::UpdateCategories::RestAPIs2
	
	override	String	fAction = "UpdateCategoriesProcess"
	
	override function List GetPrototypes()
		List	prototypes
		prototypes = {
			@prototypes,
			{ 'Data', ListType, 'Data', true },
			{ 'Type', StringType, 'Type', true },
			{ 'WithCallBacks', StringType, 'Type', true },
			{ 'attrsData', StringType, 'attrsData', true },
			{ 'queui_id', StringType, 'Type', true }
		}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		Assoc ret = $KPOINTEGRATIONS.UpgradeUtils.UpdateCategoriesProcess(
			self.fPrgCtx,
			self.fEnvelope.Data,
			self.fEnvelope.Type,
			Str.StringToValue(self.fEnvelope.WithCallBacks),
			self.fEnvelope.attrsData,
			self.fEnvelope.queui_id)
		.result(self, ret)
	end
end
