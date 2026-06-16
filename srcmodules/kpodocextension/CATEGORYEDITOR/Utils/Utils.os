package CATEGORYEDITOR::Utils

public Object Utils inherits CATEGORYEDITOR::CATEGORYEDITORRoot
	
	function dynamic getCommonSettings( object prgCtx )
		
		return CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'CATEGORYEDITOR', 'CommonSettings' )
	end
	
	script getCategories
		function assoc getCategories(Object prgCtx, Integer nodeID)
			
			dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, nodeID)
			object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			assoc nodeData = llnode.NodeCategoriesGet( node )
			Dynamic cat, attrData = nodeData.attrData
			List	categories = Assoc.keys( attrData.fDefinitions )
			Integer orderNum = 0
			for cat in categories
				
				attrData.fDefinitions.( cat ).orderNum = orderNum
				prepareAttrData( prgCtx, attrData, cat )
				orderNum += 1
			end
			
			return .ok( assoc{
						"categories" : attrData.fDefinitions,
						"found" : (length(categories)>0)
					} )
		end
		function void prepareAttrData( object prgCtx, dynamic attrData, list cat )
			Dynamic attr_d, attr_v
			for attr_d in attrData.fDefinitions.( cat ).Children
				for attr_v in attrData.fData.( cat ).Values[ 1 ]
					if( attr_v.ID == attr_d.ID )
						attr_d.values = attr_v.values
						attr_d.categoryKey = cat
						attr_d.categoryDisplayName = attrData.fDefinitions.( cat ).DisplayName
						attr_d.displayValue = undefined
						
						// For Dependencies Layer
						attr_d.isDisabled = false
						attr_d.isHidden = false
						
						switch attr_d.type
							case 600, 601, 620, 621
								if( attr_v.Values[ 1 ] )
									assoc dv = $KPODICTIONARIES.Utils.GetAttrDisplayValue(
										prgCtx, attr_d.DictionaryID,
										attr_v.Values[ 1 ], attr_d.dictionaryTableName,
										attr_d.CurrentPrimaryKey, undefined ) 
									if( dv.ok )
										attr_d.displayValue = dv.value
									end
								end
								if( attr_d.type in { 601, 621 } > 0 )
									attr_d.primaryDicts = {}
									assoc primaryDictsData = $KPODICTIONARIES.CascadeUtils.getPrimaryDicts( prgCtx, attr_d.DictionaryID )
									if( primaryDictsData.ok && length( primaryDictsData.data ) >0 )
										attr_d.primaryDicts = primaryDictsData.data
									end
									attr_d.secondaryDicts = {}
									assoc secondaryDictsData = $KPODICTIONARIES.CascadeUtils.getSecondaryDicts( prgCtx, attr_d.DictionaryID )
									if( secondaryDictsData.ok && length( secondaryDictsData.data ) > 0 )
										attr_d.secondaryDicts = secondaryDictsData.data
									end
								end
							end
						end
						break
					end
				end
			end
		end
	endscript
end
