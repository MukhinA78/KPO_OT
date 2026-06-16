package KPOCORRESPONDENCE::AdminRequestHandlers

public object StartAFEAgentNow inherits KPOCORRESPONDENCE::#'KPOCORRESPONDENCE AdminRequestHandler'#

	override	Boolean	fEnabled = TRUE
	/*
	* This is the method subclasses implement to provide their functionality.
	*
	* @param {Dynamic} ctxIn
	* @param {Dynamic} ctxOut
	* @param {Record} request
	*
	* @param {Dynamic} Undefined
	*/
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Assoc res = Assoc.CreateAssoc()
		res.ok = true
		res.errMsg = ""
		
		Assoc	result
		Object	manualAgent
		/*
		$resubmission.AgentLog( \
			Str.Format( [RESUBMISSION_AGENTLOG.ManualRunningOfTheFollowUpAgentBy], .fPrgCtx.USession().fUserName ), \
			UNDEFINED, UNDEFINED, UNDEFINED, UNDEFINED, FALSE)
		*/
		manualAgent = OS.NewTemp( $KPOCORRESPONDENCE.ChangePermissionsAFEAgent )
		
		result = manualAgent.Execute()
		
		OS.Delete( manualAgent )
		
		//result.nextUrl = .Url() + '?func=admin.index'
		
		//.fData = result
		
		res.value = result.value
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res) );
	end
end