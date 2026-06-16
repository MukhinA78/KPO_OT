package KPOINTEGRATIONS::RestAPIs2::DocProvider::SubSystem::Post

public object AddDocumentPost inherits KERNEL::Subsystem
	public		Boolean	fEnabled = false
	public		String	MethodName = ""
	public		integer methodID
	
	function Assoc Execute(
		Object prgCtx,
		integer _parent_id, string documentName, string _bytesData, string _type, string _data )
		
		return Assoc{ "ok" : true, "data" : undefined }
	end
	
	public function void __Init()
	
		if ( .fEnabled )	
			Object	sys = $KPOINTEGRATIONS.AddDocumentPost
			Object	obj = OS.NewTemp( this )
			sys.RegisterItem( obj, obj )
		end	
	end
end