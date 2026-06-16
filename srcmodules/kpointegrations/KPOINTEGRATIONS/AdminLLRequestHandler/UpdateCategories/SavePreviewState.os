package KPOINTEGRATIONS::AdminLLRequestHandler::UpdateCategories

public object SavePreviewState inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = true
	override	List	fPrototype = {
		{ 'type', StringType, 'Type', false },
		{ 'withCallBacks', BooleanType, 'withCallBacks', false },
		{ 'attrsData', StringType, 'attrsData', false },
		{ 'sql', StringType, 'sql', false }
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Assoc ret = $KPOINTEGRATIONS.UpgradeUtils.SavePreviewState(.PrgSession(), r.Type, r.withCallBacks, r.attrsData, r.sql)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
end
