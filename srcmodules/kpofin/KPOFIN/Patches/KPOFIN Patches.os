package KPOFIN::Patches

public object #'KPOFIN Patches'# inherits KPOCUSTRT::Patch
	override	String	fDisplay = 'KPOFIN'
	override	Boolean	fEnabled = true
	public 		Object	AttrUtils = KPOFIN::Patches::BrokerUtil //add parentID param in cache assoc
	public 		Object	NewSearch = KPOFIN::Patches::NewSearch //add parentID param in response data
	public 		Object	SearchCache = KPOFIN::Patches::SearchCache //add parentID param in new request data
	public 		Object	ExecuteExtCmd = KPOFIN::Patches::ExecuteExtCmd //add parentID param in data object
end
