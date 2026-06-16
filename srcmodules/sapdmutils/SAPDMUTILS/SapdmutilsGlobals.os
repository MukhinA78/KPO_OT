package SAPDMUTILS

public object SapdmutilsGlobals inherits KERNEL::Globals

	public		Object	AccessUtils = SAPDMUTILS::AccessUtils
	public		Object	AttrUtils = SAPDMUTILS::AttrUtils
	public		Object	BlockingMutex = SAPDMUTILS::BlockingMutex
	public		Object	DocUtils = SAPDMUTILS::DocUtils
	public		Object	FilePart = SAPDMUTILS::Objects::FilePart
	public		Object	HttpUtils = SAPDMUTILS::HttpUtils
	public		Object	LogUtils = SAPDMUTILS::LogUtils
	public		Object	POUtils = SAPDMUTILS::POUtils
	public		Object	ParamUtils = SAPDMUTILS::ParamUtils
	public		Object	RMUtils = SAPDMUTILS::RMUtils
	public		Object	SearchUtils = SAPDMUTILS::SearchUtils
	public		Object	SubscriberDoc = SAPDMUTILS::Objects::SubscriberDoc
	public		Object	Term = SAPDMUTILS::Objects::Term
	public		Object	UserUtils = SAPDMUTILS::UserUtils
	public		Object	Utils = SAPDMUTILS::Utils
	override	List	f__InitObjs = { SAPDMUTILS::#'SAPDMUtils WebModule'#, SAPDMUTILS::#'SAPDMUtils RequestHandlerGroup'# }

end
