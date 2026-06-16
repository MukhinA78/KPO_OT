package KPOINTEGRATIONS::RESTAPIMap::PSR

public Object apiMap inherits RESTIMPL::RESTAPIMap
	
	override boolean fEnabled = true
	override list fMap = {
		{'POST    | api/v2/kpointegration/setPermissionsBuyer', 'kpointegration|setPermissionsBuyer'}
	}
end
