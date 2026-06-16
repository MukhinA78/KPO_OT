package PAWDATTRIBUTES::RestAPIs2::pawdattributes

public object GetSecurityTemplateRecord inherits PAWDATTRIBUTES::RestAPIs2::pawdattributes::pawdattributes

	override	String	fAction = "GetSecurityTemplateRecord"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'id', IntegerType, 'id', TRUE, 0 }
					}
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )

		Boolean		ok = true
		ObjRef		prgCtx = self.fPrgCtx
		Dynamic		apiError
		String		errMsg
		Assoc		data, envelope	= this.fEnvelope
		
		string	templateName = $PAWDPERMTEMPLATES.Utils.getTemplateNameByID(
			prgCtx,
			envelope.id
		)
		
		ok = true
		errMsg = ""
		if( templateName )
			data = assoc{"ok":true, "errMsg":"", "data": Assoc{"id":envelope.id,"name":templateName} }
		else
			data = assoc{"ok":true, "errMsg":"", "data": assoc{ "data":{} } }
		end
		
		ok = data.ok
		errMsg = data.errMsg
		
		if ( ok )
			self.fResult = data.data
			self.fStatusCode = 200
		else
			self.SetError( errMsg, Undefined, 400, apiError )
			self.fStatusCode = 400
		end
	end
end

