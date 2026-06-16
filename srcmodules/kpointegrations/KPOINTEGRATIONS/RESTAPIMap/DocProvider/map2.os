package KPOINTEGRATIONS::RESTAPIMap::DocProvider

public Object map2 inherits RESTIMPL::RESTAPIMap
	
	override boolean fEnabled = true
	override list fMap = {
		{ 'POST    | api/v2/kpodocprovider/AddDocument', 'kpodocprovider|AddDocument' },
		{ 'POST    | api/v2/kpodocprovider/test', 'kpodocprovider|test' }
	}
end
