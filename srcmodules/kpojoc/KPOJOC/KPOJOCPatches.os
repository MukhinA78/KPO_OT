package KPOJOC

public object KPOJOCPatches inherits KPOCUSTRT::Patch
	override	String	fDisplay = 'KPOJOC'
	override	Boolean	fEnabled = true
	public 		Object	Email 		= KPOJOC::Patches::Email //add $TypeAlias and process original node, need deliver to email
	//public 		Object	MessageUtil = KPOJOC::Patches::MessageUtil // process correctly outlook attachments .msg and .eml (message/rfc822 mime-type)
	public 		Object	GenericEventProcessor = KPOJOC::Patches::GenericEventProcessor //modulemap eLinkTemplates
	public 		Object  #'eLink EventProcessor'# = KPOJOC::Patches::#'eLink EventProcessor'# //add cc (copy field in email)
	public 		Object 	WorkflowUserStepDispositionProcessor = KPOJOC::Patches::WorkflowUserStepDispositionProcessor //use custom subject in emails
end
