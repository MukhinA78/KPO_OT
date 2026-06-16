package PAWDATTRIBUTES::RestAPIs2::pawdattributes

public object GenerateNewNickName inherits PAWDATTRIBUTES::RestAPIs2::pawdattributes::pawdattributes

	override	String	fAction = "GenerateNewNickName"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'nodeID', IntegerType, 'Object id', true, 0 }
					 }
		return prototypes
	end
	
	
	override function void SubclassExecute( ObjRef self )
		
		Boolean		ok = true
		ObjRef		prgCtx = self.fPrgCtx
		Dynamic		apiError
		String		errMsg, nn ='' 
		Assoc		data, envelope	= this.fEnvelope
		dynamic value = $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber( prgCtx )
		
		if( value )
			nn = "N" + Str.String( value )
		end
		 
		if( envelope.nodeID )
			$PAWDATTRIBUTES.Utils.SetNickNameNumber( prgCtx, envelope.nodeID, nn )
		end
		assoc	ret = $PAWDATTRIBUTES.Utils.getSearchLinkedObjects(
			prgCtx,
			envelope.objID,
			envelope.parentID,
			envelope.parentClassifications,
			envelope.nickname,
			envelope.documentname,
			envelope.withVersions,
			envelope.data
		)
		
		ok = true
		errMsg = ""
		
		if( ret.ok )
			data = assoc{"ok":true, "errMsg":"", "data": nn }
		else
			data = assoc{"ok":true, "errMsg":"", "data": assoc{ "data":"" } }
		end
		
		ok = data.ok
		errMsg = data.errMsg
		
		if( ok )
			self.fResult = data.data
			self.fStatusCode = 200
		else
			self.SetError( errMsg, Undefined, 400, apiError )
			self.fStatusCode = 400
		end
	end
end