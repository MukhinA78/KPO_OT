package KPOINTEGRATIONS::RESTAPIMap::folderOrganize

public object folderOrganizeMap inherits RESTIMPL::RESTAPIMap
	override boolean fEnabled = true
	
	override list fMap = {
		{'GET	  | api/v2/kpointegration/GetHeadersFolderOrganize', 'kpointegration|GetHeadersFolderOrganize'},
		{'POST	  | api/v2/kpointegration/SaveFolderOrganize', 'kpointegration|SaveFolderOrganize'},
		{'POST	  | api/v2/kpointegration/DeleteSelectedFolder/{1}', 'kpointegration|DeleteSelectedFolder|folderID|{1}'}
	}
end