package KPOFIN::AdminRequestHandlers::Settings::FinMN

public Object runAgentNow inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	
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
		
		manualAgent = OS.NewTemp( $KPOFIN.ArchiveAgent )
		
		result = manualAgent.Execute()
		
		OS.Delete( manualAgent )
		
		res.ok = result.ok
		res.errMsg = result.errMsg
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end
