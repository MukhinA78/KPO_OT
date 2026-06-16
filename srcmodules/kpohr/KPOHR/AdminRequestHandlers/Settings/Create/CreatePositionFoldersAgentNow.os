package KPOHR::AdminRequestHandlers::Settings::Create

public object CreatePositionFoldersAgentNow inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Assoc res = Assoc.CreateAssoc()
		res.ok = true
		res.errMsg = ""
		res.value = "Agent executed!"
		Assoc	result
		Object	manualAgent
		
		manualAgent = OS.NewTemp( $KPOHR.CreatePositionFoldersAgent )
		
		result = manualAgent.Execute()
		
		OS.Delete( manualAgent )
		
		res.ok = result.ok
		res.errMsg = result.errMsg
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res) )
	end
end
