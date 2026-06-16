package KPOTRANSMITTALEXTENSION::AdminLLRequestHandlers

public object GeneralSettingsSave inherits KPOTRANSMITTALEXTENSION::AdminLLRequestHandler
	
	override	Dynamic	fHTMLFile = 'settings_general.html'
	public		Assoc fGeneralSettings
	public		Boolean fNeedSave = false 
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx		 = .PrgSession()
		Dynamic status
		
		.fGeneralSettings = Assoc.CreateAssoc()
		.fGeneralSettings.DCCGroup_ID = IsFeature(request,"DCCGroup_ID")? request.DCCGroup_ID : '0'
		.fGeneralSettings.DCCGroup_Name = IsFeature(request,"DCCGroup_Name")? request.DCCGroup_Name : ""
		
		.fGeneralSettings.AdminGroup_ID = IsFeature(request,"AdminGroup_ID")? request.AdminGroup_ID : '0'
		.fGeneralSettings.AdminGroup_Name = IsFeature(request,"AdminGroup_Name")? request.AdminGroup_Name : ""
		.fGeneralSettings.ReviewGroup_ID = IsFeature(request,"ReviewGroup_ID")? request.ReviewGroup_ID : '0'
		.fGeneralSettings.ReviewGroup_Name = IsFeature(request,"ReviewGroup_Name")? request.ReviewGroup_Name : ""
		.fGeneralSettings.ApproveGroup_ID = IsFeature(request,"ApproveGroup_ID")? request.ApproveGroup_ID : '0'
		.fGeneralSettings.ApproveGroup_Name = IsFeature(request,"ApproveGroup_Name")? request.ApproveGroup_Name : ""
		
		.fGeneralSettings.DCCMailBox = request.DCCMailBox
		.fGeneralSettings.DDMDocColumn = IsNotError(Str.StringToInteger(request.DDMDocColumn)) ?  Str.StringToInteger(request.DDMDocColumn) : 0
		.fGeneralSettings.ECMStatus = IsNotError(Str.StringToInteger(request.ECMStatus)) ?  Str.StringToInteger(request.ECMStatus) : -1
		.fGeneralSettings.IssueDateFact = IsNotError(Str.StringToInteger(request.IssueDateFact)) ?  Str.StringToInteger(request.IssueDateFact) : -1
		.fGeneralSettings.RevisionReviewDate = IsNotError(Str.StringToInteger(request.RevisionReviewDate)) ?  Str.StringToInteger(request.RevisionReviewDate) : -1
		.fGeneralSettings.PlannedProgress = IsNotError(Str.StringToInteger(request.PlannedProgress)) ?  Str.StringToInteger(request.PlannedProgress) : -1
		.fGeneralSettings.CurrentProgress = IsNotError(Str.StringToInteger(request.CurrentProgress)) ?  Str.StringToInteger(request.CurrentProgress) : -1
		.fGeneralSettings.KPORTV = IsNotError(Str.StringToInteger(request.KPORTV)) ?  Str.StringToInteger(request.KPORTV) : -1
		.fGeneralSettings.RTVDate = IsNotError(Str.StringToInteger(request.RTVDate)) ?  Str.StringToInteger(request.RTVDate) : -1
		.fGeneralSettings.CurrentUser = IsNotError(Str.StringToInteger(request.CurrentUser)) ?  Str.StringToInteger(request.CurrentUser) : -1
		.fGeneralSettings.DDMDisciplineRow = IsNotError(Str.StringToInteger(request.DDMDisciplineRow)) ?  Str.StringToInteger(request.DDMDisciplineRow) : 0
		.fGeneralSettings.DDMDisciplineFirstColumn = IsNotError(Str.StringToInteger(request.DDMDisciplineFirstColumn)) ?  Str.StringToInteger(request.DDMDisciplineFirstColumn) : 0
		.fGeneralSettings.SMTPServer = request.SMTPServer
		.fGeneralSettings.SMTPPort = IsNotError(Str.StringToInteger(request.SMTPPort)) ?  Str.StringToInteger(request.SMTPPort) : 0
		.fGeneralSettings.Descriptions = request.Descriptions
		.fGeneralSettings.CheckPDFsignatures = IsFeature(request, "CheckPDFsignatures") ? !!true : !!false
		.fGeneralSettings.PDFSignDebugMode = IsFeature(request, "PDFSignDebugMode") ? !!true : !!false
		status = CAPI.IniPut(prgCtx.fDBConnect.fLogin, 'KPOTransmittalExtension', 'GeneralSettings', .fGeneralSettings)
		if IsError( status ) 
			.fError = "Error saving settings to the database."
		end
		return Undefined
	end
end
