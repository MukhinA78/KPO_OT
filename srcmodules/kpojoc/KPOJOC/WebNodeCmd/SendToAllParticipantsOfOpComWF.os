package KPOJOC::WebNodeCmd

public object SendToAllParticipantsOfOpComWF inherits KPOJOC::WebNodeCmd::KPOJOCWebNodeCmd
	override	String	fName = "Send to all participants of WF"
	override	String	fQueryString = "func=kpojoc.sendToAllParticipantsOfWF&objID=%1&WF=%2"
	override	Boolean	fEnabled = true
	override function String _QueryString(\
			Record		args,\
			Dynamic		node )

		String		queryString

		queryString = Str.Format( .fQueryString, node.dataID, "OpCom" )

		return queryString

	end

	override function Boolean _SubclassIsEnabled(\
			Object	prgCtx,\				//	Program session.
			Dynamic	node,\					//	WebNodes view row.
			Dynamic	parent = Undefined )	//	WebNodes view row.

		Dynamic settings = $KPOJOC.ResolutionsUtils.GetOpComSettings( prgCtx )

		if( isError( settings ) || \
			!IsFeature( settings, 'statusCategory' ) || \
			settings.statusCategory == 0 || \
			!IsFeature( settings, 'statusAttr' ) || 
			settings.statusAttr == 0 || \
			!IsFeature( settings, 'status_approved' ) ||
			settings.status_approved == 0
		)

			return false 

		end

		DAPINODE _node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID )
		if !isDefined( _node ) || isError( _node )
			return false
		end
		assoc res = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, _node, TRUE )
		if( !res.ok )
			return false
		end
		dynamic value, cat, attr, attrData = res.attrData
		list categories = assoc.keys( attrData.fData )
		for cat in categories
			if( cat[1] == settings.docTypeCategory )
				for attr in assoc.keys( attrData.fData.( cat ).values[ 1 ] )
					if( str.string( attr ) == str.string( settings.docTypeAttr ) )
						
						value = attrData.fData.( cat ).values[ 1 ].( attr ).Values[1]
						if( str.string( value ) == str.string( settings.joc_resolution_type ) )
							return true
						end
					end
				end
			end
		end
		
		return false
	end
end
