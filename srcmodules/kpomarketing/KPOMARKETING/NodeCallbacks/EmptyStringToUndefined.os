package KPOMARKETING::NodeCallbacks

public Object EmptyStringToUndefined inherits KPOMARKETING::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {848} 
	
	function void Execute(Assoc updateInfo)
	
		Dynamic key, attrDef, attrID, child
		Integer i
		
		Dynamic attrData = IsFeature(updateInfo, "attrData") ? updateInfo.attrData : updateInfo.attrDataObj
		if!( IsDefined(attrData) )
			return
		end
		
		for key in Assoc.Keys(attrData.fDefinitions)
			
			if !( Length(attrData.fDefinitions.(key).Children) > 0 )
				continue
			end
				
			for attrDef in attrData.fDefinitions.(key).Children
				attrID = attrDef.ID
				if attrDef.Type == $AttrTypeSet
					List values = attrData.fData.(key).Values[1].(attrID).Values
					
					if !( IsDefined( values ) && Length( values ) > 0 )
						continue
					end
					for i = 1 to Length(values) 
						for child in attrDef.Children
							
							List childValues = values[i].(child.Id).Values
							if!( child.Type == $AttrTypeLLAttrStringTable && IsDefined( childValues ) && Length( childValues ) > 0 )
								continue
							end
							
							Integer j
							for j = 1 to Length(childValues)
								if(childValues[j] == '')
									attrData.fData.(key).Values[1].(attrID).Values[i].(child.Id).Values[j] = undefined
								end
							end
						end
					end
				else
					
					List atrValues = attrData.fData.(key).Values[1].(attrID).Values
					if!(attrDef.Type == $AttrTypeLLAttrStringTable && IsDefined( atrValues ) && Length( atrValues ) > 0)
						continue
					end
					Integer index
					for index = 1 to Length(atrValues)
						if(atrValues[index] == '')
							attrData.fData.(key).Values[1].(attrID).Values[index] = undefined
						end
					end
				end
			end
		end
	end
	
	/**
	 * Callback which is executed after a node is created but before NodeCreateSubclassPost is called.
	 *
	 * To access multilingual metadata you need to access node.pMultilingual which
	 * is a RecArray in the following format:
	 * 	LanguageCode	- a string representing the Language code in the format xx_yyy (eg. en_US)
	 * 	Name			- the name corresponding to the Language code
	 * 	DComment		- the description corresponding to the Language code
	 *
	 * @param {Object} dapiCtx 
	 * @param {DAPINODE} node 
	 * @param {Assoc} createInfo 
	 * @param {Dynamic} context 
	 *
	 * @return {Assoc} 
	 * @returnFeature {Boolean} ok 
	 * @returnFeature {String} errMsg 
	 * @returnFeature {Dynamic} apiError 
	 */
	override function Assoc CBCreatePre(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			createInfo,\
		Dynamic			context )
		
		Assoc	rtnVal
		String	errMsg
		Dynamic	apiError
		
		Boolean ok = TRUE
		
		if IsDefined(createInfo.parent)
			
			Object prgCtx = dapiCtx.fPrgCtx
			Assoc nodeClassification = $WFINITIATEFROMITEM.Utils.GetClassifications( prgCtx, createInfo.parent )
			if !IsError(nodeClassification)
				Assoc res = $KPOMARKETING.NodeUtils.HasMarketingClassification(prgCtx, nodeClassification)
				if (res.ok)
					.Execute(createInfo)
				end
			end
			
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		
		return rtnVal
	end
end
