package KPOMARKETING::PatchedObjects

public Object Patch inherits KPOCUSTRT::Patch

	override	Boolean	fEnabled = true
	override	String	fDisplay = 'KPOMARKETING'

	public object OTSAPWKSPWorkspaceAPI = KPOMARKETING::PatchedObjects::OTSAPWKSP::WorkspaceAPI
	public object WfInitiateWorkflowMapHandlers = KPOMARKETING::PatchedObjects::WFINITIATEFROMITEM::InitiateWorkflowMapHandlers
	public object WFRestImplDraftprocesses = KPOMARKETING::PatchedObjects::WFREST::draftprocesses
	public object WFSetRESTServiceFormFields = KPOMARKETING::PatchedObjects::WFREST::FORMWFAPI_FormDataTypes_Form
	public object RestImplRestApiForms = KPOMARKETING::PatchedObjects::RESTIMPL::forms
	public object WebWorkWorkNodeWFMap = KPOMARKETING::PatchedObjects::WEBWORK::WFMap
	
end
