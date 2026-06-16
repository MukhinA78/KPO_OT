package PAWDATTRIBUTES::RestAPIs2::members

public object GetDisplayName inherits PAWDATTRIBUTES::RestAPIs2::members::kpomembers
	
	override	String	fAction = "GetDisplayName"
	
	override function List GetPrototypes()
		
		List	prototypes
		
		prototypes = {@prototypes,
			{'id', IntegerType, 'ID', true, undefined}
		}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		
		RecArray u = UAPI.GetByID(prgCtx.uSession().fSession, self.fEnvelope.id)
		string	lName = (u[1].LastName)?u[1].LastName:"",
		fName= (u[1].FirstName)?u[1].FirstName:""
				
		String fullName = lName + ", " + fName + " (" + u[1].Name + ")"
		.result(self, "", assoc{"ok":true, "data":fullName})
	end
	
	function void result(objRef self, string apiError, assoc res)
		
		if (res.ok)
			
			self.fResult = res
			self.fStatusCode = 200
		else
			
			self.SetError(res.errMsg, Undefined, 400, apiError)
			self.fStatusCode = 400
		end
	end
end