package KPOINTEGRATIONS::AdminLLRequestHandler::UpdateCategories

public object UpdateCategoriesProcess inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = true
	override	List	fPrototype = {
		{'Data', ListType, 'Data', false},
		{'Type', StringType, 'Type', false},
		{'withCallBacks', BooleanType, 'WithCallBacks', false},
		{'attrsData', StringType, 'attrsData', false},
		{'queui_id', IntegerType, 'Type', true}
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Assoc ret = $KPOINTEGRATIONS.UpgradeUtils.UpdateCategoriesProcess(.PrgSession(), r.data, r.Type, r.withCallBacks, r.attrsData)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
end
