package PAWDATTRIBUTES::LLRequestHandlers

public object doCopyBWStructure inherits PAWDATTRIBUTES::LLRequestHandlers::PAWDAttributesLLRequestHandler
	
	override	List	fPrototype = { 
		{ 'objID', IntegerType, 'objID', FALSE }
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = Assoc{"ok":true, "errMsg":""}
		
		Dynamic		webnode, llNode, settings, newNode, nodeData
		List		requsitionPBDPAttributeValues
		DAPINODE 	node, parentNode, copiedNode
		
		Dynamic		adminPrgCtx = $sscommon.Utils.GetAdminPrgCtx()
		settings =	CAPI.IniGet( adminPrgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'AksPrcCopyBWPRSettings' )
		List		dstChildren
		
		if(	settings &&
			isFeature( settings, 'prAssBuyerCNPAttributeId' ) &&
			isFeature( settings, 'prAssBuyerCNPCategoryId' ) &&
			isFeature( settings, 'requsitionPBDPCategoryId' ) &&
			isFeature( settings, 'requsitionPBDPAttributeId' ) &&
			isFeature( settings, 'prNameCNPAttributeId' ) &&
			isFeature( settings, 'prNameCNPCategoryId' ) &&
			isFeature( settings, 'requsitionCNPAttributeId' ) &&
			isFeature( settings, 'requsitionCNPCategoryId' ) &&
			isFeature( settings, 'templateID' )
		)
			node = DAPI.GetNodeByID( adminPrgCtx.DSession().fSession, r.objID )
			if ( IsNotError( node ) && IsDefined( node ) )
				Integer copiedNodeID = ( Type(settings.templateID) == StringType ) ? Str.StringToValue( settings.templateID ) : settings.templateID
				copiedNode = DAPI.GetNodeByID( adminPrgCtx.DSession().fSession, copiedNodeID )
				if ( IsNotError( copiedNode ) && IsDefined( copiedNode ) )
					parentNode = DAPI.GetNodeByID( adminPrgCtx.DSession().fSession, node.pParentId )
					if ( IsNotError( parentNode ) && IsDefined( parentNode ) )
						llNode = $LLIAPI.LLNodeSubSystem.getItem( 0 ) // for folder
						if( IsError( llnode ) )
							ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( copiedNode.pID ) };
						end
					else
						ret = Assoc{"ok":false, "errMsg": "Can not get node by objID = " + Str.String( node.pID ) }
					end
				else
					ret = Assoc{"ok":false, "errMsg": "Can not get node by objID = " + Str.String( copiedNodeID ) }
				end
			else
				ret = Assoc{"ok":false, "errMsg": "Can not get node by objID = " + Str.String( r.objID ) }
			end
		else
			ret = Assoc{"ok":false, "errMsg": "Incorrect settings." }
		end
		
		if( ret.ok )
			String tmpname = "tmp_" + Str.String( Date.DateInteger( Date.Now() ) ) + "_" + Str.String( Math.Random( 1000000 ) )
			Assoc	options = Assoc{ 	"InheritNode" : parentNode,
										"ObjSubType":0,
										"Name":tmpname	}
			Dynamic	result = llnode.NodeAlloc( parentNode, tmpname );
			Dynamic llNewNode, webNewNode
			
			if ( result.ok == true )
				newNode = result.Node
				newNode.pSubType = 0
				newNode.pVolumeID = parentNode.pVolumeID
				newNode.pOriginalVolID = parentNode.pVolumeID
				
				parentNode.pOriginalVolID = parentNode.pVolumeID
				
				result = llnode.NodeCreate( newNode, parentNode, options )
				nodeData = llnode.NodeCategoriesGet( copiedNode )
				webNewNode = $WebNode.WebNodes.GetItem( result.node.pSubType )
				
				if( IsNotError( webNewNode ) )
					llNewNode = webNewNode.LLNode()
					if( IsError( llNewNode ) )
						ret = Assoc{"ok":false, "errMsg": "(NewNode) Can not get llnode by objID = " + Str.String( newNode.pID ) };
					end
				else
					ret = Assoc{"ok":false, "errMsg": "(NewNode)  not get webnode by objID = " + Str.String( newNode.pID ) }
				end
				
				Dynamic newNodeData = llNewNode.NodeCategoriesGet( newNode )
				if( newNodeData.ok )
					
					newNodeData.attrData.fData = nodeData.attrData.fData
					newNodeData.attrData.fDefinitions = nodeData.attrData.fDefinitions
					llNewNode.NodeCategoriesUpdate ( newNode, newNodeData.attrData )
				else
					ret = Assoc{"ok":false, "errMsg": "(NewNode) Can not get categoris for node by objID = " + Str.String( result.node.pID ) }
				end
			else
				ret = result
			end
			
			newNode.pUserID = prgCtx.fUSession.fUserId
			copiedNode.pUserID = prgCtx.fUSession.fUserId
			if ( result.ok == true )
				
				Record parRec = RecArray.CreateRecord( {'DataID', 'SubType'}, { copiedNode.pParentID, copiedNode.pSubType } )
				Record newNodeRec = RecArray.CreateRecord( {'DataID', 'SubType'}, { newNode.pID, newNode.pSubType } )
				
				$Classification.ClassificationUtils.CopyItemClassifications( adminPrgCtx, copiedNode.pID, newNodeRec, parRec )
				$PMEDOCATTACHMENTS.Utils.CopyPermissions( adminPrgCtx, newNode.pID, copiedNode.pID )
				$Doctemplates.CopyUtil.CopyOwnerAccess( prgCtx, copiedNode, newNode )
			end
				
			if ( result.ok == true )
				Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
				Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
				
				if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 1 )
					Assoc newNames
					Dynamic l
					for l in Assoc.Keys( multilingualName.names )
						String n = multilingualName.names.( l )
						newNames.( l ) = .prepareNodeName( n, newNode.pID, node.pSUBTYPE )
					end
					llnode.NodeRename( newNode, newNames )
				else
					String newName = .prepareNodeName( node.pName, newNode.pID, node.pSUBTYPE )
					llnode.NodeRename( newNode, newName )
				end
				
				Dynamic	n
				List children = $SSCOMMON.Utils.GetListSubNodes( adminPrgCtx, -copiedNode.pID)
				Integer	copyFlags = DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV | DAPI.COPY_SRC_PERMS
				for n in children
					webNewNode = $WebNode.WebNodes.GetItem( n.pSubType )
					if( IsNotError( webNewNode ) )
						llNewNode = webNewNode.LLNode()
						if( IsNotError( llNewNode ) )
						
							llNewNode.NodeCopy(n, newNode, copyFlags, n.pName )
						end
					end
				end
				
				dstChildren = $SSCOMMON.Utils.GetListAllSubNodes( adminPrgCtx, newNode.pID )
				for n in dstChildren
					n.pUserID = prgCtx.fUSession.fUserId
					webNewNode = $WebNode.WebNodes.GetItem( n.pSubType )
					if( IsNotError( webNewNode ) )
						llNewNode = webNewNode.LLNode()
						if( IsNotError( llNewNode ) )
							$Doctemplates.CopyUtil.CopyOwnerAccess( prgCtx, copiedNode, n )
						end
					end
				end
			else
				ret = result
			end
			
			if ( result.ok == true )
				webNode = $WebNode.WebNodes.GetItem( newNode.pSubType )
				if( IsNotError( webNode ) )
					llNode = WebNode.LLNode()
					if( IsError( llnode ) )
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( newNode.pID ) }
					end
				else
					ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String( newNode.pID ) }
				end
			else
				ret = Assoc{"ok":false, "errMsg": result.errMsg }
			end
		end	
		
		if( ret.ok )
			
			Dynamic	newNodeData = $DOCTEMPLATES.Util.GetCategoriesForNode(prgCtx, newNode, true)
			nodeData = $DOCTEMPLATES.Util.GetCategoriesForNode(prgCtx, node, true)
			
			Dynamic	c, attrData, newAttrData, attr, updateNode
			List	catList, defineDocCategories, newCatList, newDefineDocCategories
			
			if( nodeData.OK && newNodeData.OK )
				attrData = nodeData.AttrData
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
				
				for c in defineDocCategories
					catList = List.SetAdd( catList, c[1] );
				end
				
				newAttrData = newNodeData.AttrData;
				newDefineDocCategories  = newNodeData.AttrData.AttrGroupList();
				
				for c in newDefineDocCategories
					newCatList = List.SetAdd( newCatList, c[1] );
				end
			else
				ret = Assoc{"ok":false, "errMsg": "Can't get data for attributes update." }
			end
			
			if( ret.ok )
				settings.prNameCNPCategoryId = ( Type( settings.prNameCNPCategoryId ) == StringType )?Str.StringToValue( settings.prNameCNPCategoryId ): settings.prNameCNPCategoryId
				settings.requsitionCNPCategoryId = ( Type( settings.requsitionCNPCategoryId ) == StringType )?Str.StringToValue( settings.requsitionCNPCategoryId ): settings.requsitionCNPCategoryId
				
				Boolean find1 = false, find2 = false, find3 = false
				
				if( settings.prNameCNPCategoryId in newCatList &&
					settings.requsitionCNPCategoryId in newCatList )
					for c in defineDocCategories
						if( IsFeature( attrData.fData, c ) )
							for attr in Assoc.Keys( attrData.fData.( c ).Values[1] )
								
								if ( settings.prNameCNPCategoryId == c[1] && settings.prNameCNPAttributeId == attr ) 
									if( IsFeature( newAttrData.fData, c ) && IsFeature( newAttrData.fData.( c ).Values[1], attr ) )
										newNodeData.AttrData.fData.( c ).Values[1].( attr ) = attrData.fData.( c ).Values[1].( attr )
										find1 = true
									end
								end
								
								if ( settings.requsitionCNPCategoryId == c[1] && settings.requsitionCNPAttributeId == attr )
								
									requsitionPBDPAttributeValues = attrData.fData.( c ).Values[1].( attr ).Values
									
									if( IsFeature( newAttrData.fData, c ) && IsFeature( newAttrData.fData.( c ).Values[1], attr ) )
										newNodeData.AttrData.fData.( c ).Values[1].( attr ) = attrData.fData.( c ).Values[1].( attr )
										find2 = true
									end
								end
								
								if ( settings.prAssBuyerCNPCategoryId == c[1] && settings.prAssBuyerCNPAttributeId == attr ) 
									if( IsFeature( newAttrData.fData, c ) && IsFeature( newAttrData.fData.( c ).Values[1], attr ) )
										newNodeData.AttrData.fData.( c ).Values[1].( attr ) = attrData.fData.( c ).Values[1].( attr )
										find3 = true
									end
								end
								
							end
						end
					end
					
					if( find1 || find2 || find3)
						updateNode = llnode.NodeCategoriesUpdate ( newNode, newNodeData.AttrData )
						if ( !updateNode.OK )
							ret = Assoc{"ok":false, "errMsg": updateNode.errMsg }
						end
					else
						ret = Assoc{"ok":false, "errMsg": "Node was created but not finding same attributes for copy." }
					end
				else
					ret = Assoc{"ok":false, "errMsg": "Node was created but not finding categories for copy." }
				end
			end
		end
		
		if( ret.ok && Length(dstChildren) > 0)
			
			Dynamic	item, iNodeData, defineIDocCategories, iattrData, i, iattr
			Boolean isFind = false
			
			for item in dstChildren
				
				webNode = $WebNode.WebNodes.GetItem( item.pSubType )
				if( IsNotError( webNode ) )
					llNode = WebNode.LLNode()
					if( IsError( llnode ) )
						ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String( newNode.pID ) }
					end
				else
					ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String( newNode.pID ) }
				end
				
				if( ret.ok )
					isFind = false
					iNodeData = $DOCTEMPLATES.Util.GetCategoriesForNode(prgCtx, item, true)
					if( iNodeData.ok )
						iattrData = iNodeData.AttrData
						defineIDocCategories  = iNodeData.AttrData.AttrGroupList()
						
						for i in defineIDocCategories
							if( IsFeature( iattrData.fData, i ) ) 
								for iattr in Assoc.Keys( iattrData.fData.( i ).Values[1] )
									if ( settings.requsitionPBDPCategoryId == i[1] && settings.requsitionPBDPAttributeId == iattr )
										iattrData.fData.( i ).Values[1].( iattr ).Values = ( Length(requsitionPBDPAttributeValues ) > 0 ) ? requsitionPBDPAttributeValues: {undefined}
										isFind = true
										break
									end
								end
							end
						end
						
						if( isFind )
							llnode.NodeCategoriesUpdate ( item, iattrData )
						end
					end
				end
			end
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
	
	function string prepareNodeName( String name, Integer postfix, Integer SubType )
		String newName = name, strPostfix = Str.String( postfix )
		integer	i
		List	partData = Str.Elements( newName, "_" )
		if( Length( partData ) > 1 && ( Type( Str.StringToValue( partData[ Length( partData ) ] ) ) == IntegerType ) )
			
			if( SubType != 848 )
				newName = ""
				for( i = 1; i<= Length( partData ) - 1; i+=1 )
					if( i != Length( partData ) - 1 )
						newName += partData[ i ] + "_"
					else
						newName += partData[ i ]
					end
				end
			end
		end
		
		if( Length( newName + strPostfix ) > 248 )
			
			Integer	sub = Length( newName + strPostfix ) - 247
			newName = newName[ 1:-( sub + 1 ) ]
			newName = newName + "_" + strPostfix
		else
			newName = newName + "_" + strPostfix
		end
		return newName
	end
end