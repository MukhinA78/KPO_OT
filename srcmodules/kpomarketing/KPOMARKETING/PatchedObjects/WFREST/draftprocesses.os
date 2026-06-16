package KPOMARKETING::PatchedObjects::WFREST

public Object draftprocesses inherits WFREST::WFRestImpl::draftprocesses

	/**
	 * Create a draft process (temp map) which can be modified and initiated.
	 */
	function Assoc ActionCreateDraftProcess( Object prgCtx, Assoc envelope )
			
		Assoc		checkVal
		Assoc		retVal	
		Assoc		attachVal				
		DAPINODE	node
		DAPIVERSION	version
		String		errMsg
		Dynamic		errCode				
		Record		mapInfo
		Assoc		tmpData
		Assoc		data
		List		docIds
		List        docIdList
		Object		wfType
		Record		workData
		String		docID
			
		Boolean		ok			= TRUE		
		Integer		workflowID	= 0
			
			
		if ( IsFeature( envelope, "workflow_id" ) && IsDefined( envelope.workflow_id ) )
			if ( Type( envelope.workflow_id ) == StringType )
				workflowID = Str.StringToInteger(envelope.workflow_id)
					
				if ( !IsDefined( workflowID ) )
					workflowID = 0 //fallback to a not existing workflow id
				end
			else
				workflowID = envelope.workflow_id
			end
				
			// load the node
			node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, workflowID, True )
				
			if ( IsNotError( node ) )
				if ( node.pVersionNum > 0 )
					// Get the version of the map to initiate
					// not yet implemented
					//version = DAPI.GetVersion( node, verNum )
						
					if ( IsNotError( version ) )
						mapInfo = $WFMain.WFMapPkg.LoadMap( prgCtx, { node, version } )
	
						if ( IsDefined( mapInfo ) )
	
							if ( IsFeature( envelope, "doc_ids" ) && IsDefined( envelope.doc_ids ) )
	
								if ( Type( envelope.doc_ids ) == (StringType) )
									docIdList = Str.Elements( envelope.doc_ids, ',' )
									for docID in docIdList
										docIds = List.SetAdd( docIds, Str.StringToInteger( docID ) )
									end
								elseif (Type(envelope.doc_ids) == (ListType))
									docIds = envelope.doc_ids
								end
											
								workData = mapInfo.MAPINFO
									
								if ( IsUndefined( envelope.AttachDocuments ) ||
										Str.CmpI( envelope.AttachDocuments, 'TRUE' ) != 0 )
	
									if ( Length( docIds ) == 1 )
	
										workData.CustomData = $WFInitiateFromItem.Utils.AddInfoToWFMap(
																workData.CustomData,
																'DocID',
																docIds[ 1 ] )
	
									elseif ( Length( docIds ) > 1 )
	
										workData.CustomData = 
											$WFInitiateFromItem.Utils.AddInfoToWFMap( workData.CustomData, 'DocIDs', docIds )
	
									end
	
								end
	
								mapInfo.MAPINFO = workData
									
								//Allow the extensions to set any custom data to the workflow before saving
								wfType = $WFMain.WFTypeSubsystem.GetItem( {workData.type, workData.subtype } )
					
								if ( IsDefined( wfType ) )
									checkVal = wfType.SetCustomMapData( prgCtx, mapInfo )
										
									if ( checkVal.ok != TRUE )
											
										EchoError( Str.Format( "Error setting the custom data for the workflow, wfType: %1, wfSubType: %2" , 
											workData.type, workData.subtype ) )
										ok = FALSE
										errMsg = [WebWork_ErrMsg.CouldNotLoadmap]
											
									end
								end
	
							end
							// TL MODIFICATIONS START  
							Dynamic initiationNode = undefined
							Assoc   nodeClassification = undefined
							
							if ( IsDefined(docIds) && Length(docIds) == 1 )
							
								initiationNode = DAPI.GetNodeByID(prgCtx.fDSession.fSession, docIds[1])
								if !IsError( initiationNode )
									
									nodeClassification = $WFINITIATEFROMITEM.Utils.GetClassifications( prgCtx, initiationNode )
									if !IsError(nodeClassification)
										Assoc res = $KPOMARKETING.WorkUtils.UpdateWFDraftForm( mapInfo, initiationNode, nodeClassification )
										if (res.ok)
											mapInfo = IsDefined(res.value) ? res.value : mapInfo
										end
									else
										nodeClassification = undefined
									end
									
								else
									initiationNode = undefined
								end
							end
							// TL MODIFICATIONS ENDS
	
							if ( ok )
								// Make a copy of the map to use so that we don't
								// mess up the original
								tmpData = $WFMain.WFMapPkg.SetMapTempStorage( \
											prgCtx, \
											node, \
											0, \
											Undefined, \
											mapInfo, \
											True )
							
								if ( tmpData.OK == TRUE )
									ok = TRUE
									data.draftprocess_id = tmpData.MapHolder.pID
										
									// TL MODIFICATIONS START  
									if ( IsDefined(initiationNode) && IsDefined(nodeClassification) )
										$KPOMARKETING.WorkUtils.CacheInitiationItemAttrs( data.draftprocess_id, initiationNode, nodeClassification )
									end
									// TL MODIFICATIONS ENDS
									if ( IsDefined( workData ) )
										//Set workflow type to differentiate normal VS signing workflows
										data.workflow_type = Str.format( "%1_%2", workData.type, workData.subtype )
											
									end
										
								else
									ok = FALSE
									errMsg = tmpData.ErrMsg
								end
									
								if ( IsFeature( envelope, "AttachDocuments" ) &&
										IsDefined( envelope.AttachDocuments ) &&
										Str.CmpI( envelope.AttachDocuments, 'TRUE' ) == 0  && Length( docIds ) > 0 )
	
									if ( data.workflow_type == "1_1" )
	
										attachVal = ._AddAttachments( prgCtx, docIds, mapInfo )
	
									else
	
										attachVal = ._CopyAttachments( prgCtx, docIds, mapInfo )
	
									end
	
									ok = attachVal.ok
									errMsg = attachVal.errMsg
									errCode = attachVal.apiError
	
								end
	
																		
							end
								
						else
							ok = FALSE
							errMsg = [WebWork_ErrMsg.CouldNotLoadmap]
						end				
					else
						ok = FALSE
						errMsg = [WFMain_ErrMsg.CouldNotRetrieveSpecifiedVersionFromMap]
						errCode = version
					end
				else
					ok = FALSE
					errMsg = [WebWork_ErrMsg.WorkflowMapHasNoVersions]
				end
			else
				ok = FALSE
				errMsg = [WFMain_ErrMsg.ErrorGettingNodeFromID]
				errCode = node
			end
		else
			ok = FALSE
			errMsg = [WFMain_ErrMsg.ErrorGettingNodeFromID]
		end
			
		if ( ok )
			retVal.ok = ok
			retVal.data = data
		else
			retVal.ok = ok
			retVal.errMsg = errMsg
			retVal.errCode = errCode
		end
			
		return retVal		
	end


end
