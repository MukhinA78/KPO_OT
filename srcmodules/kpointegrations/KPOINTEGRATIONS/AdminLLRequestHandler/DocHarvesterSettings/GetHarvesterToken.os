package KPOINTEGRATIONS::AdminLLRequestHandler::DocHarvesterSettings

public object GetHarvesterToken inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = {{ 'ClientID', StringType, 'ClientID', false }}
	
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r)
		
		Object		prgCtx	 = .PrgSession()
		
		Dynamic harvesterSettings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'KPOINTEGRATION', 'DOCHARVESTERSETTINGS')
		
		if !(harvesterSettings && length(harvesterSettings.clients) > 0)
			
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(assoc{"ok":false, "errMsg":"No settings fo Harvester"}))
		end
		
		Dynamic client
		String password = ""
		for client in harvesterSettings.clients
			
			if (r.ClientID == client.id)
				password = client.password
				break
			end
		end
		
		if (password == "")
			
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(assoc{"ok":false, "errMsg":"No configured password for this client"}))
		end
		
		assoc tokenData = $KPOINTEGRATIONS.HarvesterUtils.getAuthToken(prgCtx, harvesterSettings.harvesterURL + "/token", r.ClientID, password)
		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(tokenData))
	end
end
