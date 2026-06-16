package KPOMARKETING::Functions

public Object AttrUtils inherits KPOMARKETING::KPOMarketingRoot
	
	public integer DateCategoryAttrType = -7
	
	public integer DateFormAttrType = 301
	
	function Assoc GetCategoryAttributes(Dynamic category, String categoryPrefix = undefined)
		
		Dynamic key, attrDef, child, attrData = category.attrData
		Integer attrID, i
		String name, categoryName
		List result = {}
		
		if (!IsDefined(attrData) || !IsDefined(attrData.fDefinitions))
			return .OK(result)
		end
		
		for key in Assoc.Keys(attrData.fDefinitions)
			categoryName = attrData.fDefinitions.(key).DisplayName
			string currentPrefix =	IsDefined(categoryPrefix) && categoryPrefix != "" \
									? str.Format('%1.%2.', categoryPrefix, categoryName): ""
			if Length(attrData.fDefinitions.(key).Children) > 0
				
				for attrDef in attrData.fDefinitions.(key).Children
					attrID = attrDef.ID
					if attrDef.Type == $AttrTypeSet
						List values = attrData.fData.(key).Values[1].(attrID).Values
						
						if ( IsDefined( values ) && Length( values ) > 0 )
							for i = 1 to Length(values) 
								for child in attrDef.Children
									name = Length( values ) == 1 ? \
										  str.Format("%1%2.%3", currentPrefix, child.setName, child.DisplayName) \
										: str.Format("%1%2.%3.%4", currentPrefix, child.setName, i, child.DisplayName)
									List childValues = values[i].(child.Id).Values
									List addedList = .AddAttrValues(name, .AttrTypeIsDate(child.Type), childValues)
									if ( IsDefined( addedList ) && Length( addedList ) > 0 )
										result = {@result, @addedList}
									end
								end
							end
						end
					else
						name = str.Format("%1%2", currentPrefix, attrDef.DisplayName)
						List addedList = .AddAttrValues(name, .AttrTypeIsDate(attrDef.Type), \
								attrData.fData.(key).Values[1].(attrID).Values)
						
						if ( IsDefined( addedList ) && Length( addedList ) > 0 )
							result = {@result, @addedList}
						end
					end
				
				end
				
			end
		end
		
		return .OK(result)
	end
	
	function List AddAttrValues(string key, Boolean isDate, List values)
		List result = {}		
		string keyTemplate = ( Length( values ) == 1 ? "%1" : "%1.%2")
		
		if ( IsDefined( values ) && Length( values ) > 0 )
			Integer i
			for i = 1 to Length(values)
				Assoc item
				item.Key = str.Format(keyTemplate, key, i)
				item.Value = values[i]
				item.IsDate = isDate
				result = List.SetAdd( result, item )
			end
		end
	
		return result 
	end
	
	function Boolean AttrTypeIsDate(Integer attrType)
		return (attrType == .DateCategoryAttrType || attrType == $AttrTypeDate || attrType == $AttrTypeDatePopup || attrType == .DateFormAttrType)		
	end
	
end
