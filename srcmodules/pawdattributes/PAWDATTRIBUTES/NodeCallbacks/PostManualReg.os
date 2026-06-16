package PAWDATTRIBUTES::NodeCallbacks

public object PostManualReg inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 
	
	override 	Boolean fEnabled = true
	override	List fApplTypes = {144, 136}
	
	override function Assoc CBCopyPost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		copyInfo, \
		Dynamic		context )
		
		Assoc		rtnval
		String		errMsg
		Dynamic		apiError
		
		Boolean		ok = TRUE
		Dynamic		cat, attr, attrDef, nodeData, attrData, attrDefData, defineDocCategories, c, webNode, llnode, ret, 
					copiedNode = copyInfo.copiedNode
		List		catList
		if ( IsNotError( copiedNode ) && IsDefined( copiedNode ) )
			webNode = $WebNode.WebNodes.GetItem( copiedNode.pSubType );
			if( IsNotError( webNode ) )
				llnode = WebNode.LLNode();
				if( IsNotError( llnode ) )
					ret = Assoc{"ok":true, "errMsg":""};
				else
					ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( copiedNode.pID ) };
				end
			else
				ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String( copiedNode.pID ) };
			end
		else
			ret = Assoc{"ok":false, "errMsg": "Can not get node by objID = " + Str.String( copiedNode.pID ) };
		end
		
		if( ret.ok )
			nodeData = llnode.NodeCategoriesGet( copiedNode );
		 	if( nodeData.OK )
		 		attrData = nodeData.AttrData;
		 		attrDefData = nodeData.AttrData.fDefinitions;
				defineDocCategories  = nodeData.AttrData.AttrGroupList();
				for c in defineDocCategories
					catList = List.SetAdd( catList, c[1] );
				end
			else
				ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String( copiedNode.pID ) };
		 	end
		end
		Boolean br = false
		if( ret.ok && defineDocCategories && attrData && attrDefData )
			for cat in defineDocCategories
				for attr in attrData.fData.( cat ).values[1]
					for attrDef in attrDefData.( cat ).Children
						if( attrDef.ID == attr.ID )
							if( attrDef.Type == $PAWDATTRIBUTES_String_Document_Number_Attr )
								attrData.fData.( cat ).values[1].( attr.ID ).Values[1] = '';
								br = true
							end
						end
						if( br )
							break;
						end
					end
					if( br )
						break;
					end
				end
				if( br )
					break;
				end
			end
		end
		if( br )
			llnode.NodeCategoriesUpdate ( copiedNode, attrData )
		end
		if IsUndefined( rtnval.OK )	
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end