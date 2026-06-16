package KPOFIN::LLRequestHandlers

public object #'KPOFIN LLRequestHandler'# inherits WEBLL::LLRequestHandler
	override	String	fFuncPrefix = 'kpofin'
	
	function String generateMessage(Assoc retVal)
		String value
		if IsDefined(retVal.errMsg) && length(retVal.errMsg) > 0
			value = retVal.errMsg
		else
			if retVal.ok
				value = "Success!"
			else
				value = "Error!"
			end
		end
		Assoc	options = Assoc{"type" : "Messages",
								"style" : retVal.ok ? "success" : "error",
								"values" : { value } }
		return .HTMLControl( options ) 
	end
	
	function void log( Dynamic errMsg, string fileName = $Kpofin.fLogFileName )
		
		$Kpofin.log( errMsg, fileName )
	end
end
