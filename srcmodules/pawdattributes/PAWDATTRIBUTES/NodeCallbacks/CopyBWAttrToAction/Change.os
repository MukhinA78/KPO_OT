package PAWDATTRIBUTES::NodeCallbacks::CopyBWAttrToAction

public object Change inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 

	override Boolean fEnabled = true
	override List fSubTypes = {848}
	
	override function Assoc CBCategoriesUpdatePost( Object dapiCtx, DAPINODE node, Assoc updateInfo, Dynamic context )
		
		//if dapiCtx.fSession.Login.UserID == 1000
		//	return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		//end
		Boolean		go = false
		Dynamic		buyerCategory, buyerAttribute, item, prgCtx	=	dapiCtx.fprgCtx
		Dynamic		nodeData, settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'copyBWAttrToActionsSettings' ),
					webNode = $WebNode.WebNodes.GetItem( node.pSubType )
		if( IsNotError( webNode ) )
			Dynamic llnode = WebNode.LLNode()
			if( IsNotError( llnode ) )
				nodeData = llnode.NodeCategoriesGet( node )
			 	if( nodeData.OK )
					List businessWorkspaceCategories  = nodeData.AttrData.AttrGroupList()
					if( businessWorkspaceCategories && Length( businessWorkspaceCategories ) > 0 )
						
						if( isFeature( settings, 'buyerCategory' ) )
							buyerCategory = ( Type( settings.buyerCategory ) == StringType )? Str.StringToValue( settings.buyerCategory ): settings.buyerCategory
						end
						
						if (isFeature ( settings, 'buyerAttribute') )
							buyerAttribute = ( Type( settings.buyerAttribute ) == StringType )? Str.StringToValue( settings.buyerAttribute ): settings.buyerAttribute
						end
						
						for item in businessWorkspaceCategories
							if ( item[1] == buyerCategory )
								go = true
								break
							end
						end
						
						if( go )
							go = false
							for item in updateInfo.valueChanges
								if( item.CatID == buyerCategory && item.AttrID == buyerAttribute && item.Old != item.New )
									go = true
									break
								end
							end
						end
					end
				end
			end
		end
		
		if ( go )
			Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, "select * from [CNPProfileBuyersChange] where NodeID=:A1", true, {node.pID} )
			if( res.ok && Length( res.data ) == 0 )
				
				$PAWDATTRIBUTES.Utils.copyAttrsToChildFolders( prgCtx, node,  nodeData )
				
				$SSCOMMON.Utils.execSQL( prgCtx, this, "insert into [CNPProfileBuyersChange] ( [NodeID] ) values ( :A1 )", true, {node.pID} )
			end
		end
		
		return Assoc{"OK":true}
	end
end