package KPONOTIFICATIONS

public object KPONOTIFICATIONSGlobals inherits KERNEL::Globals
	public 		object  Logger
	public		Boolean loging
	public		Object sendFromQueue	= KPONOTIFICATIONS::Agents::sendFromQueue
	public		Object writeToQueue		= KPONOTIFICATIONS::Agents::writeToQueue
	public		Object Utils			= KPONOTIFICATIONS::Utils::Utils
	public		Object LogUtils			= KPONOTIFICATIONS::Utils::LogUtils
	public		Object ServiceSubsystem	= KPONOTIFICATIONS::ServiceSubsystem::KPONotificationsServicesSubsystem
	public		Object ActionSubsystem	= KPONOTIFICATIONS::ActionSubsystem::KPONotificationsActionsSubsystem
	public		Object AliacesSubsystem	= KPONOTIFICATIONS::AliacesSubsystem::KPONotificationsAliacesSubsystem
end
