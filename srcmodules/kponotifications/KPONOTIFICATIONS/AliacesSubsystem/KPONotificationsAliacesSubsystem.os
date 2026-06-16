package KPONOTIFICATIONS::AliacesSubsystem

public object KPONotificationsAliacesSubsystem inherits KERNEL::Subsystem
	public		Boolean	fEnabled = false
	public		String	MethodName = ""
	public		integer methodID
	
	function Assoc Execute( Object prgCtx, Integer nodeID, Integer RuleID, assoc extraData )
		Assoc data
		
		data = Assoc{"ok":true, "data":undefined}
		return data
	end
	
	public function void __Init()
	
		if ( .fEnabled )	
			Object	sys = $KPONOTIFICATIONS.AliacesSubsystem
			Object	obj = OS.NewTemp( this )
			sys.RegisterItem( obj, obj )
		end	
	end
end
