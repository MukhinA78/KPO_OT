package KPOHR::Patches

public object #'KPOHR Patches'# inherits KPOCUSTRT::Patch
	override	String	fDisplay = 'KPOHR'
	override	Boolean	fEnabled = true
	public 		Object	AttrUtils = KPOHR::Patches::AttrUtils //convert sap string keys to our dictionary RecordID 

end
