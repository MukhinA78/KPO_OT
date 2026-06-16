package PAWDATTRIBUTES::AdminLLRequestHandler::SystemNameAttributeSettings

public object saveSystemNameAttributeSettings inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	List	fPrototype = { 
		//{ 'permitedclassification', 2, 'permitedclassification', true },
		//{ 'deniedclassification', 2, 'deniedclassification', true } 
	}
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
		Object		prgCtx	 = .PrgSession()
		Dynamic		data
		Assoc		ret = Assoc{ "ok":false,"errMsg":"Undefined error" }
		Boolean		go = false;
		if( r.permitedclassification )
			if( r.deniedclassification )
				if( r.deniedclassification != r.permitedclassification )
					go = true;
				else
					ret = Assoc{ "ok":false,"errMsg":[PAWDATTRIBUTES_HTML_LABEL.YouCanNotSetTheSameClassificationXLATEMsg] }
				end
			else
				//ret = Assoc{ "ok":false,"errMsg":[PAWDATTRIBUTES_HTML_LABEL.deniedClassificationNoFillXLATEMsg] }
				go = true;
			end
		else
			//ret = Assoc{ "ok":false,"errMsg":[PAWDATTRIBUTES_HTML_LABEL.permitedClassificationNoFillXLATEMsg] }
			go = true;
		end
		if( go )
			data = Assoc{ "permitedclassification":(r.permitedclassification)?Str.StringToValue( r.permitedclassification ):Undefined, "deniedclassification":(r.deniedclassification)?Str.StringToValue( r.deniedclassification ):Undefined }
			if( data && IsNotError( data ) )
				CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'SystemNameAttributeSettings', data )
				ret = Assoc{'ok':true, 'errMsg':''}
			else
				ret = Assoc{"ok":false, "errMsg":"Incorrect saved data"}
			end
		end
		String	resultStr = $SSCOMMON.Utils.toJSON( ret )
		return	$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr )
	end
end
