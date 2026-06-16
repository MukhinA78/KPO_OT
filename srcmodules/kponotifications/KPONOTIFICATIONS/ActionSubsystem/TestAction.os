package KPONOTIFICATIONS::ActionSubsystem

public object TestAction inherits KPONOTIFICATIONS::ActionSubsystem::KPONotificationsActionsSubsystem
	override Boolean	fEnabled = true
	override String	methodName = "----------Test----------"
	override integer methodID = 1000
	override function Assoc Execute( Object prgCtx,
						dynamic nodeID, Integer RuleID, Dynamic messageBody = undefined, 
						list emails = {}, list cc = {}, 
						dynamic WorkID = undefined, dynamic SubWorkID = undefined, dynamic TaskID = undefined, 
						dynamic ExtendedStrData = undefined, dynamic ExtendedIntData = undefined, 
						dynamic subject = undefined )
		Assoc data
		
		data = Assoc{	"ok":true, 
						"data":undefined, 
						"messageBody":messageBody,
						"emails":emails,
						"cc":cc,
						"subject":subject
					}
		return data
	end
end