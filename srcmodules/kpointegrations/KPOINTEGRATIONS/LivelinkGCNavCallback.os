package KPOINTEGRATIONS

public object LivelinkGCNavCallback inherits WEBLL::NavigationCallback::LivelinkNavigationCallback::LivelinkGCNavCallback
	
	override	Boolean	fEnabled = true
	
	override function Assoc Execute( \
		Object		prgCtx, \
		Record		request )
		
		Dynamic		apiError
		String		errMsg
		Assoc		items, retVal,
					checkVal, dividerItem,
					item_1, item_2, item_3
		
		Boolean		ok = true
		
		if ( IsUndefined( prgCtx ) )
			if ( IsFeature( request, "prgCtx" ) && IsDefined( request.prgCtx ) )
				prgCtx = request.prgCtx
			else
				checkVal = $WEBLL.WebUtils.GetProgramSessionFromRequest( request )
				if ( checkVal.ok == true )
					prgCtx = checkVal.prgCtx
				else
					ok = FALSE
					errMsg = checkVal.errMsg
					apiError = checkVal.apiError
				end
			end
		end
		
		// check to see if the user has warehouse manager privilege
		
		if ( ok && IsNotError( prgCtx ) )
			
			dividerItem = ._NewItem()
			dividerItem.func_url = ""
			dividerItem.name = "-"
			
			item_1 = ._NewItem() 
			item_1.func_url = "?func=kpointegration.UpdateCategories"
			item_1.name = "Update / Upgrade categories"
			
			item_2 = ._NewItem() 
			item_2.func_url = "?func=kpointegration.assignAttrValue"
			item_2.name = "Assign attribute value from root folder"
			
			item_3 = ._NewItem() 
			item_3.func_url = "?func=kpointegration.clearCN"
			item_3.name = "Clear CN (complete number)"
			
			if ( IsDefined( prgCtx ) && \
				$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) == true )
				dividerItem.enabled = true
				item_1.enabled = true
				item_2.enabled = true
				item_3.enabled = true
			else
				dividerItem.enabled = false
				item_1.enabled = false
				item_2.enabled = false
				item_3.enabled = false
			end	
			//$WebLL.WebUtils.AddMenu( '40', "Admin tools" )
			items.( '20' + .mSectionTwo + "20.0" ) = dividerItem
			items.( '20' + .mSectionTwo + "50.0" ) = item_1
			items.( '20' + .mSectionTwo + "70.0" ) = item_2
			items.( '20' + .mSectionTwo + "80.0" ) = item_3
		else
			ok = FALSE
			errMsg = Str.String( prgCtx )
			apiError = prgCtx
		end
		
		retVal.ok = ok
		retVal.apiError = apiError
		retVal.errMsg = errMsg
		retVal.items = items
		
		return retVal
	end
end
