package KPOINTEGRATIONS::RestAPIs2::ExternalApproval

public Object ExternalApproval inherits RESTIMPL::RestAPIs2
	override string fResource = 'externalapproval'
	override boolean fEnabled = true
	
	function void result( objRef self, assoc res )
		if ( res.ok )
			self.fResult = res
			//self.fStatusCode = 200
		else
			self.SetError( res.errMsg, "", 400)
			//self.fStatusCode = 400
		end
	end
end
