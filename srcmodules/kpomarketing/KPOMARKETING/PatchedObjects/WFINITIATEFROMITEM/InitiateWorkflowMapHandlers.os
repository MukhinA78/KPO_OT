package KPOMARKETING::PatchedObjects::WFINITIATEFROMITEM

public Object InitiateWorkflowMapHandlers inherits WFINITIATEFROMITEM::InitiateWorkflowMapHandlers


	override function Assoc Initiate( Object prgCtx, Record r )

		Assoc       result
		Assoc       tmpData
		Boolean     documentProcessed
		DAPINODE    attachFolder
		DAPINODE    node					// The WF map node
		Dynamic     checkVal
		List        docInfo
		List        docNamesList
		Object      webNode
		Record      mapInfo
		Record      p
		Record      workData
		String      docId
		String      docName
		String      attachmentId
		Object      obj

		List        docIDs = {}
		Integer     verNum = ( IsFeature( r, 'Version' ) ) ? r.Version : Undefined
		Object      dSession = prgCtx.DapiSess()
		Object      attchObj = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
		Assoc       output = Assoc.CreateAssoc()
		String      errorAttachments = ""



		node = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, r.WFMapsDataID )

		if ( !IsError( node ) )

			if ( node.pVersionNum > 0 )

				// Store this modified map definition in a temporary map and call initate on that map.  
				tmpData = $WFMain.WFMapPkg.SetMapTempStorage( prgCtx, node, 0, verNum, Undefined, TRUE )

				if ( tmpData.OK )

					mapInfo = tmpData.MapInfo

					if ( IsDefined( mapInfo ) )

						if ( IsUndefined( mapInfo.MAPINFO.INITIATECB ) )

							mapInfo.MAPINFO.INITIATECB = {}

						end

						//mapInfo.MAPINFO.INITIATECB = { @mapInfo.MAPINFO.INITIATECB, { $WFMain.WFConst.kCBRunEventScript } }
						workData = mapInfo.MAPINFO

						if ( IsFeature( r, "DocID_list" ) && IsDefined( r.DocID_list ) )

							for attachmentId in r.DocID_list

								docIDs = { @docIDs, Str.StringToInteger( attachmentId ) }

							end

							//save docID list to mapinfo
							workData.CustomData = 
								$WFInitiateFromItem.Utils.AddInfoToWFMap( workData.CustomData, 'DocIDs', docIDs )
							workData.CustomData = $WFInitiateFromItem.Utils.AddInfoToWFMap(
													workData.CustomData,
													'DocVersion_list',
													r.DocVersion_list )

							//CustomActionForMultipleItems can be performed here after collecting WFMap.CustomData
							checkVal = .CustomActionForMultipleItems( prgCtx, workData, docIDs )

						else

							docIDs = { @docIDs, r.DocID }

							//save docID to mapinfo
							workData.CustomData = 
								$WFInitiateFromItem.Utils.AddInfoToWFMap( workData.CustomData, 'DocID', r.DocID )
							workData.CustomData = 
								$WFInitiateFromItem.Utils.AddInfoToWFMap(
									workData.CustomData,
									'DocVersion',
									r.DocVersion )


							//CustomAction can be performed here after collecting WFMap.CustomData
							checkVal = .CustomAction( prgCtx, workData, r.DocId )

						end


						if ( checkVal.ok == TRUE )

							workData = checkVal.workData

						else

							output.fError = checkVal.errMsg

						end



						if ( !IsDefined( output.fError ) )

							mapInfo.MAPINFO = workData

							// we are not creating an alias anymore. An release is created with a WF event script.

							for p in mapInfo.WORK_PACKAGES

								if ( { p.Type, p.SubType } == { attchObj.fType, attchObj.fSubType } )

									attachFolder = 
										DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, p.USERDATA, TRUE )

									if ( IsNotError( attachFolder ) )	//.CheckError

										// Check if a Workflow type is registered with custom implementation of "Initiate from Document"

										obj = $WFMain.WFTypeSubsystem.GetItem(
											{ mapInfo.MAPINFO.TYPE, mapInfo.MAPINFO.SUBTYPE } )

										if( IsDefined( obj ) )

											result = obj.InitiateFromDocument( prgCtx, attachFolder, docIDs )

											if( result.ok == TRUE )


												documentProcessed = result.documentProcessed


											else

												output.fError = result.errMsg

											end

										end

										if( documentProcessed != TRUE )

											if ( IsFeature( r, "DocID_list" ) && IsDefined( r.DocID_list ) )

												for docId in r.DocID_list

													result = 
														.AddAttachment(
															prgCtx,
															Str.StringToInteger( docId ),
															attachFolder )

													if ( !result.OK )

														docName = Str.Format( 'DocNames[%1]', docId )


														if ( IsFeature( r, docName ) && IsDefined( r.( docName ) ) )

															if ( Length( errorAttachments ) == 0 )

																errorAttachments = r.( docName )

															else

																errorAttachments = 
																	Str.Join(
																		{ errorAttachments, r.( docName ) },
																		", " )

															end

														else

															output.fError = 
																[WFINITIATEFROMITEM_ERROR.AnErrorOccuredCreatingTheAliasInTheWorkflowAttachments]

														end

													end

												end


												if ( Length( errorAttachments ) > 0 )

													output.fError = Str.Format(
																		[WFINITIATEFROMITEM_ERROR.UnableToStartWorkflow],
																		errorAttachments )

												end

											else

												result = .AddAttachment( prgCtx, r.DocID, attachFolder )

												if ( !result.OK )

													// "DocNames" feature will not be available if the workflow is initiated from classic UI
													docName = Str.Format( 'DocNames[%1]', r.DocID )


													if ( IsFeature( r, docName ) && IsDefined( r.( docName ) ) )

														output.fError = Str.Format(
																			[WFINITIATEFROMITEM_ERROR.UnableToStartWorkflow],
																			r.( docName ) )

													else

														// Showing generic error message if the doc info is not present
														output.fError = 
															[WFINITIATEFROMITEM_ERROR.AnErrorOccuredCreatingTheAliasInTheWorkflowAttachments]

													end

												end

											end


										end

									end

								end

								if ( { p.Type, p.SubType } == { 12, 1 } )

									p.userData = r.DocID

								end

							end

							//Allow the extensions to set any custom data to the workflow before saving
							obj = $WFMain.WFTypeSubsystem.GetItem( { workData.type, workData.subtype } )

							if ( IsDefined( obj ) )

								result = obj.SetCustomMapData( prgCtx, mapInfo )

								if ( result.ok != TRUE )

									EchoError(
										Str.Format( "Error setting the custom data for the workflow, wfType: %1, wfSubType: %2",
										workData.type, workData.subtype ) )
									output.fError = [WFINITIATEFROMITEM_ERROR.AnErrorOccurredInitiatingTheWorkflowMap]

								end

							end

						end

						// TL MODIFICATIONS START
						Dynamic initiationNode = undefined
						Assoc   nodeClassification = undefined
						
						if (!IsDefined(output.fError))
							Integer nodeID
							if (IsFeature(r, "DocID") && IsDefined(r.DocID))
								nodeID = Str.StringToInteger(Str.String(r.DocID))
							end
							
							if (!IsError(nodeID) && IsDefined(nodeID))
								initiationNode = DAPI.GetNodeByID(prgCtx.fDSession.fSession, nodeID)
								if !IsError( initiationNode )
									nodeClassification = $WFINITIATEFROMITEM.Utils.GetClassifications( prgCtx, initiationNode )
									if !IsError(nodeClassification)
										Assoc res = $KPOMARKETING.WorkUtils.UpdateWFDraftForm(mapInfo, initiationNode, nodeClassification)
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
						end
						// TL MODIFICATIONS ENDS
						
						if ( !IsDefined( output.fError ) )

							// Save our modified temporary map

							if ( $WFMain.WFMapPkg.SaveMap( prgCtx, mapInfo, tmpData.MapHolder ) )

								webNode = $WebNode.WebNodes.GetItem( tmpData.MapHolder.pSubType )

								// Call the initiate url for the new map.
								output.fLocation = webNode.Cmd( 'initiate' ).URL(
													r,
													$WebNode.WebNodeUtils.NodeToWebNode( tmpData.MapHolder ),
													r.NextURL )
								
								// TL MODIFICATIONS START  
								if ( IsDefined(initiationNode) && IsDefined(nodeClassification) )
									$KPOMARKETING.WorkUtils.CacheInitiationItemAttrs( tmpData.MapHolder.pID, initiationNode, nodeClassification )
								end
								// TL MODIFICATIONS ENDS

							else

								output.fError = [WFINITIATEFROMITEM_ERROR.AnErrorOccurredSavingTheWorkflowMap]

							end

						end

					else

						output.fError = [WFINITIATEFROMITEM_ERROR.AnErrorOccurredInitiatingTheWorkflowMap]
						output.fErrorDetail = [WFINITIATEFROMITEM_ERROR.AnErrorOccuredLoadingTheMap]

					end

				else

					output.fError = [WFINITIATEFROMITEM_ERROR.AnErrorOccurredInitiatingTheWorkflowMap]
					output.fErrorDetail = [WFINITIATEFROMITEM_ERROR.UnableToAccessTemporaryStorage]

				end

			else

				output.fError = [WFINITIATEFROMITEM_ERROR.AnErrorOccurredInitiatingTheWorkflowMap]
				output.fErrorDetail = [WFINITIATEFROMITEM_ERROR.ThereAreNoVersionsForThisWorkflowMap]

			end

		else

			output.fError = [WFINITIATEFROMITEM_ERROR.UnableToAccessWorkflowMap]

		end

		output.ok = TRUE
		output.apiError = Undefined
		output.errMsg = Undefined

		return output

	end

end
