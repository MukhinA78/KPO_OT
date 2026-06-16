package KPOEDPM::RestAPIs2::edpmcontservice

public Object GetUserSettings inherits KPOEDPM::RestAPIs2::edpmcontservice::edpmcontservice

	override	String	fAction = "GetUserSettings"
	
	override function List GetPrototypes()

		List		prototypes
		
		prototypes = { @prototypes,
						{ 'userlogin'	, StringType	, 'User login'		, false	,	undefined }
		}

		return prototypes

	end
	
	override function Void SubclassExecute(
		ObjRef		self )
		
		objRef		prgCtx = self.fPrgCtx
		String		login = self.fEnvelope.userlogin
		Assoc		res = $KPOEDPM.ServiceUtils.getSettingsByUserLogin( prgCtx, login )
		
		self.fResult = res
		
	end

end
