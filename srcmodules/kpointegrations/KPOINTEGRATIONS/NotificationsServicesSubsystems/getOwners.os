package KPOINTEGRATIONS::NotificationsServicesSubsystems

public object getOwners inherits KPONOTIFICATIONS::ServiceSubsystem::KPONotificationsServicesSubsystem
	override 	Boolean	fEnabled = true	
	override 	String	MethodName = "Retrieving Document Owners"
	override 	integer methodID = 10
	
	override function Assoc Execute( Object prgCtx, Integer nodeID, Integer ruleID )
	
		return $KPOINTEGRATIONS.ActAndNotifUtils.getOwnersForDocument( prgCtx, nodeID )
	end
end
