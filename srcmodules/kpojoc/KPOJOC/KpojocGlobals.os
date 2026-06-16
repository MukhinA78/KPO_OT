package KPOJOC

public object KpojocGlobals inherits KERNEL::Globals
	public object  Logger
	public Object Utils = KPOJOC::Utils::Utils
	public Object ResolutionsUtils = KPOJOC::Utils::ResolutionsUtils
	public Object WFUtils = KPOJOC::Utils::WFUtils
	public object UserProxyAgent = KPOJOC::Agents::UsersProxy
end
