package KPOEDPM::RestAPIMap

public Object edpmcontservice inherits RESTIMPL::RESTAPIMap

	override	Boolean	fEnabled = TRUE
	override	List	fMap = {
						{ 'POST	  | api/v2/edpmcontservice/GetUserSettings/{1}',				'edpmcontservice|GetUserSettings|userlogin|{1}'},
						{ 'POST	  | api/v2/edpmcontservice/GetOutgoingFolderStructure/{1}',		'edpmcontservice|GetOutgoingFolderStructure|folderid|{1}'}
	}

end
