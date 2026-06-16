package PAWDATTRIBUTES::RestAPIs2::kponodes

public object GetNodeName inherits PAWDATTRIBUTES::RestAPIs2::kponodes::kponodes
	
	override	String	fAction = "GetNodeName"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'id', IntegerType, 'Object id', false, undefined }
					 }
		return prototypes
	end
	
	
	override function void SubclassExecute( ObjRef self )

		Assoc		data = assoc{"ok":false,"data":"", "errMsg":""}
		Boolean		ok = true
		ObjRef		prgCtx = self.fPrgCtx
		Dynamic		apiError
		String		errMsg
		
		Assoc		envelope	= this.fEnvelope
		
		DAPINODE node  = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, envelope.id )
		if IsDefined(node) || IsNotError(node)
			data = Assoc{"ok":true, "data":assoc{
				"id":envelope.id, 
				"name":node.pName,
				"link": .getUrl(.fRequest ) + "/app/nodes/" + str.string( envelope.id ) + "/metadata/navigator" }
			}
		else
			data.errMsg = "Can't get node by ID=" + str.string( envelope.id )
		end
		ok = data.ok
		errMsg = data.errMsg
		
		if( ok )
			self.fResult = data
			self.fStatusCode = 200
		else
			self.SetError( errMsg, Undefined, 400, apiError )
			self.fStatusCode = 400
		end
	end
	
	function getUrl( dynamic r )
		string serverProtocol = Str.Lower( r.SERVER_PROTOCOL[1 : 4] ) 
		if( serverProtocol == 'http' )
			return "http://" + r.SERVER_NAME + r.SCRIPT_NAME
		else
			return "https://" + r.SERVER_NAME + r.SCRIPT_NAME
		end
	end
end