package KPOWFEXTENTION::ElinkMessagesSubsystem

public object PostReceiveMessage inherits KERNEL::Subsystem
	public		Boolean	fEnabled = false
	public		String	MethodName = ""
	public		integer	methodID
	public		String	fLogFile = "C:\OPENTEXT\logs\agents\PostReceiveMessageLog.log"
	function Assoc Execute( Object prgCtx, assoc message )
		Assoc data
		data = Assoc{ "ok":true, "data":undefined }
		return data
	end
	
	public function void __Init()
		
		if ( .fEnabled )
			Object	sys = $KPOWFEXTENTION.ElinkMessagesSubsystem
			Object	obj = OS.NewTemp( this )
			sys.RegisterItem( obj, obj )
		end	
	end
end
