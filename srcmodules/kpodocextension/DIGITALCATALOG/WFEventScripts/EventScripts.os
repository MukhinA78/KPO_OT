package DIGITALCATALOG::WFEventScripts

public object EventScripts inherits WFMAIN::CallbackEventScripts::GeneralCallbackScripts

	override	Boolean	fEnabled = false
	
	function assoc ok( dynamic data = undefined )
		
		return $DIGITALCATALOG.ok( data )
	end
	
	function Assoc err( Dynamic errMsg = 'Error', Dynamic args = undefined )
		
		return $DIGITALCATALOG.err( errMsg, args )
	end
	
	function void log( Dynamic errMsg, string fileName = $DIGITALCATALOG.fLogFileName )
		
		$DIGITALCATALOG.log( errMsg, fileName )
	end
end
