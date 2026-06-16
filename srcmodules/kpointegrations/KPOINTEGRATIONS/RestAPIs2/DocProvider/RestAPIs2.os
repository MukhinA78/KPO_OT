package KPOINTEGRATIONS::RestAPIs2::DocProvider

public Object RestAPIs2 inherits RESTIMPL::RestAPIs2
	override string fResource = 'kpodocprovider'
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
