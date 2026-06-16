package KPONOTIFICATIONS::ActionSubsystem

public object KPONotificationsActionsSubsystem inherits KERNEL::Subsystem
	public		Boolean	fEnabled = false
	public		String	MethodName = ""
	public		integer methodID
	
	function Assoc Execute( Object prgCtx,
						dynamic nodeID, Integer RuleID, Dynamic messageBody = undefined, 
						list emails = {}, list cc = {}, 
						dynamic WorkID = undefined, dynamic SubWorkID = undefined, dynamic TaskID = undefined, 
						dynamic ExtendedStrData = undefined, dynamic ExtendedIntData = undefined)
		Assoc data
		
		data = Assoc{"ok":true, "data":undefined, "messageBody":messageBody, "emails": emails, "cc":cc}
		return data
	end
	
	public function void __Init()
	
		if ( .fEnabled )	
			Object	sys = $KPONOTIFICATIONS.ActionSubsystem
			Object	obj = OS.NewTemp( this )
			sys.RegisterItem( obj, obj )
		end	
	end
end