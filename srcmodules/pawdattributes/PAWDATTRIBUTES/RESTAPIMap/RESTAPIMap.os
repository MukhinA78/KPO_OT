package PAWDATTRIBUTES::RESTAPIMap

public object RESTAPIMap inherits RESTIMPL::RESTAPIMap
	override boolean fEnabled = true
	override list fMap = {
		{ 'GET    | api/v2/kpomembers', 'kpomembers|SearchUsers' },
		{ 'GET    | api/v2/kpomembers/getDisplayName/{1}', 'kpomembers|GetDisplayName|id|{1}' },
		{ 'PUT    | api/v2/kponodes/SetDocNumber', 'kponodes|SetDocNumber' },
		{ 'GET	  | api/v2/kponodes/getNodeName', 'kponodes|GetNodeName'},
		{ 'POST   | api/v2/pawdattributes/GetSearchLinkedObjects', 'pawdattributes|GetSearchLinkedObjects' },
		{ 'GET    | api/v2/pawdattributes/getSecurityTemplates', 'pawdattributes|GetSecurityTemplates' },
		{ 'GET	  | api/v2/pawdattributes/getSecurityTemplateRecord',	'pawdattributes|GetSecurityTemplateRecord'},
		{ 'GET    | api/v2/pawdattributes/geSqlPopUpData', 'pawdattributes|GeSqlPopUpData' },
		{ 'POST   | api/v2/pawdattributes/generateNewNickName', 'pawdattributes|GenerateNewNickName' },
		{ 'POST   | api/v2/pawdattributes/getSAPRequestValue', 'pawdattributes|GetSAPRequestValue' },
		{ 'GET    | api/v2/pawdattributes/getSAPTableData', 'pawdattributes|GetSAPTableData' }
	}
end