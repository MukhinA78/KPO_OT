package KPODICTIONARIES::SubSystems::RecordsSubSystem

public object RecordsSubSystem inherits KERNEL::Subsystem
	
	public	Boolean	fEnabled = false
	public	String	MethodName = ""
	public	integer methodID
	
	function Assoc RecordUpdatePost(Object prgCtx, Integer dictID, Integer RecordID)
		
		return Assoc{"ok":true, "data":undefined}
	end
	
	public function void __Init()
		
		if ( .fEnabled )
			Object	sys = $KPODICTIONARIES.RecordsSubSystem
			Object	obj = OS.NewTemp(this)
			sys.RegisterItem(obj, obj)
		end	
	end
end