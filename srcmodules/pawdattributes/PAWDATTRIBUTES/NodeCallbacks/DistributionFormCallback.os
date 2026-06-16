package PAWDATTRIBUTES::NodeCallbacks

public object DistributionFormCallback inherits PAWDATTRIBUTES::NodeCallbacks::NodeCallbacks 

	override Boolean fEnabled = true;
	override List fSubTypes = {144};

	override function Assoc CBCreatePre(Object dapiCtx, DAPINODE node, Assoc createInfo, Dynamic context )
		
		Assoc rtnVal = Assoc{'ok': true, 'errMsg': ''}
		Assoc isDF = .IsDF( dapiCtx.fprgCtx, createInfo.parent)
		
		if ( isDF.ok )
			rtnVal = .IsDocumentCanAdded(dapiCtx.fprgCtx, node, createInfo.parent)
		end
		
		return rtnVal
	end
	
	override function Assoc CBCopyPre( DAPINODE node, Dynamic copyInfo = UNDEFINED, Dynamic context = UNDEFINED )
		
		Assoc rtnVal = Assoc{'ok': true, 'errMsg': ''}
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc isDF = .IsDF( prgCtx, copyInfo.ParentNode )
		
		if ( isDF.ok )
			rtnVal = .IsDocumentCanAdded(prgCtx, node, copyInfo.ParentNode)
		end
		
		return rtnVal
	end
	
	override function Assoc CBMovePre( DAPINODE node, Dynamic moveInfo = UNDEFINED, Dynamic context = UNDEFINED )
		
		Assoc rtnVal = Assoc{'ok': true, 'errMsg': ''}
		
		if!( IsFeature( moveInfo, 'isDelete' ) && moveInfo.isDelete )
			
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			
			Assoc isDF = .IsDF( prgCtx, moveInfo.ParentNode )
			
			if ( isDF.ok )
				rtnVal = .IsDocumentCanAdded(prgCtx, node, moveInfo.parentNode)
			end
		end
		
		return rtnVal
	end
	
	override function Assoc CBCreate( Object dapiCtx, DAPINODE node, Assoc createInfo, Dynamic context )
		
		Assoc rtnVal = Assoc{'ok': true, 'errMsg': ''}
		Assoc isDF = .IsDF( dapiCtx.fprgCtx, node)
		
		if ( isDF.ok )
			.ReindexRelatedDocuments(dapiCtx, node)
			rtnVal = .CopyContractNumber(dapiCtx, node)
		end
		
		return rtnVal
	end
	
	override function Assoc CBCategoriesUpdatePost( Object dapiCtx, DAPINODE node, Assoc updateInfo, Dynamic context )
		
		Assoc rtnVal = Assoc{'ok': true, 'errMsg': ''}
		Assoc isDF = .IsDF( dapiCtx.fprgCtx, node)
		
		if ( isDF.ok )
			.ReindexRelatedDocuments(dapiCtx, node, updateInfo)
			rtnVal = .CopyContractNumber(dapiCtx, node, updateInfo)
		end
		
		return rtnVal
	end
	
	function Assoc CopyContractNumber(Object dapiCtx, DAPINODE node, Assoc updateInfo = undefined)
		
		Assoc		res, rtnVal
		Dynamic		apiError, attr, attrData, attrDef, attrDefData,
					cat, defineDocCategories, llnode, requiredName,
					requiredValues, webnode, item,
					settings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( dapiCtx.fprgCtx ),
					copysettings = $PAWDATTRIBUTES.Utils.getAksPrcCopyBWPRSettings( dapiCtx.fprgCtx )
		String		errMsg, sqlSTr
		Integer		ownerId
		Boolean		ok = true, go = false
		
		webnode = $WebNode.WebNodes.GetItem( node.pSubType )
		if ( IsNotError( webnode ) )
			llnode = WebNode.LLNode()
			if ( IsNotError( llnode ) )
				go = true
			else
				errMsg = "Can not get llnode by objID = " + Str.String( node.pID )
			end
		else
			errMsg = "Can not get webnode by objID = " + Str.String( node.pID )
		end
		
		if (go && isFeature( copysettings, 'permitedCategory' ) )
			
			go = false
			
			sqlStr = 	"select distinct t.DataID from DTreeAncestors a" +
					" left join DTree t" +
					" on a.AncestorID = t.DataID" +
					" left join LLAttrData ll" +
					" on t.DataID = ll.ID" +
					" where a.DataID = :A1" +
					" and t.SubType in (0, 848)" +
					" and ll.DefID = :A2"
			
			res = $SSCOMMON.Utils.execSQL( dapiCtx.fprgCtx, this, sqlStr, true, {node.pID, copysettings.permitedCategory} )
			
			if ( !res.ok || Length( res.data ) == 0 )
				errMsg	= 'Not find WS or [copy WS folder]'
			else
				ownerId = res.data[ 1 ].DataID
				go = true
			end
		end
		
		if ( go )
			if (IsDefined(updateInfo))
				attrData = updateInfo.AttrData
				attrDefData = updateInfo.AttrData.fDefinitions
				defineDocCategories = updateInfo.AttrData.AttrGroupList()
			else
				Dynamic nodeData = llnode.NodeCategoriesGet( node )
				if ( nodeData.OK )
					attrData = nodeData.AttrData
					attrDefData = nodeData.AttrData.fDefinitions
					defineDocCategories = nodeData.AttrData.AttrGroupList()
				else
					go = false
					errMsg = "Can not get attrs data for object objID = " + Str.String( node.pID )
				end
			end
		end
		
		Integer numberAttrId = ( Type( settings.AttributeProcurementContractsProfile ) == IntegerType )?
			 settings.AttributeProcurementContractsProfile : Str.StringToValue( settings.AttributeProcurementContractsProfile )
			
		Integer numberCatId = ( Type( settings.CategoryProcurementContractsProfile ) == IntegerType ) ?
			settings.CategoryProcurementContractsProfile : Str.StringToValue( settings.CategoryProcurementContractsProfile )
		
		if ( go )
			go = false
			for cat in defineDocCategories
				for attr in attrData.fData.( cat ).values[ 1 ]
					for attrDef in attrDefData.( cat ).Children
						
						if ( attrDef.ID == attr.ID )
							if ( cat[ 1 ] == numberCatId && attr.ID == numberAttrId )
								requiredValues = attr.Values[ 1 ]
								requiredName = attrDef.DisplayName
								go = true
								break
							end
						end
						
					end
					
					if(go)
						break
					end
				end
				
				if(go)
					break
				end
			end
		end
		
		if (go && IsDefined(updateInfo))
			go = false
			for item in updateInfo.valueChanges
				if( item.CatID == numberCatId && item.AttrID == numberAttrId && item.Old != item.New )
					go = true
					break
				end
			end
		end
		
		if ( go )
			
			sqlStr = 	"select t.DataID from DTreeAncestors a " +
					"inner join DTree t " +
					"on a.DataID = t.DataID " +
					"where a.AncestorID = " + Str.String( ownerId ) + " " +
					"and t.DataID <> " + Str.String( node.pID) + " " +
					"and t.SubType in (848, 0, 144)"
			
			res = $SSCOMMON.Utils.execSQL( dapiCtx.fprgCtx, this, sqlStr);
			
			if ( res.ok && Length( res.data ) > 0 )
				$PAWDATTRIBUTES.Utils.startFillProcurmentContractsProfile(
						 dapiCtx.fprgCtx,
						 res.data,
						 requiredValues,
						 requiredName )
			end
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError

		return rtnVal
	end
	
	function void ReindexRelatedDocuments(Object dapiCtx, DAPINODE node, Assoc updateInfo = undefined)
		
		Dynamic item, settings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( dapiCtx.fprgCtx ),
				webnode = $WebNode.WebNodes.GetItem( node.pSubType )
		
		Integer docAttrId = ( Type( settings.AttributeDocuments ) == IntegerType )?
								settings.AttributeDocuments : Str.StringToValue( settings.AttributeDocuments ),
				docCatId = ( Type( settings.CategoryProcurementContractsProfile ) == IntegerType ) ?
								settings.CategoryProcurementContractsProfile : Str.StringToValue( settings.CategoryProcurementContractsProfile )
		
		if ( IsNotError( webnode ) )
			Dynamic llnode = WebNode.LLNode()
			if ( IsNotError( llnode ) )
			
				List docIds = {}
				if( IsDefined(updateInfo))
					
					for item in updateInfo.valueChanges
						if( item.CatID == docCatId && item.AttrID == docAttrId )
							docIds = List.setAdd( docIds, item.Old )
							docIds = List.setAdd( docIds, item.New )
						end
					end
					
				else
					
					Dynamic nodeData = llnode.NodeCategoriesGet( node )
					if ( nodeData.OK )
						docIds =  $SSCOMMON.Utils.GetAttributeValueFromCategory(nodeData.AttrData, docCatId, docAttrId)
					end
				end
				
				Dynamic docId
				List notNullDocIds = {}
				for docId in docIds
					if (IsDefined(docId))
						notNullDocIds = List.setAdd( notNullDocIds, docId )
					end
				end
				
				if( Length(notNullDocIds) > 0)
					String sqlStr = 'select DataID, VersionNum, OwnerID, SubType from DTree where DataID in (' + Str.Join(notNullDocIds, ',') + ')'
					Assoc res = $SSCOMMON.Utils.execSQL( dapiCtx.fprgCtx, this, sqlStr )
					
					if ( res.ok )
						for item in res.data
							$IndexObject.UpdateUtils.AddEvent( dapiCtx.fprgCtx, DAPI.NOTIFY_UPDATE, item.DataID, item.VersionNum, item.OwnerID, item.SubType )
						end
					end
				end
			end
		end
	end
	
	function Assoc IsDF(Object prgCtx, DAPINODE node)
		
		Assoc	rtnVal = Assoc{'ok': false, 'errMsg': ''}
		Dynamic settings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( prgCtx )
		
		if ( IsUndefined( node ) || IsError( node ) )
			rtnVal.errMsg = 'Paremeter [node] is undefined'
			return rtnVal
		end
		
		if ( IsUndefined( settings ) || IsError( settings ) )
			rtnVal.errMsg = 'Paremeter [settings] is undefined'
			return rtnVal
		end
		
		Dynamic nodeClass = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		
		if ( !nodeClass.ok || Length( nodeClass.data ) == 0 )
			rtnVal.errMsg = 'Can not classifications for [node]'
			return rtnVal
		end
		
		Dynamic	cl
		for cl in nodeClass.data
			if ( cl.pID == settings.ContractDistributionAdministrationICPClass )
				rtnVal.ok = true
				break
			end
		end
		
		return rtnVal
	end
	
	function Assoc IsDocumentCanAdded(Object prgCtx, DAPINODE node, DAPINODE folderNode)
		
		Assoc	rtnVal = Assoc{'ok': true, 'errMsg': ''}
		Dynamic res = $SSCOMMON.Utils.execSQL( prgCtx, \
						this, \
						"select count(1) from DTree where ParentID = :A1 and DataID != :A2", \
						true, \
						{folderNode.pID, node.pID} )
		
		if( res.ok )
			Integer childrenCount = res.data[ 1 ][ 1 ]
			if ( childrenCount > 0 )
				rtnVal.ok = false
				rtnVal.errMsg = [PAWDATTRIBUTES_HTML_LABEL.NotCreateMoreOneDocumentsXLATEMsg]
			end
		end
		
		return rtnVal
	end
end