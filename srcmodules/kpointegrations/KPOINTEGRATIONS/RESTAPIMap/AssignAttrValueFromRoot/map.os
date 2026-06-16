package KPOINTEGRATIONS::RESTAPIMap::AssignAttrValueFromRoot

public object map inherits RESTIMPL::RESTAPIMap
	override boolean fEnabled = true
	override list fMap = {
		{ 'GET    | api/v1/kpointegration/GetFolderCategories/{1}', 'kpointegration|GetFolderCategories|folderID|{1}' },
		{ 'GET    | api/v1/kpointegration/getAttrsOfCategories/{1}', 'kpointegration|GetAttrsOfCategories|categoryID|{1}' },
		{ 'GET    | api/v1/kpointegration/getChildObjects/{1}', 'kpointegration|GetChildObjects|RootID|{1}' },
		{ 'GET	  | api/v1/kpointegration/clearBuffer', 'kpointegration|ClearBuffer' },
		{ 'POST   | api/v1/kpointegration/updateObjectsFromParent', 'kpointegration|UpdateObjectsFromParent' }
	} 
end