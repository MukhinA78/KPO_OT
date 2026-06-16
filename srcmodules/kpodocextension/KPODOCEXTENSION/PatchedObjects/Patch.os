package KPODOCEXTENSION::PatchedObjects

public object Patch inherits KPOCUSTRT::Patch
	
	override boolean fEnabled = true
	override string fDisplay = 'KPODOCEXTENSION'
	
	public object RetrieveTree = KPODOCEXTENSION::PatchedObjects::RetrieveTree
	
end
