package KPONOTIFICATIONS::AliacesSubsystem

public object test inherits KPONOTIFICATIONS::AliacesSubsystem::KPONotificationsAliacesSubsystem
	override Boolean	fEnabled = true
	override String	methodName = "--- Test service aliace ---"
	override integer methodID = 1000
	override function Assoc Execute( Object prgCtx, Integer nodeID, Integer RuleID, assoc extraData )
		Assoc data
		
		data = Assoc{"ok":true, "data":"---- TEST DATA ----"}
		return data
	end
end
