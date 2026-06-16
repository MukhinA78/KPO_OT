package SSCOMMON

public object SSCommonGlobals inherits KERNEL::Globals
	public 		object  Logger
	public 		object  LoggerSubsystem = SSCOMMON::Logger::LoggerSubsystem
	public		Object	Utils = SSCOMMON::Utils
	public		Object	WebUtils = SSCOMMON::WebUtils
	public		Object	TemplateUtils = SSCOMMON::TemplateUtils
	override	List	f__InitObjs = { SSCOMMON::SSCommonWebModule, SSCOMMON::SSCommonRequestHandlerGroup }
	
end
