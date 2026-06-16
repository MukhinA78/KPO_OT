package KPOINTEGRATIONS

public object KPOINTEGRATIONSAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	
	override	Boolean	fEnabled = true;
	override function Assoc Execute( \
		Object	prgCtx, \
		Record	request )
		
		Assoc	retVal
		Assoc	sections
		Dynamic	apiError
		String	errMsg
		String	scriptName = request.SCRIPT_NAME
		
		Boolean	ok = TRUE
		Assoc	kpointegrations_0 = ._NewSection()
		Assoc	kpointegrations_emoc = ._NewSection()
		Assoc	kpointegrations_documents_services = ._NewSection()
		Assoc	kpointegrations_folderOrganize = ._NewSection()
		Assoc	kpointegrations_dbConfigure = ._NewSection()
		Assoc	kpointegrations_JOCMultiReportSetup = ._NewSection()
		Assoc	kpointegrations_AnaplanSetup = ._NewSection()
		Assoc	kpointegrations_RiskPoyntSetup = ._NewSection()
		Assoc	kpointegrations_PSRSetup = ._NewSection()
		Assoc	kpointegrations_PawdLinks = ._NewSection()
		Assoc	kpointegrations_IC = ._NewSection()
		Assoc	kpointegrations_EDS = ._NewSection()
		Assoc	kpointegrations_ReportsAditional = ._NewSection()
		Assoc	kpointegrations_DocProvider = ._NewSection()
		Assoc	kpointegrations_RegulatorySafety = ._NewSection()
		Assoc	kpointegrations_UpgradeCatVersion = ._NewSection()
		Assoc	kpointegrations_DocHarvesterSettings = ._NewSection()
		Assoc	kpointegrations_PermissionsByerAgent = ._NewSection()
		Assoc	kpointegrations_PermBuerAndPRCTASKFORTEAM = ._NewSection()
		
		kpointegrations_0.anchorName = "kpointegrations_0"
		kpointegrations_0.heading = [KPOINTEGRATIONS_HTML_LABEL.ModuleSettings]
		sections.( kpointegrations_0.heading ) = kpointegrations_0
		
		kpointegrations_emoc.anchorHREF = scriptName + "?func=kpointegration.emocsettings"
		kpointegrations_emoc.text = [KPOINTEGRATIONS_HTML_LABEL.EmocSettings]
		kpointegrations_emoc.heading = "01. " + [KPOINTEGRATIONS_HTML_LABEL.EmocSettings]
		kpointegrations_0.sections.( kpointegrations_emoc.heading ) = kpointegrations_emoc
		
		kpointegrations_documents_services.anchorHREF = scriptName + "?func=kpointegration.docservices"
		kpointegrations_documents_services.text = [KPOINTEGRATIONS_HTML_LABEL.DocServicesSettings]
		kpointegrations_documents_services.heading = "02. " + [KPOINTEGRATIONS_HTML_LABEL.DocServicesSettings]
		kpointegrations_0.sections.( kpointegrations_documents_services.heading ) = kpointegrations_documents_services
		
		kpointegrations_folderOrganize.anchorHREF = scriptName + "?func=kpointegration.folderOrganize"
		kpointegrations_folderOrganize.text = [KPOINTEGRATIONS_HTML_LABEL.FolderOrganize]
		kpointegrations_folderOrganize.heading = "03. " + [KPOINTEGRATIONS_HTML_LABEL.FolderOrganize]
		kpointegrations_0.sections.( kpointegrations_folderOrganize.heading ) = kpointegrations_folderOrganize
		
		kpointegrations_dbConfigure.anchorHREF = scriptName + "?func=kpointegration.dbConfigure"
		kpointegrations_dbConfigure.text = [KPOINTEGRATIONS_HTML_LABEL.dbConfigure]
		kpointegrations_dbConfigure.heading = "04. " + [KPOINTEGRATIONS_HTML_LABEL.dbConfigure]
		kpointegrations_0.sections.( kpointegrations_dbConfigure.heading ) = kpointegrations_dbConfigure
		
		kpointegrations_JOCMultiReportSetup.anchorHREF = scriptName + "?func=kpointegration.JOCMultiReportSetup"
		kpointegrations_JOCMultiReportSetup.text = [KPOINTEGRATIONS.JOCMultiReportSetup]
		kpointegrations_JOCMultiReportSetup.heading = "05. " + [KPOINTEGRATIONS.JOCMultiReportSetup]
		kpointegrations_0.sections.( kpointegrations_JOCMultiReportSetup.heading ) = kpointegrations_JOCMultiReportSetup
		
		kpointegrations_AnaplanSetup.anchorHREF = scriptName + "?func=kpointegration.AnaplanSetup"
		kpointegrations_AnaplanSetup.text = [KPOINTEGRATIONS.AnaplanSetup]
		kpointegrations_AnaplanSetup.heading = "06. " + [KPOINTEGRATIONS.AnaplanSetup]
		kpointegrations_0.sections.( kpointegrations_AnaplanSetup.heading ) = kpointegrations_AnaplanSetup
		
		kpointegrations_RiskPoyntSetup.anchorHREF = scriptName + "?func=kpointegration.RiskPoyntSetup"
		kpointegrations_RiskPoyntSetup.text = [KPOINTEGRATIONS.RiskPoyntSetup]
		kpointegrations_RiskPoyntSetup.heading = "07. " + [KPOINTEGRATIONS.RiskPoyntSetup]
		kpointegrations_0.sections.( kpointegrations_RiskPoyntSetup.heading ) = kpointegrations_RiskPoyntSetup
		
		kpointegrations_PSRSetup.anchorHREF = scriptName + "?func=kpointegration.PSRSetup"
		kpointegrations_PSRSetup.text = [KPOINTEGRATIONS.PSRSetup]
		kpointegrations_PSRSetup.heading = "08. " + [KPOINTEGRATIONS.PSRSetup]
		kpointegrations_0.sections.( kpointegrations_PSRSetup.heading ) = kpointegrations_PSRSetup
		
		kpointegrations_PawdLinks.anchorHREF = Str.Format( "%1?func=pawdlinksadmin.SettingsGet", scriptName )
		kpointegrations_PawdLinks.text = [PAWDLINKS.ClassificationSettings]
		kpointegrations_PawdLinks.heading = "09. " + [PAWDLINKS.PostAwardActivityLinkageSettings]
		kpointegrations_0.sections.( kpointegrations_PawdLinks.heading ) = kpointegrations_PawdLinks
		
		kpointegrations_IC.anchorHREF = Str.Format( "%1?func=kpointegration.ICSettings", scriptName )
		kpointegrations_IC.text = [KPOINTEGRATIONS.ICSettings]
		kpointegrations_IC.heading = "10. " + [KPOINTEGRATIONS.ICSettings]
		kpointegrations_0.sections.( kpointegrations_IC.heading ) = kpointegrations_IC
		
		kpointegrations_EDS.anchorHREF = Str.Format( "%1?func=kpointegration.EDSSettings", scriptName )
		kpointegrations_EDS.text = [KPOINTEGRATIONS.EDSSettings]
		kpointegrations_EDS.heading = "11. " + [KPOINTEGRATIONS.EDSSettingsDescr]
		kpointegrations_0.sections.( kpointegrations_EDS.heading ) = kpointegrations_EDS
		
		kpointegrations_ReportsAditional.anchorHREF = Str.Format( "%1?func=kpointegration.ReportsSettings", scriptName )
		kpointegrations_ReportsAditional.text = "Reports additional parameters"
		kpointegrations_ReportsAditional.heading = "12. " + "Reports additional parameters"
		kpointegrations_0.sections.( kpointegrations_ReportsAditional.heading ) = kpointegrations_ReportsAditional
		
		kpointegrations_DocProvider.anchorHREF = Str.Format( "%1?func=kpointegration.DocProviderSettings", scriptName )
		kpointegrations_DocProvider.text = "Document provider settings"
		kpointegrations_DocProvider.heading = "13. " + "Document provider settings"
		kpointegrations_0.sections.( kpointegrations_DocProvider.heading ) = kpointegrations_DocProvider
		
		
		kpointegrations_RegulatorySafety.anchorHREF = Str.Format( "%1?func=kpointegration.RegulatorySafetySetup", scriptName )
		kpointegrations_RegulatorySafety.text = "Regulatory Safety Settings"
		kpointegrations_RegulatorySafety.heading = "14. " + "Regulatory Safety Settings"
		kpointegrations_0.sections.( kpointegrations_RegulatorySafety.heading ) = kpointegrations_RegulatorySafety
		
		kpointegrations_UpgradeCatVersion.anchorHREF = Str.Format( "%1?func=kpointegration.UpgradeCatVersion", scriptName )
		kpointegrations_UpgradeCatVersion.text = "Upgrade Category Version"
		kpointegrations_UpgradeCatVersion.heading = "15. " + "Upgrade Category Version"
		kpointegrations_0.sections.( kpointegrations_UpgradeCatVersion.heading ) = kpointegrations_UpgradeCatVersion
		
		kpointegrations_DocHarvesterSettings.anchorHREF = Str.Format( "%1?func=kpointegration.DocHarvesterSettings", scriptName )
		kpointegrations_DocHarvesterSettings.text = "DocHarvester Settings"
		kpointegrations_DocHarvesterSettings.heading = "16. " + "DocHarvester Settings"
		kpointegrations_0.sections.( kpointegrations_DocHarvesterSettings.heading ) = kpointegrations_DocHarvesterSettings
		
		kpointegrations_PermissionsByerAgent.anchorHREF = scriptName + "?func=kpointegration.PermissionsByerAgentSetup"
		kpointegrations_PermissionsByerAgent.heading = "17. " + "Configuration of agent for set permissions for byers"
		kpointegrations_PermissionsByerAgent.text = "Configuration of agent for set permissions for byers"
		kpointegrations_0.sections.( kpointegrations_PermissionsByerAgent.heading ) = kpointegrations_PermissionsByerAgent
		
		kpointegrations_PermBuerAndPRCTASKFORTEAM.anchorHREF = scriptName + "?func=kpointegration.setPermBuerAndPRCTASKFORTEAM"
		kpointegrations_PermBuerAndPRCTASKFORTEAM.heading = "18. Settings permissions for group PRC_TASK_FORCE_TEAM and attribute Buyer"
		kpointegrations_PermBuerAndPRCTASKFORTEAM.text = "Settings permissions for group PRC_TASK_FORCE_TEAM and attribute Buyer"
		kpointegrations_0.sections.( kpointegrations_PermBuerAndPRCTASKFORTEAM.heading ) = kpointegrations_PermBuerAndPRCTASKFORTEAM
		
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		return retVal
	end
end
