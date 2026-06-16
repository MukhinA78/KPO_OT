package SSCOMMON::AdminRequestHandlers

public Object AssocToJsonProcess inherits SSCOMMON::SSCommonAdminLLRequestHandler
	override	Boolean	fEnabled = 	true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		
		
		
		Dynamic		rawAssoc	=	r.AssocArea
		
		Assoc		result = Assoc{ "ok" : false, "errMsg" : "Can`t convert assoc to json!", "value":Undefined }
		result.value = Str.StringToValue(rawAssoc)
		if IsDefined(result.value)
			//result.value = $SSCOMMON.Utils.toJSON( result.value )
			result.ok  = true
		end
		String resultStr = $SSCOMMON.Utils.toJSON( result )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
