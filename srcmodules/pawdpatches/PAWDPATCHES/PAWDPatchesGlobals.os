package PAWDPATCHES

public object PAWDPatchesGlobals inherits KERNEL::Globals
	public 		object  Logger
	public		Object	Utils = PAWDPATCHES::Utils::Utils
	public		Object	PerformanceUtils = PAWDPATCHES::Utils::PerformanceUtils
	override	List	f__InitObjs = { PAWDPATCHES::PAWDPATCHESWebModule, PAWDPATCHES::PAWDPATCHESRequestHandlerGroup }
end
