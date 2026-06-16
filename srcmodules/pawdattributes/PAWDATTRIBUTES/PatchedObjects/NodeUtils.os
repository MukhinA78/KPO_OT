
package PAWDATTRIBUTES::PatchedObjects

public object NodeUtils inherits CMBASE::NodeUtils //PAWDATTRIBUTES::PatchedObjects::Patch 
	
	//private object objectAttrData = CMBASE::NodeUtils
	
	 
	override script GetCategoryValue	
		
		// Returns the attribute value for the specified category and attribute name.
		//
		// Parameters:
		//		prgCtx			Context
		//		categories		All categories of the node
		//		catId			ID of the category
		//		name			Name or id of the category attribute
		//
		// Returns:
		//		The value of category attribute
	
		function Dynamic GetCategoryValue(Object prgCtx, Assoc categories, Integer catId, Dynamic name)
		
			Dynamic retVal
		
			List attrSet = categories.AttrData.AttrGroupList()
			List l
			List as
			for as in attrSet
				if catId in as
					l = as
					break
				end
			end
			
			if IsDefined(categories.AttrData.fDefinitions.(l))
				
				Assoc cat
				for cat in categories.AttrData.fDefinitions.(l).Children
					if IsDefined(cat.Children) // AttrSet
						Assoc child
						for child in cat.Children
							if child.DisplayName == name || child.ID == name
								List values = categories.AttrData.fData.(l).Values[ 1 ].(cat.ID).Values[1].(child.ID).Values
								retVal = GetValue(prgCtx, child, values)
								break
							elseif (cat.DisplayName == name || cat.ID == name) \
								&& (Str.CmpI(child.DisplayName, "name") == 0) // When name specifies a Set, we look for a attribute with the name "name"
								
								Dynamic values = categories.AttrData.fData.(l).Values[ 1 ].(cat.ID).Values
								retVal = {}
								Integer i
								for i = 1 to Length(values)
									String s = GetValue(prgCtx, child, Values[i].(child.ID).Values)
									if IsDefined(s)
										retVal = {@retVal, s}
									else // try the next attribut (workaround for cpdb company groups
										s = GetValue(prgCtx, child, Values[i].(child.ID+1).Values)
										if IsDefined(s)
											retVal = {@retVal, s}
										end
									end
								end
								return retVal
							end
						end
					elseif cat.DisplayName == name || cat.ID == name
						List values = categories.AttrData.fData.(l).Values[ 1 ].(cat.ID).Values
						retVal = GetValue(prgCtx, cat, values)
						break
					end
				end
			end
			return retVal
		end
		
		function Dynamic GetValue(Object prgCtx, Assoc attrDef, List values)
		
			//
			// Get the date format based on the current language setting of the user
			// rather than using the system default setting
			//
			
			String		displayDateFormat = $LLIAPI.FormatPkg.GetHTMLDateFormatString()
			
			if ( attrDef.type == .ATTR_TYPE_CPDBNAME || attrDef.type == .ATTR_TYPE_CPDBGROUP )
			
				return values[1]
				
			elseif ( attrDef.type == .ATTR_TYPE_USER )
			
				Integer i
				List ret
				for i in values
					if IsDefined(i)
						String s = $LLIAPi.UsersPkg.UserDisplayNameGet(prgCtx, i)
						ret = {@ret, s}
					end
				end
				
				return ret
				
			elseif ( attrDef.type == .ATTR_TYPE_DATEFIELD || attrDef.type == .ATTR_TYPE_CALENDARATTR || attrDef.type == .ATTR_TYPE_DATEPOPUP )
			
				List ret
				Dynamic d
				for d in values
					ret = {@ret, $LLIAPI.FormatPkg.FormatDate( d, displayDateFormat )}
				end
				
				return ret
			elseif ( attrDef.type == 600 )
			
				return $kpodictionaries.Utils.getDisplayValue( prgCtx, attrDef.DictionaryID, attrDef.DictionaryTableName, attrDef.CurrentPrimaryKey, values ) 
			else
			
				return values
			end
		end
	endscript
	
	/*
	public function New()
	
		Dynamic _new = OS.NewTemp( this )
		.WrapScript( .objectAttrData, 'GetCategoryValue', .GetCategoryValue )
		
		return _new
	end
	 */
end