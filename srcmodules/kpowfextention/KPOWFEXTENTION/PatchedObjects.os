package KPOWFEXTENTION

public object PatchedObjects inherits KPOCUSTRT::Patch
	override	String	fDisplay = 'KPOWFEXTENTION'
	override	Boolean	fEnabled = True
	public		Object	WAPIPkg = KPOWFEXTENTION::PatchedObjects::WAPIPkg
	public		Object	#'eLink Agent'# = KPOWFEXTENTION::PatchedObjects::#'eLink Agent'#
    public 		Object 	WFPkg = KPOWFEXTENTION::PatchedObjects::WFPkg
	public  	Object WEBWFPWFTaskUserGroup = KPOWFEXTENTION::PatchedObjects::WEBWFP::WFTaskUserGroup
	public 		Object WFRestImplForms = KPOWFEXTENTION::PatchedObjects::WFREST::forms
	public		Object WEBWFPWFTaskUserGroupInitiator = KPOWFEXTENTION::PatchedObjects::WEBWFP::WFTaskUserInitiator
	public		Object ViewStep = KPOWFEXTENTION::PatchedObjects::WEBWORK::ViewStep
end
