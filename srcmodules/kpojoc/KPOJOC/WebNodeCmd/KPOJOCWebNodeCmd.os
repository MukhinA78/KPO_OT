package KPOJOC::WebNodeCmd

public object KPOJOCWebNodeCmd inherits WEBNODE::WebNodeCmd
	
	override	String	fQueryString = "func=kpojoc.addAttachments&objID=%1&type=%2"
	override	integer  fMenuSectionId = 0
	override	boolean  fIncludeNextUrl = true
	string	fType
	override function List _Nodetypes()
		return	{ 144 }
	end
	
	override function String _QueryString(\
		Record		args, \
		Dynamic		node )
		
		String		queryString
		
		queryString = Str.Format( .fQueryString, node.dataID, .fType)
		
		return queryString
	end
	
	override function Boolean _SubclassIsEnabled( \
		Object	prgCtx,\				//	Program session.
		Dynamic	node,\					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		
		Dynamic item, settings = $KPOJOC.ResolutionsUtils.getResolutionsSettings( prgCtx ) 
		if( isError( settings ) || \
			!IsFeature( settings, 'classificationAllowingAddingAttachments' ) || \
			settings.classificationAllowingAddingAttachments == 0 || \
			!IsFeature( settings, 'draftAttachClassification' ) || settings.draftAttachClassification == 0 || \
			!IsFeature( settings, 'executedAttachClassification' ) || settings.executedAttachClassification == 0 || \
			!IsFeature( settings, 'classificationDraftSupportingMaterials' ) || settings.classificationDraftSupportingMaterials == 0
		)
			return false
		end
		DAPINODE _node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID );
		if( isUndefined( _node ) || IsError( _node ) )
			return false
		end
		Assoc ncs = $Doctemplates.Util.GetClassifications( prgCtx, _node )
		if( !ncs.ok )
			return false
		end
		boolean stat = $LLIapi.NodeUtil.CheckPermissions( _node, { $PModify } )
		if( !stat )
			return false
		end
		boolean eneble = false, disable = true
		for item in ncs.data
			if( item && item.pID == settings.classificationAllowingAddingAttachments )
				eneble = true
			end
			if( item && item.pID == settings.draftAttachClassification )
				disable = false
			end
			if( item && item.pID == settings.executedAttachClassification )
				disable = false
			end
			if( item && item.pID == settings.classificationDraftSupportingMaterials )
				disable = false
			end
		end
		if( eneble && disable )
			return true
		end
		return false
	end
end
