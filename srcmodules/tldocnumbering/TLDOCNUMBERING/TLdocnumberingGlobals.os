package TLDOCNUMBERING

public object TLdocnumberingGlobals inherits KERNEL::Globals
	public 		object  Logger
	public		Object	AKS_OPS = None
	public		Object	Constants = TLDOCNUMBERING::Constants
	public		Object	Utils = TLDOCNUMBERING::Utils
	override	List	f__InitObjs = { TLDOCNUMBERING::#'TL docnumbering WebModule'#, TLDOCNUMBERING::#'TL docnumbering RequestHandlerGroup'#, TLDOCNUMBERING::#'Number Attribute'#, TLDOCNUMBERING::#'Number WebAttribute'#, TLDOCNUMBERING::NodeCallbacks, TLDOCNUMBERING::#'FormatText Attribute'#, TLDOCNUMBERING::#'FormatText WebAttribute'# }

end