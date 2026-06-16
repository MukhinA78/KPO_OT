package KPOINTEGRATIONS::RESTAPIMap::UpdateCategories

public object updateCategoriesMap inherits RESTIMPL::RESTAPIMap
	override boolean fEnabled = true
	
	override list fMap = {
		{'POST	  | api/v2/kpointegration/UpdateCategoriesProcess', 'kpointegration|UpdateCategoriesProcess'},
		{'GET	  | api/v2/kpointegration/UpdateCategoriesLog', 'kpointegration|UpdateCategoriesLog'}
	}
end