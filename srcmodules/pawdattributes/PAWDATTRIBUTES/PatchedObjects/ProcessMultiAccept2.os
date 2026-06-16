package PAWDATTRIBUTES::PatchedObjects

public object ProcessMultiAccept2 inherits PSTAGE::ProcessMulti2::ProcessMultiAccept2

	override Script NodeProcess


		function Assoc NodeProcess(
					DAPINODE	node,
					Object		llNode,
					Record		nodeRec = UNDEFINED,
					Record		r = UNDEFINED,
					DAPINODE	destParent = UNDEFINED,
					Assoc		processInfo = UNDEFINED )

			Assoc		moveInfo
			Assoc		result
			List		subNodes
			DAPINODE	subNodesValue
			DAPINODE	destNode
			DAPINODE	srcParentNode

			Boolean		ok = TRUE
			Object		prgCtx = .PrgSession()
			DAPISESSION	dSession = prgCtx.DapiSess()
			Assoc		status


			if ( node.pSubType == 398 ) // $TypePersonalStagingFolder

				subNodes = DAPI.ListSubNodes( node )
				srcParentNode = DAPI.GetNodeById( dSession, DAPI.BY_DATAID, $pstage.utils.GetRefSourcenodeID( node.pName ) )

			else

				subNodes = { node }
				srcParentNode = DAPI.GetNodeById( dSession, DAPI.BY_DATAID, node.pParentID )

			end

			destNode = srcParentNode

			if ( IsDefined( destNode.pExatt1 ) )

				destNode = DAPI.GetNodeById( dSession, DAPI.BY_DATAID, Str.StringToValue( destNode.pExatt1 ) )

			else

				// Isn't this an error situation?

			end

			// If the destNode has an associated volume, make it the new destNode.

			llNode = $LLIApi.LLNodeSubsystem.GetItem( destNode.pSubType )

			if ( llNode.fAssociatedVolume != 0 )

				result = llNode.NodeAssociatedVolumeGet( destNode )

				if ( result.OK )

					//pstage should not add item to "Release Volume" (subtype 137)

					if ( result.Volume.pSubType != $TypeVolRelease )

						destNode = result.Volume

					end

				elseif ( llNode.fAssociatedVolumeOptional == FALSE )

					ok = FALSE

				end

			end

			if ( ok && IsFeature( .fCacheData, 'sysatts' ) && IsDefined( .fCacheData.sysatts ) )

				status = $WebDoc.WebDocUtils.UpdateAttr( prgCtx.DSession(), node, .fCacheData.sysatts, UNDEFINED, FALSE )

				ok = status.ok

			end

			if ( ok )

				for subNodesValue in subNodes

					if IsNotError( subNodesValue )

						moveInfo.AttrCacheID = r.PROCESS_CacheID
						moveInfo.AttrSourceType =  $lliApi.AttrSourceDestination
						// Force Livelink to inherit permissions
						moveInfo.ForcePermInherit = TRUE

						status = $PSTAGE.utils.MoveNodeToRealLocation( prgCtx, subNodesValue, destNode, nodeRec.Name, moveInfo )

						if ( status.ok )

							.fRealDestination = destNode.pName
							subNodes = List.SetRemove( subNodes, subNodesValue )

						else

							ok = FALSE

						end

					end

				end

				DeleteTempNode( srcParentNode )

			end

			status.ok = ok
			
			llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			if( IsError( llnode ) )
				return status
			end
			assoc nodeData = llnode.NodeCategoriesGet( node )
			if( !nodeData.OK )
				return status
			end
			dynamic		attrDefData, cat, attrDef, v
			list		defineDocCategories
			attrDefData = nodeData.AttrData.fDefinitions
			defineDocCategories  = nodeData.AttrData.AttrGroupList()
			Integer	MAttrType = $PME_DocsDictionaryMAttr
			list oldVals
			for cat in defineDocCategories
				Dynamic	_children = attrDefData.( cat ).Children
				for attrDef in  _children
					v = nodeData.AttrData.fData.( cat ).Values[1].( attrDef.ID ).Values[1]
					if( attrDef.Type == MAttrType )
						list old_v = {v}
						list new_v = { $KPODICTIONARIES.Utils.generateUniqueMValue( .fPrgCtx, false ) }
						$KPODictionaries.MultyUtils.setValueByValue( .fPrgCtx, new_v[1], old_v[1] )
						//$KPODictionaries.MultyUtils.deleteMValues( prgCtx, old_v[1] )
						oldVals = list.setAdd(oldVals, old_v[1])
						nodeData.AttrData.fData.( cat ).Values[1].( attrDef.ID ).Values[1] = new_v[1]
						
					end
					if( attrDef.Type == 610 )
						
						string nn = str.format( "N%1", $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber( .fPrgCtx ) )
						nodeData.AttrData.fData.( cat ).Values[1].( attrDef.ID ).Values[1] = nn
						$Nickname.NicknameUtils.UpdateNickname( .fPrgCtx, nodeRec.nodeID, nn )
					end
				end
			end
			
			dynamic _res = llnode.NodeCategoriesUpdate ( node, nodeData.AttrData )
			if (!_res.ok)
				
				$PAWDAttributes.Logger.logError(_res.errMsg);
			end
			return status

		end


		function Void DeleteTempNode( DAPINODE tempNode )

			Object		llNode
			Assoc		checkVal

			List		listChildrens = DAPI.ListSubNodes( tempNode )


			if ( Length( listChildrens ) < 1 )

				llNode = $LLIApi.LLNodeSubsystem.GetItem( tempNode.pSubtype )

				checkVal = llNode.NodeDelete( tempNode )

				if ( !checkVal.ok )

					echo( checkVal.errMsg )

				end

			end

		end



	endscript

end
