package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object GetSubtypes inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record request)
		
		Dynamic		item
		RecArray	allObjectSubtypes = $WebReports.WebReportsUtils.GetSubtypes()
		
		RecArray returnData = RecArray.Create({"Img", "ID", "Name"})
		if (length(allObjectSubtypes) > 0)
			
			Dynamic	STData = allObjectSubtypes
			for item in STData
				
				dynamic wN = $WEBNODE.Webnodes.GetItem(item.subtype)
				string gfPath = wN.GIF()
				RecArray.AddRecord(returnData, {"<img src='" + gfPath + "'>", wN.fSubtype, item.Name})
			end
			
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(Assoc{"ok":true,"errMsg":"", "data": returnData}))
		else
			
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(Assoc{"ok":false,"errMsg":"SubTypes can't be find.", "data": undefined}))
		end
	end
end