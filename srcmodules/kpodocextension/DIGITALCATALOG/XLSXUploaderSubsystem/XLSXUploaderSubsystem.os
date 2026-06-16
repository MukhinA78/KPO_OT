package DIGITALCATALOG::XLSXUploaderSubsystem

public object XLSXUploaderSubsystem inherits KERNEL::Subsystem
	
	public		Boolean	fEnabled = false
	public		String	MethodName = ""
	public		integer methodID
	
	public function void __Init()
		
		if ( .fEnabled )
			Object	sys = $DIGITALCATALOG.XLSXUploaderSubsystem
			Object	obj = OS.NewTemp( this )
			sys.RegisterItem( obj, obj )
		end	
	end
	
	function assoc _ok( dynamic data = undefined )
		
		return $DIGITALCATALOG.ok( data )
	end
	
	function Assoc _err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		return $DIGITALCATALOG.err( errMsg, args )
	end
	
	function void _log( Dynamic errMsg, string fileName = $DIGITALCATALOG.fLogFileName )
		
		$DIGITALCATALOG.log( errMsg, fileName )
	end
end
