package WAREHOUSEDOCS

public object warehousedocsGlobals inherits KERNEL::Globals
	public 		object  Logger
	public		Object	Constants = WAREHOUSEDOCS::Constants
	public		Object	Utils = WAREHOUSEDOCS::Utils::Utils
	public		Object	UtilsNew = WAREHOUSEDOCS::Utils::UtilsNew
	public		Object	SettingsUtils = WAREHOUSEDOCS::Utils::SettingsUtils
	override	List	f__InitObjs = { WAREHOUSEDOCS::#'warehousedocs WebModule'#, \
										WAREHOUSEDOCS::#'warehousedocs RequestHandlerGroup'#, \
										WAREHOUSEDOCS::NodeCallbacks::New::NodeCallbacks, 
										WAREHOUSEDOCS::NodeCallbacks::Old::NodeCallbacks }

end