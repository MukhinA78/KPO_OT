package SAPDMCFMANAGER

public object SAPDMcfmanagerGlobals inherits KERNEL::Globals

	public		Object	Utils = SAPDMCFMANAGER::Utils
	override	List	f__InitObjs = { SAPDMCFMANAGER::#'SAPDM cfmanager WebModule'#, SAPDMCFMANAGER::#'SAPDM cfmanager RequestHandlerGroup'#, SAPDMCFMANAGER::Service, SAPDMCFMANAGER::Service::ClassificationManager, SAPDMCFMANAGER::ServiceDataObject, SAPDMCFMANAGER::ServiceDataObject::CFNode, SAPDMCFMANAGER::ServiceDataObject::CFNode::CFRMNode, SAPDMCFMANAGER::ServiceDataObject::CFMultilingual }

end
