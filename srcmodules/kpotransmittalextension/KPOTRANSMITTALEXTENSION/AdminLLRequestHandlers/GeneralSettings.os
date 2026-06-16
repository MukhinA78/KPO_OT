package KPOTRANSMITTALEXTENSION::AdminLLRequestHandlers

public object GeneralSettings inherits KPOTRANSMITTALEXTENSION::AdminLLRequestHandler

	override	Dynamic	fHTMLFile = 'settings_general.html'
	public		Assoc fGeneralSettings
	public		Boolean fNeedSave = false
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx		 = .PrgSession()
		Dynamic status
		
		status = CAPI.IniGet(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings')
		if ( isNotError( status ) && isDefined( status ) ) 
			.fGeneralSettings = status
		else
			.fGeneralSettings = Assoc.CreateAssoc()
			.fGeneralSettings.DCCMailBox = 'DCC_Admin@kpo.kz'
			.fGeneralSettings.DDMDocColumn = 2
			.fGeneralSettings.ECMStatus = -1
			.fGeneralSettings.IssueDateFact = -1
			.fGeneralSettings.RevisionReviewDate = -1
			.fGeneralSettings.PlannedProgress = -1
			.fGeneralSettings.CurrentProgress = -1
			.fGeneralSettings.KPORTV = -1
			.fGeneralSettings.RTVDate = -1
			.fGeneralSettings.CurrentUser = -1
			.fGeneralSettings.DDMDisciplineRow = 8
			.fGeneralSettings.DDMDisciplineFirstColumn = 6	
			.fGeneralSettings.SMTPServer = 'mail.kio.kz'
			.fGeneralSettings.SMTPPort = 25
			.fGeneralSettings.Descriptions = ''
			.fNeedSave = true
			.fGeneralSettings.CheckPDFsignatures = false
			.fGeneralSettings.PDFSignDebugMode = false
		end
		
		return Undefined
	end
end
