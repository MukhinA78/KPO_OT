package SSCOMMON

public object SSCOMMONLivelinkGCNavCallback inherits WEBLL::NavigationCallback::LivelinkNavigationCallback::LivelinkGCNavCallback
	
	override	Boolean	fEnabled = true
	
	override function Assoc Execute( \
		Object		prgCtx, \
		Record		request )
		
		Dynamic		apiError
		String		errMsg
		Assoc		items, retVal,
					checkVal, dividerItem,
					item_1, item_2,
					item_3,
					item_4, item_5,
					item_6
		
		Boolean		ok		= TRUE
		
		if ( IsUndefined( prgCtx ) )
			if ( IsFeature( request, "prgCtx" ) && IsDefined( request.prgCtx ) )
				prgCtx = request.prgCtx
			else
				checkVal = $WEBLL.WebUtils.GetProgramSessionFromRequest( request )
				if ( checkVal.ok == TRUE )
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
			item_1.func_url = "?func=pawdpermtemplates.UGAdmin"
			item_1.name = [PAWDPERMTEMPLATES_HTML_LABEL.UsersAndGroupsAdmins]
			
			item_2 = ._NewItem() 
			item_2.func_url = "?func=pawdpermtemplates.CheckDuplicatePerms"
			item_2.name = [PAWDPERMTEMPLATES_HTML_LABEL.CheckDuplicatePerms]
			
			item_3 = ._NewItem() 
			item_3.func_url = "?func=pawdpermtemplates.exclusionusers"
			item_3.name = "Exclusion users by temporary access"
			
			item_4 = ._NewItem() 
			item_4.func_url = "?func=kpohr.UpdateCategoryValueFromSQLData"
			item_4.name = "Update category value from SQL data"
			
			item_5 = ._NewItem() 
			item_5.func_url = "?func=sscommon.ExportUesersToGroups"
			item_5.name = "Import users to groups"
			
			item_6 = ._NewItem() 
			item_6.func_url = "?func=sscommon.AssocToJson"
			item_6.name = "Assoc to Json"
			
			if ( IsDefined( prgCtx ) && \
				$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) == TRUE )
				dividerItem.enabled = true
				item_1.enabled = true
				item_2.enabled = true
				item_3.enabled = true
				item_4.enabled = true
				item_5.enabled = true
				item_6.enabled = true
			else
				dividerItem.enabled = false
				item_1.enabled = false
				item_2.enabled = false
				item_3.enabled = false
				item_4.enabled = false
				item_5.enabled = false
				item_6.enabled = false
			end	
			//$WebLL.WebUtils.AddMenu( '40', "Admin tools" )
			items.( '20' + .mSectionTwo + "20.0" ) = dividerItem
			items.( '20' + .mSectionTwo + "30.0" ) = item_1
			items.( '20' + .mSectionTwo + "40.0" ) = item_2
			items.( '20' + .mSectionTwo + "60.0" ) = item_3
			items.( '20' + .mSectionTwo + "90.0" ) = item_4
			items.( '20' + .mSectionTwo + "100.0" ) = item_5
			//Tools menu
			items.( '12' + .mSectionOne + "30.0" ) = item_6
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
