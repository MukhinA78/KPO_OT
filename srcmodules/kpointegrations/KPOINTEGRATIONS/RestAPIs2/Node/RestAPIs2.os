package KPOINTEGRATIONS::RestAPIs2::Node

public Object RestAPIs2 inherits RESTIMPL::RestAPIs2
	override string fResource = 'kpointegration'
	override boolean fEnabled = true
	
	function void result(objRef self, assoc res)
		
		if (res.ok)
			self.fResult = res
		else
			self.SetError(res.errMsg, "", 400)
		end
	end
	
	function void log(Dynamic errMsg, string fileName = $kpointegrations.fLogFileName)
		
		$KPOINTEGRATIONS.log(errMsg, fileName)
	end
end
