package KPOJOC::WebNodeCmd

public object AddDraftSupportingMaterials inherits KPOJOC::WebNodeCmd::KPOJOCWebNodeCmd
	override	String	fName = [KPOJOC.AddDraftSupportingMaterial]
	override	String	fType = "drmaterial" 
	override	Boolean	fEnabled = false
end
