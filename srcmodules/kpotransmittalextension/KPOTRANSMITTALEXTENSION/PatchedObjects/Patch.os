package KPOTRANSMITTALEXTENSION::PatchedObjects

public object Patch inherits KPOCUSTRT::Patch

	override boolean fEnabled = true
	override string fDisplay = 'KPOTRANSMITTALEXTENSION'
	
	public object Transmittal = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'TransmittalLLNode-Transmittal'#
	public object SendTransmittal2 = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'TransmittalLLRequestHandler-SendTransmittal2'#
	public object #'TransmittalTask LLNode'# = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'TransmittalTask LLNode'#
	public object #'TransmittalTask WebNode'# = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'TransmittalTask WebNode'#
	public object EmailMethods = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'DeliveryMethod-EmailMethods'#
	public object TransmittalWebNode = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'TransmittalWebNode-Transmittal'#
	public object CompoundDocument = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'DocumentType-CompoundDocument'#
	public object ReverttoPackage = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'TransmittalWebNodeCmd-Transmittal-ReverttoPackage'#
	public object Email = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'DeliveryMethod-EmailMethods-Email'#
	public object Task = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::#'DeliveryMethod-Task'#
	public object TaskListUtils = KPOTRANSMITTALEXTENSION::PatchedObjects::TASK::TaskListUtils
	public object TransmittalUtils = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::Utils
	public object EditTransmittal2 = KPOTRANSMITTALEXTENSION::PatchedObjects::TRANSMITTAL::EditTransmittal2
	public object Utils = KPOTRANSMITTALEXTENSION::PatchedObjects::UTILS::Utils
end
