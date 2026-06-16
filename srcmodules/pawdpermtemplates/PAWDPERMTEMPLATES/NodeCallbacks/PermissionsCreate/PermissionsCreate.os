package PAWDPERMTEMPLATES::NodeCallbacks::PermissionsCreate

public object PermissionsCreate inherits PAWDPERMTEMPLATES::NodeCallbacks::NodeCallbacks
	override 	Boolean fEnabled = true;
	override	List fApplTypes = {144, 136};
	override function Assoc CBCategoriesUpdatePost(
		Object dapiCtx, 
		DAPINODE node, 
		Assoc updateInfo, 
		Dynamic context )
		
		Assoc		rtnVal	
		Dynamic		apiError
		String		errMsg	
		
		Boolean		ok		 = TRUE
		.doAction( node )
		if ( IsUndefined( rtnVal.OK ) )
			
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		return rtnVal
	end
	
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		
		Boolean		ok = TRUE
		.doAction( node )
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
	
		return rtnVal
	end
	
	function Assoc doAction( \
		DAPINODE	node
	)
		Boolean		go = false;
		List		defineDocCategories
		Assoc		ret = Assoc{"ok":false, "errMsg": "Undefined error"}
		Dynamic		webNode, llnode, nodeData, attrData, attrDefData, cat, attr, attrDef
		
		if ( IsNotError( node ) && IsDefined( node ) )
			webNode = $WebNode.WebNodes.GetItem( node.pSubType );
			if( IsNotError( webNode ) )
				llnode = WebNode.LLNode();
				if( IsNotError( llnode ) )
					go = true;
				else
					ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc() };
				end
			else
				ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc() };
			end
		else
			ret = Assoc{"ok":false, "errMsg": "Can not get node by objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc() };
		end
		if ( go )
			nodeData = llnode.NodeCategoriesGet( node );
		 	if( nodeData.OK )
		 		attrData = nodeData.AttrData;
		 		attrDefData = nodeData.AttrData.fDefinitions
				defineDocCategories  = nodeData.AttrData.AttrGroupList();
			else
				go = false
				ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String( node.pID ), "data": Assoc.CreateAssoc(), "version": node.pVERSIONNUM };
		 	end
		end
		
		if ( go )
			for cat in defineDocCategories
				for attr in attrData.fData.( cat ).values[1]
					for attrDef in attrDefData.( cat ).Children
						if( attrDef.ID == attr.ID )
							if( attrDef.Type == $PAWDATTRIBUTES_Security_Template_Attr )
								if( IsDefined( attr.Values[1] ) )
									ret = $PAWDPERMTEMPLATES.Utils.setNodeRightsByID( $sscommon.Utils.GetAdminPrgCtx(), node,  attr.Values[1] )
								end
							end
						end
					end
				end
			end
		end
		
		return	ret
	end
end
