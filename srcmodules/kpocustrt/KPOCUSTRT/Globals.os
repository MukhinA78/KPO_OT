package KPOCUSTRT

public object Globals inherits KERNEL::Globals

	public		Object	CustomizationRTWebModule = KPOCUSTRT::#'KPOCustRT WebModule'#
	public		Object	DefaultPatch = KPOCUSTRT::Patch::DefaultPatch
	public		Object	HtmlMap = KPOCUSTRT::Patch::HtmlMap
	public		Dynamic	HtmlMaps
	public		Dynamic	PatchSubsystem
	public		Object	Utils = None
	public		Object	UtilsRT = KPOCUSTRT::UtilsRT
	//override	List	f__InitObjs = { Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined, Undefined }
end
