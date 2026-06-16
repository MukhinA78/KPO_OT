package SSCOMMON::LLRequestHandlers

public object GetSSSystemTypes inherits SSCOMMON::SSCommonLLRequestHandler
	
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
					
		Object		prgCtx	= .PrgSession()
		Dynamic		ret;
		Integer		selectedValueID;
		String		query;
		if( IsFeature( r, 'selectedValueID' ) )
			if( r.selectedValueID != '' )
				selectedValueID = r.selectedValueID;
			else
				selectedValueID = undefined;
			end
		else
			selectedValueID = undefined;
		end
		if( IsFeature( r, 'query' ) )
			query = r.query;
		else
			query = undefined;
		end
		Assoc DocumensTypes = $SSATTRIBUTES.Utils.GET_DOCOMENTTYPE_LIST( prgCtx, false, 50, selectedValueID, query )
		if( DocumensTypes.OK )
			ret = DocumensTypes.value;
		else
			ret  = {};
		end
		String 		result = $SSCOMMON.Utils.toJSON( ret );
		$SSCOMMON.Utils.sendJSON( ctxOut, this, result );
		return	undefined;	
	end
end
