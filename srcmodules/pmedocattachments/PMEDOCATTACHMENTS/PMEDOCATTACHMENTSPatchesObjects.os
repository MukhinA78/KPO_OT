package PMEDOCATTACHMENTS

public object PMEDOCATTACHMENTSPatchesObjects inherits KPOCUSTRT::Patch
	override	String	fDisplay = 'PMEDOCATTACHMENTS'
	override	Boolean	fEnabled = true
	public		Object	LLNode = PMEDOCATTACHMENTS::PatchedObjects::LLNode
end