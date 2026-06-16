package PAWDNOTIFICATIONS

public object PAWDNotificationsGlobals inherits KERNEL::Globals
	public 		object  Logger
	public		Object	Utils = PAWDNOTIFICATIONS::Utils::Utils;
	public		Object	AgentTask = PAWDNOTIFICATIONS::AgentTask::AgentTask
	public 		Object 	agentExpireContracts = PAWDNOTIFICATIONS::Agents::agentExpireContracts
end
