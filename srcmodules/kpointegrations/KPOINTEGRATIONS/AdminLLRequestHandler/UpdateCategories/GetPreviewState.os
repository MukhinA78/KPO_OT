package KPOINTEGRATIONS::AdminLLRequestHandler::UpdateCategories

public object GetPreviewState inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Assoc ret = $KPOINTEGRATIONS.UpgradeUtils.GetPreviewState(.PrgSession())
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(ret))
	end
end
