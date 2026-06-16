package KPONOTIFICATIONS::ServiceSubsystem

public object KPONotificationsSubsystem inherits KERNEL::Subsystem
	public		Boolean	fEnabled = FALSE
	public		String	MethodName = ""
	public		integer methodID
	
	public function void __Init()
		
		if ( .fEnabled )
			Object	sys = $KPONOTIFICATIONS.ServiceSubsystem
			Object	obj = OS.NewTemp( this )
			sys.RegisterItem( obj, obj )
		end	
	end
end
