package KPOINTEGRATIONS::RESTAPIMap::Node

public Object node inherits RESTIMPL::RESTAPIMap
	
	override boolean fEnabled = true
	override list fMap = {
		{'GET    | api/v2/kpointegration/category/{1}', 'kpointegration|category|categoryID|{1}'}
	}
end
