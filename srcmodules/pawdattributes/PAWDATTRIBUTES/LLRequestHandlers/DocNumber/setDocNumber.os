package PAWDATTRIBUTES::LLRequestHandlers::DocNumber

public object setDocNumber inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { 
		{ 'rules',		StringType, 'rules',		FALSE },
		{ 'objID',		IntegerType, 'objID',		FALSE } 
	}
	// {DocNum} - Tag for Document Number
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession();
		Dynamic		rules;
		Assoc		ret = Assoc{"ok":true, "errMsg":""};
		if( IsFeature( r, 'rules' ) && r.rules )
			rules = Web.FromJSON( r.rules )
			if!( rules ) 
				rules = {}
			end
			if( IsFeature( r, 'objID' ) /*&& r.objID*/ )
				if( IsFeature( r, 'template' ) && r.template )
					
				else
					ret = Assoc{"ok":false, "errMsg":"Missing parameter, template"}
				end
			else
				ret = Assoc{"ok":false, "errMsg":"Missing parameter, objID"}
			end
		else
			ret = Assoc{"ok":false, "errMsg":"Missing parameter Rules"}
		end
		if( ret.ok )
			ret = $PAWDATTRIBUTES.Utils.setDocNumber( prgCtx, r.objID, r.template, rules )
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end