package  KPOMARKETING::AdminLLRequestHandler::CDTSIntegration

public Object CDTSIntegrationSettings inherits KPOMARKETING::AdminLLRequestHandler::KPOMARKETINGAdminRequestHandler

	override	Dynamic	fHTMLFile = 'CDTSIntegration/settings.html'
	public		Dynamic fBaseUrl
	public		Dynamic fIntDate
	public		Dynamic fLastIdSuccess
	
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
		
		//.fIntDate = CAPI.IniGet( .fPrgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsIntegrationDate_AttrName )
		.fIntDate = LLIAPI::SystemDataUtil.Get( .fPrgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsIntegrationDate_AttrName )
		//.fLastIdSuccess = CAPI.IniGet( .fPrgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsLastIdSuccessfullIntegration_AttrName )
		.fLastIdSuccess = LLIAPI::SystemDataUtil.Get( .fPrgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsLastIdSuccessfullIntegration_AttrName )
		
		Assoc settings = CAPI.IniGet( .fPrgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsSettings_AttrName )
		
		if IsDefined(settings)
			.fBaseUrl = settings.BaseUrl
			.fCDTSUserName = settings.UserName
			.fCDTSPassword= settings.Password
			.fRecipientName = settings.RecipientName
			.fRecipientID = settings.RecipientID
			.fCDTSIntLogOn = settings.DebugLogOn
			.fCDTSIntRepeatPeriod = settings.RepeatPeriod
			.fRecipientEmail = settings.SupportEmail
		end
		
		return Undefined
	end
end
