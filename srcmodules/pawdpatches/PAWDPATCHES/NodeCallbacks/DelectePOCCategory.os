package PAWDPATCHES::NodeCallbacks

public object DelectePOCCategory inherits PAWDPATCHES::NodeCallbacks
	
	override 	Boolean fEnabled = false
	override	List fApplTypes = {848}
	
	override function Assoc CBCategoriesUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context )
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError, delCat 
		Integer		i
		Boolean		ok = true, go = false, doDelete = false;
		List		categoryList
		Object		prgCtx = dapiCtx.fPrgCtx;
		Assoc		dNodeData
		Dynamic 	clssif, cl, cRet, def, item, child, settings, llnode, webNode = $WebNode.WebNodes.GetItem( node.pSubType );
		
		//-----------Is this post-award object---------------------------------------------------------
		cRet = CAPI.IniGet( dapiCtx.fprgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
		if IsNotError( cRet ) && IsDefined( cRet )
			if IsFeature( cRet, 'classMain' ) && IsDefined( cRet.classMain )
				clssif = $Doctemplates.Util.GetClassifications( dapiCtx.fprgCtx, node, true )
				if ( clssif.ok )
					for cl in clssif.data
						if ( cl.pID == cRet.classMain )
							go = true
						end
					end
				end
			end
		end
		if( go )
			settings = $PAWDPatches.Utils.getDeletedCategorySettings( prgCtx );
			if(	settings && settings.ok )
				settings =	settings.settings
			end 
			if ( settings	&& settings.deletedCategory \
							&& settings.deletedDefAttrCategory \ 
							&& settings.deletedDefAttrCategoryAttribute \ 
							&& settings.deletedDefAttrValue
			)
				if( IsNotError( webNode ) )	 
					llnode = WebNode.LLNode();
					if( !IsError( llnode ) ) 
						dNodeData = llnode.NodeCategoriesGet( node );
						categoryList = dNodeData.AttrData.AttrGroupList();
						for item in categoryList
							if( item[1] == settings.deletedCategory  )
								go = true
								delCat = item
								break
							end
						end
					end
				end
			end
			if( go && dNodeData.OK )
				for ( i = 1; i <= Length( categoryList ); i += 1 )
					def = dNodeData.AttrData.fDefinitions.( categoryList[i] )
					for child in def.Children
						if( categoryList[i][1] == settings.deletedDefAttrCategory && child.ID == settings.deletedDefAttrCategoryAttribute )
							if ( Str.Upper( dNodeData.AttrData.fData.( categoryList[i] ).Values[1].( child.ID ).Values[1] ) == Str.Upper( settings.deletedDefAttrValue ) )
								doDelete = true
								Assoc.Delete( dNodeData.AttrData.fData, delCat )
								Assoc.Delete( dNodeData.AttrData.fDefinitions, delCat )
							end
							break;
						end
					end
				end
			end
			if ( doDelete )
				llNode.NodeCategoriesUpdate( node, dNodeData.AttrData )
			end
		end
		if IsUndefined( rtnVal.OK )	
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		
		return rtnVal
	end
end
