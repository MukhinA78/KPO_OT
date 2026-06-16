package KPOMARKETING::AdminLLRequestHandler::CDTSIntegration

public Object CDTSIntegrationSaveSettings inherits KPOMARKETING::AdminLLRequestHandler::KPOMarketingAdminRequestHandler

	override	Dynamic	fHTMLFile = 'CDTSIntegration/settings.html'
	public		Dynamic	fIntDate
	public		Dynamic fLastIdSuccess
	public		Dynamic fBaseUrl
	
	public		Dynamic fCDTSUserName
	public		Dynamic fCDTSPassword
	public		Dynamic fRecipientName
	public		Dynamic fRecipientID
	public		Dynamic fCDTSIntLogOn
	public		Dynamic fCDTSIntRepeatPeriod
	public		Dynamic fRecipientEmail
	
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Dynamic		result
		Assoc 		settings
		
		settings.UserName = request.CDTSUserName
		.fCDTSUserName = request.CDTSUserName
		settings.Password = request.CDTSPassword
		.fCDTSPassword = request.CDTSPassword
		settings.RecipientName = request.NotifRecipient_Name
		.fRecipientName = request.NotifRecipient_Name
		settings.RecipientID = request.NotifRecipient_ID
		.fRecipientID = request.NotifRecipient_ID
		
		if ( IsError( request.CDTSIntLogOn ) )
			settings.DebugLogOn = false
			.fCDTSIntLogOn = false
		else
			settings.DebugLogOn = true
			.fCDTSIntLogOn = true
		end
		
		settings.RepeatPeriod = request.CDTSIntRepeatPeriod
		.fCDTSIntRepeatPeriod = request.CDTSIntRepeatPeriod
		settings.SupportEmail = request.RecipientEmail
		.fRecipientEmail = request.RecipientEmail
		settings.BaseUrl = request.BaseUrl
		.fBaseUrl = request.BaseUrl
		
		result = CAPI.IniPut( .fprgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsSettings_AttrName, settings )
		
		if IsError( result )
			.fError = "Error saving settings to the database."
		end
		
		//.fIntDate = CAPI.IniGet( .fPrgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsIntegrationDate_AttrName ) 
		.fIntDate = LLIAPI::SystemDataUtil.Get( .fPrgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsIntegrationDate_AttrName ) 
		//.fLastIdSuccess = CAPI.IniGet( .fPrgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsLastIdSuccessfullIntegration_AttrName )
		.fLastIdSuccess = LLIAPI::SystemDataUtil.Get( .fPrgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsLastIdSuccessfullIntegration_AttrName )
		
		return Undefined
	end
end
