package KPOMARKETING::Functions

public Object NodeAttrUtils inherits KPOMARKETING::KPOMarketingRoot
	
	function Assoc GetCategoryFrameForWorkSpace(Object prgCtx, DAPINODE bwTemplate)
		
		Assoc templateAttrData
		Frame attrData
		Object LLNode = $LLIAPI.LLNodeSubsystem.GetItem( 848 )
		// Generate workspace create info
		templateAttrData = LLNode.NodeCategoriesGet(bwTemplate)
		if !templateAttrData.ok
			return templateAttrData
		end
		
		attrData = templateAttrData.attrData
		return .OK(attrData)
	end
	
	function Assoc SetAttributes(Object prgCtx, Frame attrData, Assoc attrValues)
		
		Dynamic keyV, keyC, attr, subattr, setValue 
		List setValues
		Integer i
		Assoc res
		Assoc rtnVal
		rtnVal.NotSetAttrValues = {}
		
		for keyV in Assoc.Keys(attrValues)
			for keyC in Assoc.Keys(attrData.fDefinitions)
				for attr in attrData.fDefinitions.(keyC).Children
					if attr.DisplayName == keyV
						if Type(attrValues.(keyV)) == ListType
							if IsDefined(attrValues.(keyV)[1]) && Type(attrValues.(keyV)[1]) == Assoc.AssocType 
								setValues = {}
								for i = 1 to Length(attrValues.(keyV) )
									setValue = $Kernel.DataTools.DeepCopy(attrData.fData.(keyC).Values[1].(attr.ID).Values[1])
									for subattr in attr.Children
										if IsFeature(attrValues.(keyV)[i], subattr.DisplayName)
											
											res = ._GetValidValue(prgCtx, subattr, attrValues.(keyV)[i], attr.DisplayName)
											
											if(!res.ok)
												return res
											end
											
											setValue.(subattr.ID).Values[1] = res.value.ValidValue
											
											if(!res.Value.Valid)
												
												rtnVal.NotSetAttrValues = { @rtnVal.NotSetAttrValues, res.value }
											end
										end
									end
									setValues = {@setValues, setValue}
								end
								
								attrData.fData.(keyC).Values[1].(attr.ID).Values = setValues
							else
								attrData.fData.(keyC).Values[1].(attr.ID).Values = attrValues.(keyV)
								/*res = .GetValidValue(prgCtx, attr, attrValues)
								
								if(!res.ok)
									return res	
								end
								
								attrData.fData.(keyC).Values[1].(attr.ID).Values[1] = res.ValidValue
								
								if(!res.Value.Valid)
									
									rtnVal.NotSetAttrValues = {@rtnVal.NotSetAttrValues, res.Value}
								end*/
							end
						else
							
							res = ._GetValidValue(prgCtx, attr, attrValues)
							
							if(!res.ok)
								return res	
							end
							
							attrData.fData.(keyC).Values[1].(attr.ID).Values[1] = res.value.ValidValue
							
							if(!res.Value.Valid)
								
								rtnVal.NotSetAttrValues = {@rtnVal.NotSetAttrValues, res.Value}
							end
							
						end
					end
				end
			end
		end
		
		return .OK(rtnVal)
	end
	
	function Assoc _GetValidValue(Object prgCtx, Dynamic attrDef, Assoc attrValues, String setName = undefined)
		
		Assoc res = ._ValidateValue(prgCtx, attrDef, attrValues, setName)
		Assoc rtnVal
		
		if(!res.ok)
			return res
		end
		
		rtnVal.DisplayName = attrDef.DisplayName
		rtnVal.Value = attrValues.(attrDef.DisplayName)
		rtnVal.Valid = res.value.valid
		
		if(res.value.valid)
			rtnVal.ValidValue = res.value.validValue
		else
			rtnVal.ValidValue = undefined
			rtnVal.PossibleValues = res.value.possibleValues
		end
		
		return .OK(rtnVal)
	end
	
	function Assoc GenerateReference(Object prgCtx, Frame attrData, integer parentID, integer catID)
		
		Assoc		additionalInfo, checkVal
		List		selectedGroup	= Undefined
		
		selectedGroup = ._GetSelectedGroup( catId, attrData.fDefinitions )
		
		additionalInfo.categoryFrame = attrData
		
		checkval = $Otsapwksp.ReferenceAttributeUtils.GenerateTransactionNumber(
							  prgCtx,
							  parentID,
							  Undefined,
							  selectedGroup,
							  Undefined,
							  Undefined,
							  additionalInfo )
		
		if ( checkVal.ok == TRUE )
			
			return .OK(checkVal.newTransactionNumber)
		else
			
			return .ERR(checkVal.errMsg)
		end
	end
	
	function List _GetSelectedGroup( Integer catId, Assoc definitions )
		
		List	key, keys	 = Assoc.Keys( definitions )
		
		for key in keys
			
			if ( key[ 1 ] == catID )
				
				return key
			end
		end
		
		return key
	end
	
	function Assoc _ValidateValue(Object prgCtx, Dynamic attrDef, Assoc attrValues, String setName = undefined)
		
		Dynamic possibleValue
		Assoc rtnVal, res
		rtnVal.valid = true
		rtnVal.validValue = attrValues.(attrDef.DisplayName)
		
		if (attrDef.Type == 10 || attrDef.Type == $AttrTypeLLAttrStringTable)
			
			List possibleValues
			rtnVal.validValue = undefined
			
			res = ._GetPossibleValues(prgCtx, attrDef, attrValues, setName)
			if(!res.ok)
				return res
			end
			
			possibleValues = res.value
			
			if(!IsDefined(possibleValues))
				string errorMessage = Str.Format([KPOMARKETING.CantAttrPossibleValues], attrDef.DisplayName)
				return .ERR(errorMessage) 
			end
			
			Boolean valid = false
			String validatedValue = attrValues.(attrDef.DisplayName)
			for possibleValue in possibleValues 
			
				if( Str.Lower(possibleValue) == Str.Lower(validatedValue))
					valid = true
					rtnVal.validValue = possibleValue
					break
				end
			
			end
			
			rtnVal.possibleValues = possibleValues
			rtnVal.valid = valid
			return .OK(rtnVal)
		end
		
		return .OK(rtnVal)
	end
	
	function Assoc _GetPossibleValues(Object prgCtx, Dynamic attrDef, Assoc attrValues, string setName = undefined)
		
		List possibleValues = {}
		
		if (attrDef.Type == 10)
		
			return .OK(attrDef.ValidValues)
			
		end
		
		if(attrDef.Type == $AttrTypeLLAttrStringTable)
			
			if(Length(attrDef.ValidValues)==0)
				return .OK(possibleValues)
			end
			
			String sqlQuery = attrDef.ValidValues[1]
			Dynamic dependAttrName, attrValue, dependAttrs = .GetDependAttrs(sqlQuery)
			
			if( IsDefined(dependAttrs) && Length(dependAttrs)>0)
			
				for dependAttrName in dependAttrs
					String atrrKey = dependAttrName
					if(IsDefined(setName))
						atrrKey = Str.Replace(dependAttrName, setName + ".", '')
					end
					attrValue = attrValues.(atrrKey)
					sqlQuery = Str.ReplaceAll(sqlQuery, str.Format("<%1>", dependAttrName), Str.Format("N'%1'", attrValue))	
				end
			
			end
			
			Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlQuery, true )
			Dynamic item
			
			if(!res.ok || !IsDefined(res.data))
				string errorMessage = res.ok ? Str.Format([KPOMARKETING.CantAttrPossibleValues], attrDef.DisplayName): res.errMsg
				return .ERR(errorMessage)
			end
			
			for item in res.data
				possibleValues = {@possibleValues, item[1]}
			end
			
		end
		
		return .OK(possibleValues)
	end
	
	function List GetDependAttrs( String query )
		
		PatFind		substitutionPattern		 = pattern.CompileFind( "@<<[!@> @<][!@>@<]*[!@> @<]*>@>" )
		Integer		i						 = 1
		List		nextMatch				 = Pattern.Find( query, substitutionPattern )
		List		dependsOn				 = {}
		
		while ( IsDefined( nextMatch ) )
			
			dependsOn = { @dependsOn, nextMatch[ 4 ] }
			query = Str.Replace( query, nextMatch[ 3 ], Str.Format( ":A%1", i ) )
			nextMatch = Pattern.Find( query, substitutionPattern )
			i = i + 1
		end
		
		return dependsOn
	end
end
