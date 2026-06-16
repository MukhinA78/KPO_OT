package KPOWFEXTENTION

public object Globals inherits KERNEL::Globals
	public 		object  Logger
	public		Object	NotifyUtils			= KPOWFEXTENTION::Utils::NotifyUtils
	public		Object	WFUtils				= KPOWFEXTENTION::Utils::WFUtils
	//public		Object	custtaskmodule		= KPOWFEXTENTION::WebModule
	
	override	List	f__InitObjs = { \
		KPOWFEXTENTION::WebModule, \
		KPOWFEXTENTION::RequestHandlerGroup, \
		KPOWFEXTENTION::WFEventScripts::EventScripts, \
		KPOWFEXTENTION::WFDataTypes::Links, \
		KPOWFEXTENTION::WFPackage::LinksPaint, \
		KPOWFEXTENTION::WFPackage::LinksWeb \
	}
	public		Object ElinkMessagesSubsystem	= KPOWFEXTENTION::ElinkMessagesSubsystem::PostReceiveMessage 



	override function BuildOSpace()

		Object  x
		List    delayedInitObjects

		Object  osUtils = Kernel::UtilityClasses::OSpaceUtils


		//	Init objects.
		.f__InitObjs = osUtils.GetOSpaceObjectsWithFeature( osUtils.GetOSpaceRoot( this ), "__Init", ScriptType )

		for x in .f__InitObjs

			if ( OS.IsTemp( x ) )

				.f__InitObjs = List.SetRemove( .f__InitObjs, x )

			end

		end

		//	Delayed Init objects. Called after ospaces are loaded, but before startup initialization.
		delayedInitObjects = osUtils.GetOSpaceObjectsWithFeature(
								osUtils.GetOSpaceRoot( this ),
								"__DelayedInit",
								ScriptType )

		for x in delayedInitObjects

			if ( OS.IsTemp( x ) )

				delayedInitObjects = List.SetRemove( delayedInitObjects, x )

			end

		end

		.f__InitObjs = List.SetUnion( .f__InitObjs, delayedInitObjects )

		.SubclassBuildOSpace()

	end

end
