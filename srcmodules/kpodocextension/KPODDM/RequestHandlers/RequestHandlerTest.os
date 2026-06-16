package KPODDM::RequestHandlers

public object RequestHandlerTest inherits KPODDM::RequestHandlers::RequestHandlerJSONBase
	override boolean fEnabled = true
	override boolean serviceRH = true
	override boolean doPrettify = true
	override string fDescription = "Just test"
	
	override function assoc _Execute()
		return $KPODDM.ok("Just test")
	end
end