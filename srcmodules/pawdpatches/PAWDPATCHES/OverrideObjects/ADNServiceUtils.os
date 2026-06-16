package PAWDPATCHES::OverrideObjects

public object ADNServiceUtils inherits PAWDPATCHES::OverrideObjects::Patch
	private object ADNServiceUtils = ADNSERVICE::Utils
	
	function Assoc UpdateCategoryByID(
		Object			prgCtx,
		Integer			NodeId,
		Integer			VersionNum,
		Integer			catNodeID,
		Integer			AttrID,
		Dynamic			AttrValue,
		String			catName		= undefined,
		DAPINode		node		= undefined )
		
		Assoc		result, retVal, catData, catDef, cats
		Frame		attrData
		
		DAPINODE	docNode
		Dynamic		child, child1, Dat
		List		attrGroups, itemList, attrGroup	= { catNodeID, 1 }
		Object		llNode
		Integer		i = 1
		retVal.OK = false
		
		if ( IsUnDefined( node ) )
			
			docNode = DAPI.GetNodeById( prgCtx.dSession().fSession, DAPI.BY_DATAID, NodeId )
		else
			
			docNode = node
		end
		
		NodeId = docNode.pID
		VersionNum = docNode.pVersionNum
		
		llNode = $LLIAPI.LLNodeSubsystem.GetItem( docNode.pSubtype )
		
		result = llnode.NodeCategoriesGet( docNode )
		Dat = result.AttrData.fDefinitions
		
		Dat = Assoc.Keys( Dat )
		
		if ( IsDefined( catName ) )
			
			for cats in result.AttrData.fDefinitions
				
				if ( catName == cats.DisplayName )
					
					attrGroup = Dat[ i ]
					catNodeID = attrGroup[ 1 ]
					break
				end
				
				i = i + 1
			end
		end
		
		attrData = $LLIAPI.AttrData.New( prgCtx, NodeId, VersionNum, catNodeID )
		retVal = attrData.DBGet()
		
		if ( retVal.OK )
			
			if ( IsUndefined( catName ) )
				
				attrGroups = attrData.AttrGroupList()
				
				for itemList in attrGroups
					
					if ( attrGroup[ 1 ] == catNodeID )
						
						attrGroup = itemList
						break
					end
				end
			end
			
			if ( isdefined( attrData.fdefinitions.( attrGroup ) ) )
				
				catDef = attrData.fdefinitions.( attrGroup )
				catData = attrData.fData.( attrGroup )
				
				for child in catDef.children
					
					if ( child.ID == AttrID )
						
						retVal.ID = child.ID
						retval.OK = true
					
					elseif ( child.Type == -18 )
						
						retVal.setID = child.ID
						for child1 in child.Children
							
							if ( child1.ID == AttrID )
								
								retVal.isSet = true
								retVal.ID = child1.ID
								retVal.OK = true
							end
						end
					end
				end
				
				if ( retval.OK )
					// Override start
					if( isFeature( retVal, "ID") && isDefined( retVal.ID ) )
					// Override end
						if ( retVal.isSet == true )
							
							catData.Values[ 1 ].( retVal.setID ).Values[ 1 ].( retVal.ID ).Values = { AttrValue }
							retVal = attrData.DBPut()
						else
							
							catData.Values[ 1 ].( retVal.ID ).Values = { AttrValue }
							retVal = attrData.DBPut()
						end
					// Override start
					else
						 retval.OK = false
						retVal.ErrMsg = "ADN Category upgrade error. Incorrect category data. Can't find defined attribute."
					end
					// Override end
				end
			end
		else
			
			retVal.ErrMsg = [ADN_ERRMSG.ErrorRetrievingNode]
		end
		
		retVal.node = docNode
		return retVal
	end
	
	public function New()
		
		Dynamic _new = OS.NewTemp( this )
		.WrapScript( .ADNServiceUtils, 'UpdateCategoryByID', .UpdateCategoryByID )
		
		return _new
	end
end