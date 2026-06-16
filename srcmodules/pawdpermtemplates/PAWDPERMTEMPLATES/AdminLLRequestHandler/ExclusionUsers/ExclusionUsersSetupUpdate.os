package PAWDPERMTEMPLATES::AdminLLRequestHandler::ExclusionUsers

public object ExclusionUsersSetupUpdate inherits SSCOMMON::AdminRequestHandlers::AgentScheduleSetup
	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'PAWDPERMTEMPLATES'
	
override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		Dynamic res
		Assoc		retVal
		retVal.ok = true
		retVal.errMsg = undefined
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Object		uSession 	= prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		.fAgentID = $PAWDPERMTEMPLATES.ExclusionUsersAgent.fAgentID
		.fLogFile = $PAWDPERMTEMPLATES.ExclusionUsersAgent.fLogFile
		.fUserID = $PAWDPERMTEMPLATES.ExclusionUsersAgent.fUserID
		//Assoc		settings
		//settings.RootFolder 	= Str.StringToInteger(request.rootfolder_ID)
		//settings.TemplateFolder 	= Str.StringToInteger(request.templatefolder_ID)
		//settings.ExtendedLog	= IsFeature( request, 'ExtendedLog' ) ? true : false
		
		//res = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'kpohr', 'CreatePositionFoldersAgent', settings )
		
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Settings not saved"
		end
		
		// make sure the Agent subsystem is enabled
		if $AgentEnabled
			._SaveSchedule( capiSession, request, .fAgentID, .fUserID )
		else
			.fError = [resubmission_Error.TheAgentSubsystemIsNotCurrentlyEnabled]
		end
	
		if IsUndefined( .fError )
			.fLocation = request.nextURL
		end
		return Undefined
	end
end

