package PAWDPATCHES

public object PAWDPatches inherits KPOCUSTRT::Patch
	override	String	fDisplay = 'PAWDPatches'
	override	Boolean	fEnabled = true
	public		Object	WEBNODE_ll = PAWDPATCHES::PatchedObjects::WEBNODE::ll
	public		Object	RECMAN_XReference = PAWDPATCHES::PatchedObjects::RECMAN::XReference
	public		Object	RECMAN_XReference_AddXref2 = PAWDPATCHES::PatchedObjects::RECMAN::AddXref2
	public		Object	DOCTEMPLATES_Util = PAWDPATCHES::PatchedObjects::DOCTEMPLATES::Util
	public		Object	DOCTEMPLATES_Document1Create = PAWDPATCHES::PatchedObjects::DOCTEMPLATES::SPDWizardWizardHandler::Document1Create
	public		Object	DOCTEMPLATES__SubclassCreate3 = PAWDPATCHES::PatchedObjects::DOCTEMPLATES::SPDWizardWizardHandler::_SubclassCreate3
	public		Object	GetUIDataForConfigureSubTypesPage = PAWDPATCHES::PatchedObjects::DOCTEMPLATES::GetUIDataForConfigureSubTypesPage
	public		Object	WFWFP_DMTCatMapTypes = PAWDPATCHES::PatchedObjects::WEBFORMWFPAINT::DMTCatMapTypes
	public		Object	WFWF_DMTCatMapTypes = PAWDPATCHES::PatchedObjects::WEBFORMWF::DMTCatMapTypes
	public		Object	Wizard2 = PAWDPATCHES::PatchedObjects::SPDWIZARD::SPDWizardWebNodeAction::Wizard2
	//--//public		Object	OTCINDEX_Utils = PAWDPATCHES::PatchedObjects::OTCINDEX::Utils
	public		Object	LLNode = PAWDPATCHES::PatchedObjects::LLNODE::LLNode
	public		Object	BrokerUtil = PAWDPATCHES::PatchedObjects::WEBSBROKER::BrokerUtil
	// SystemFaultReportUtils.PagedResults - added RowIDNum column like in 21.4 version for func=admin.SystemFaultLog
	public		Object	SystemFaultReportUtils = PAWDPATCHES::PatchedObjects::WEBADMIN::SystemFaultReportUtils
	public		Object	UsersPkg = PAWDPATCHES::PatchedObjects::LLIAPI::UsersPkg
	// No Secure Request Token Error on workflow accept assignment after upgrade 25.3
	public		Object	TaskDone = PAWDPATCHES::PatchedObjects::WEBWORK::TaskDone
	public		Object	ActionStatus2 = PAWDPATCHES::PatchedObjects::WEBNODE::ActionStatus2
	//Fix "WARN Could not deserialize OScript object from: P" in console
	public 		Object  CPDBNavCallback = PAWDPATCHES::PatchedObjects::CPDATABASE::CPDBNavCallback
end