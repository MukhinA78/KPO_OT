package KPOINTEGRATIONS::RESTAPIMap::Signing

public Object map2 inherits RESTIMPL::RESTAPIMap
	
	override boolean fEnabled = true
	override list fMap = {
		{ 'POST    | api/v2/kposigning/AddSignatureInfo/{1}', 'kposigning|AddSignatureInfo|doc_id|{1}' },
		{ 'POST    | api/v2/kposigning/GetSignatureInfo/{1}', 'kposigning|GetSignatureInfo|doc_id|{1}' }
	}
end
