package KPOBRAVAEXTENSION

public Object KPOBRAVAEXTENSIONPatchs inherits KPOCUSTRT::Patch
	override	String	fDisplay = 'KPOBRAVAEXTENSIONPatchs'
	override	Boolean	fEnabled = true
	public		Object	Login = KPOBRAVAEXTENSION::PatchedObjects::BRAVA::Login
	public		Object	view = KPOBRAVAEXTENSION::PatchedObjects::BRAVA::view
	public		Object	BravaLicenseGroup = KPOBRAVAEXTENSION::PatchedObjects::BRAVA::BravaLicenseGroup
	public		Object	Utils = KPOBRAVAEXTENSION::PatchedObjects::BRAVA::Utils
end
