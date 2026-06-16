package KPOWFEXTENTION::PatchedObjects

public object WAPIPkg inherits WFMAIN::WAPIPkg

	override script StartWF
		
		function Assoc StartWF(					\
			Object		prgCtx,					\
			Record		mapInfo,				\
			String		name				= Undefined,		\
			List		additions			= Undefined,	\
			Boolean		addEmailAudit		= FALSE,	\
			String		emailUID			= "" )
			
			Assoc		data
			Assoc		workData
			Assoc		retVal
			Assoc		checkVal
			Dynamic		status
			Integer		workID
			//List		pkgInfo
			Object		obj
			String		title
			WAPIMAP		map
			WAPIMAPTASK task
			WAPIWORK	work
			Record		taskRecord
			Record		mapRec
				
			Object		session = prgCtx.WSession()
			Boolean		replaceInstructions = FALSE
				
			//Start Override
			mapInfo = recallMdictData( prgCtx, mapInfo )
			//End Override 
		
		
				
			session.fErrorMsg = Undefined
				
			retVal.OK = True
				
			data.OK = True
			data.Name = name
			data.additions = additions
				
			//validate links because it happens that a loop link on one step can crash CS
			checkVal = .VerifyLinks( mapInfo )
				
			if ( !checkVal.OK )
		
				retVal.OK = checkVal.OK
				retVal.ErrMsg = checkVal.ErrMsg
			end
						
			//validate role IDs since Role IDs can invalid if not using GUI to assign User IDs
			checkVal = .VerifyRoleID( prgCtx, mapInfo )
				
			if ( !checkVal.OK )
		
				retVal.OK = checkVal.OK
				retVal.ErrMsg = checkVal.ErrMsg
			end
				
			if ( retVal.OK )
				
				if ( session.StartTrans() )
		
					obj = $WFMain.WFTypeSubsystem.GetItem( { mapInfo.MAPINFO.TYPE, mapInfo.MAPINFO.SUBTYPE } )
						
					if ( IsDefined( obj ) )
		
						data = obj.ReadyForInitiation( prgCtx, mapInfo, name, additions )
					end
						
					if ( data.OK )
						data = .CustomStartWF( prgCtx, mapInfo, data.Name, data.Additions )
					end
						
					if ( data.OK && IsDefined( data.Name ) )
		
						// Packages are needed for the call to PrepareMapData because it eventually calls ReplaceVariable
						// and without the packages you cannot replace the variables correctly if you are using
						// replacement variables that are attribute or form data.
						// 
						workData.WorkPackage = mapInfo.WORK_PACKAGES
		
						if ( Type( mapInfo.MAPINFO ) == RecArray.RecArrayType )
		
							mapInfo.MAPINFO[ 1 ].TITLE = .ReplaceVariable( prgCtx, data.Name, workData )
		
						elseif ( Type( mapInfo.MAPINFO ) == RecArray.RecordType )
		
							mapInfo.MAPINFO.TITLE = .ReplaceVariable( prgCtx, data.Name, workData )
						end
		
						//mapInfo.MAPINFO.TITLE = .ReplaceVariable( prgCtx, data.Name, workData )
								
						workData.WorkflowTitle = mapInfo.MAPINFO.TITLE
						workData.SubWorkTitle = workData.WorkflowTitle
							
						work = session.AllocWork()
							
						if ( session.CheckRetVal( work ) )
		
							status = $WFMain.WFMapPkg.PrepareMapData( prgCtx, mapInfo, data.Additions, workData )
								
							if ( status.OK )
		
								map = status.Map
									
								status = WAPI.PrepareMap( work, map, WAPI.MAP_FLAG_TEMPMAP )
									
								if ( !IsError( status ) )
		
									workID = status
										
									workData.WorkID = workID
									workData.SubWorkID = workID	
		
									title = .ReplaceVariable( prgCtx, data.Name, workData )
		
									// In UI the title is fetched from mapInfo, so this must also be replaced (e.g. for WorkID)
									if ( Type( mapInfo.MAPINFO ) == RecArray.RecArrayType )
		
										mapInfo.MAPINFO[ 1 ].TITLE = title
									elseif ( Type( mapInfo.MAPINFO ) == RecArray.RecordType )
		
										mapInfo.MAPINFO.TITLE = title
									end
		
									if ( addEmailAudit )
									
										$WFMain.WAPIPkg.AddAuditData( prgCtx,	\
											work,		\
											workID,	\
											workID,	\
											0,		\
											emailUID )
									end
									
									status = WAPI.StartWork( work, title )
		
									if ( !IsError( status ) )
		
										retVal.WorkID = workID
										EchoDebug( Str.Format("mapInfo: %1", mapInfo ) )
		
										// Update Summary Table Here
										retVal = .SaveWSubWorkTaskSummaryDetails(prgCtx,workID,workID)
		
										if ( retVal.OK )
		
											retVal.WorkID = workID
											// Check if task instructions replacement tag WorkID have to be resolved (since WorkID is now available)
											for taskRecord in mapInfo.TASKS
		
												if ( IsDefined( Str.Locate( taskRecord.INSTRUCTIONS, '<WorkID />' ) ) )
		
													replaceInstructions = true
													break
												end
											end
				
											if ( replaceInstructions )    
		
												mapRec = map.pPainter
												EchoDebug( Str.Format("replaceInstructions for map.pPainter: %1", mapRec ) )
		
												// Resolve instructions for all tasks
		
												if ( IsDefined( mapRec ) )						
		
													for taskRecord in mapRec.TASKS
														task = WAPI.AllocNthMapTask(map, taskRecord.TASKID + 1 )
		
		
														if ( !IsError( task ) )
															EchoDebug( Str.Format("Instructions before: %1", task.pINSTRUCTIONS ) )
															task.pINSTRUCTIONS = .ReplaceVariable( prgCtx, task.pINSTRUCTIONS, workData )
															EchoDebug( Str.Format("Instructions after: %1", task.pINSTRUCTIONS ) )
		
		
		
		
		
		
		
		
															WAPI.FreeMapTask( task )
														end
													end
														
													// Replace existing map (WAPI.SaveMap saves the map with different id, so this cannot be used at this point)
													status = WAPI.ReplaceMap(map)
		
													if ( IsError( status ) )
		
														retVal.OK = False
														retVal.ApiError = status
														retVal.ErrMsg = [WFMain_ErrMsg.ErrorSavingMapObject]
													end
												end
											end
										end
									else
		
										retVal.OK = False
										retVal.ApiError = status
		
										if ( IsDefined( session.fErrorMsg ) )
		
											retVal.ErrMsg = session.fErrorMsg
										else
		
											retVal.ErrMsg = [WFMain_ErrMsg.AnErrorOccuredStartingTheWorkflow]
										end
									end
								else
		
									retVal.OK = False
									retVal.ErrMsg = [WFMain_ErrMsg.ErrorPreparingTheWorkflowMap]
									retVal.ApiError = status
								end
									
								WAPI.FreeMap( map )
							else
		
								retVal = status
							end
		
		
							WAPI.FreeWork( work )
						else
		
							retVal.OK = False
							retVal.ApiError = work
							retVal.ErrMsg = [WFMain_ErrMsg.ErrorAllocatingAWorkHandle]
						end
					else
						retVal.OK = False
					
						if ( data.OK )
		
							retVal.ErrMsg = [WFMain_ErrMsg.NoTitleForTheWorkflowWasSet]
						else			
		
							if ( IsDefined( data.ErrMsg ) )
		
								retVal.ErrMsg = data.ErrMsg
							else
		
								retVal.ErrMsg = [WFMain_ErrMsg.AnErrorOccuredStartingTheWorkflow]
							end
						end
							
						if ( !IsDefined( data.ApiError ) )
		
							retVal.ApiError = Error.Get( $WFMain.WFConst.kWFGenericError )
						else
		
							retVal.ApiError = data.ApiError
						end
					end
								
					if ( !session.EndTrans( retVal.OK ) )
		
						retVal.OK = False
						retVal.ErrMsg = [WFMain_ErrMsg.ErrorEndingTransaction]
					end
				else
		
					retVal.OK = False
					retVal.ErrMsg = [WFMain_ErrMsg.ErrorStartingTransaction]
				end
			end
				
			return( retVal )
		end
		function record recallMdictData( object prgCtx, record mapInfo )
			if( isFeature( mapInfo, 'WORK_PACKAGES' ) )
				dynamic r
				for r in mapInfo.WORK_PACKAGES 
						
					Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
					dynamic val, values
					if ( IsDefined( dataType ) )
						if( dataType.OSName == 'WFAttributes' )
							dynamic child, uData = r.USERDATA 
							//values = uData.StepData.Content.RootSet.ValueTemplate.Values[ 1 ]
							values = uData.Content.RootSet.ValueTemplate.Values[ 1 ]
							//for child in uData.StepData.Content.RootSet.Children
							for child in uData.Content.RootSet.Children
								if ( child.Type == 620 )
											
									val = values.( child.ID ).Values[1]
									if ( !IsDefined( val ) ) 
										// Generate
										val = $KPODICTIONARIES.Utils.generateUniqueMValue( prgCtx )
										// Save new value to WF
										if( isFeature( r.USERDATA, 'StepData' ) && 
												iSdefined( r.USERDATA.StepData  ) &&
												isFeature( r.USERDATA.StepData, 'AttrData') )
													
											r.USERDATA.StepData.AttrData.Values[1].( child.ID ).Values = { val }
										end
												
										if( isFeature( r.USERDATA, 'StepData' ) && 
												isDefined( r.USERDATA.StepData  ) &&
												isFeature( r.USERDATA.StepData, 'Content') &&
												isDefined( r.USERDATA.StepData.Content ) && 
												isFeature( r.USERDATA.StepData.Content, 'RootSet' ) &&
												isDefined( r.USERDATA.StepData.Content.RootSet ) )
													
											r.USERDATA.StepData.Content.RootSet.ValueTemplate.Values[ 1 ].( child.ID ).Values = { val }
										end
												
										r.USERDATA.Content.RootSet.ValueTemplate.Values[ 1 ].( child.ID ).Values = { val }
												
										if( isFeature( r.USERDATA, 'AttrAssoc' ) && isDefined( r.USERDATA.AttrAssoc ) )
											string _key  = 'Attributes[1].' + child.Name + '[1]'
											dynamic _rec
											for _rec in r.USERDATA.AttrAssoc.fValueChanges
												if( _rec.Key == _key )
													_rec.Old = val
													_rec.New = val
												end
											end
										end
										// Mark as binded
										markMDicValAsBinded( prgCtx, val )
									else
										// Mark as binded
										markMDicValAsBinded( prgCtx, val )
									end
								end
							end
						end
					end
				end
			end
			return mapInfo
		end
				
		function void markMDicValAsBinded( object prgCtx, dynamic val )
			$KPODICTIONARIES.MultyUtils.markMValueAsBinded( prgCtx, val )
		end
	endscript

	override function Dynamic GenericCB(\
		Object		prgCtx,\
		Integer		reason,\
		Dynamic		data )

		//
		//* PATCHED in kpowfextention
		//+ additional parameters to callback
		//
		
		Dynamic                         extraData
		Dynamic                         info
		Dynamic                         retVal
		Integer                         returnSubWorkID
		Integer                         returnTaskID
		Integer                         subWorkID
		Integer                         taskID
		Integer                         workID
		List                            cbInfo
		List                            existingIDs
		List                            item
		List                            itemInfo
		WAPIWORK                        work
		WAPIWORK                        work2
		Boolean                         performerCB
		Integer                         errorConst
		Object                          session
		Integer                         startTime

		Boolean                         processSummaryTableUpdate = FALSE
		String                          functionName = "WAPIPkg.GenericCB"


		if ( $WFMain.WFLogHelper.IsTraceEnabled() )

			startTime = Date.Tick()
			$WFMain.WFLogHelper.TraceFunctionCall( functionName )
			$WFMain.WFLogHelper.TraceFunctionParameter( "prgCtx", prgCtx )
			$WFMain.WFLogHelper.TraceFunctionParameter( "reason", reason )
			$WFMain.WFLogHelper.TraceFunctionParameter( "data", data )

		end

		performerCB = ( reason == WAPI.CB_TASK_EVALUATEPERFORMER )
		errorConst = $WFMain.WFConst.kWFGenericError
		session = prgCtx.WSession()
		session.fErrorMsg = Undefined

		if ( IsDefined( data ) && ( Type( data ) == ListType ) )

			//echo( Str.Format("xxx %1 --- %2",cbInfo[ 1 ],reason) )

			if ( Length( data ) > 4 )

				work = data[ 1 ]
				workID = data[ 2 ]
				subWorkID = data[ 3 ]
				taskID = data[ 4 ]
				info = data[ 5 ]
				returnSubWorkID = data[ 6 ]
				returnTaskID = data[ 7 ]
				Dynamic                 iterNum = data[8]


				//Removing duplicates from info list except workflow map designer event scripts

				for item in info

					if( item[1] == $WFMain.WFConst.kCBRunEventScript || !( item[1] in existingIDs ) )

						existingIDs = { @existingIDs, item[1] }
						itemInfo = { @itemInfo, item }

					else

						echo( "Duplcaite item : " + Str.ValueToString( item ) )

					end

				end

				info = itemInfo

				for cbInfo in info

					//echo( Str.Format("%1 --- %2",cbInfo[ 1 ],reason) )

					retVal = Undefined

					switch( cbInfo[ 1 ] )

						case 1	// WFConst.kCBAddAudit

							.AddAuditData( prgCtx, work, workID, subWorkID, taskID, cbInfo[ 2 ], iterNum )

						end

						case 3	// WFConst.kCBCreateWrkPkg

							String      name = $LLIAPI.FormatPkg.ValToString( cbInfo[ 2 ][ 1 ] )
							RecArray    pkgs = cbInfo[ 2 ][ 2 ]


							if ( IsDefined( pkgs ) )

								retVal = .CreateWorkPackage( prgCtx, workID, subWorkID, pkgs, { name, subWorkID } )

							end

							if ( retVal.OK )

								.AddIndexNotifyRow(\
									prgCtx,\
									workID,\
									subWorkID,\
									$WFMain.WFConst.kIndexAddUpdate )

							end

						end

						case 4	// WFConst.kCBDeleteWrkPkg

							retVal = .DeleteWorkPackages( prgCtx, workID, subWorkID )

							if ( retVal.OK )

								.AddIndexNotifyRow(\
									prgCtx,\
									workID,\
									subWorkID,\
									$WFMain.WFConst.kIndexDelete )

							end

						end

						case 5	// WFConst.kCBSetSubWrkData

							RecArray    pkgs = cbInfo[ 2 ]


							if ( IsDefined( pkgs ) )

								retVal = .SetSubWorkData(\
											prgCtx,\
											work,\
											workID,\
											subWorkID,\
											taskID,\
											returnSubWorkID,\
											returnTaskID,\
											pkgs )

								if ( retVal.OK )

									.AddIndexNotifyRow(\
										prgCtx,\
										workID,\
										subWorkID,\
										$WFMain.WFConst.kIndexAddUpdate )

								end

							end

						end

						case 6	// WFConst.kCBSetSubWrkRtnData

							RecArray    pkgs = cbInfo[ 2 ]


							if ( IsDefined( pkgs ) )

								retVal = .SetSubWorkReturnData(\
											prgCtx,\
											work,\
											workID,\
											subWorkID,\
											taskID,\
											returnSubWorkID,\
											returnTaskID,\
											pkgs )

								if ( retVal )

									.AddIndexNotifyRow(\
										prgCtx,\
										workID,\
										returnSubWorkID,\
										$WFMain.WFConst.kIndexAddUpdate )

								end

							end

						end

						case 7	// WFConst.kCBEvalCondition

							retVal = .EvaluateCondition( prgCtx, workID, subWorkID, taskID, cbInfo[ 2 ] )

						end

						case 8	// WFConst.kCBSetWrkUserData

							if ( returnSubWorkID == 0 )		// a main workflow

								retVal = .SetWorkUserData( prgCtx, work, cbInfo[ 2 ], workID )

							end

						end

						case 9	// WFConst.kCBLoadSubMap

							Record      task = cbInfo[ 2 ]


							if ( IsDefined( task ) )

								retVal = .LoadSubMap( prgCtx, work, workID, subWorkID, task )

								if ( retVal.OK )

									retVal = retVal.MapID

								end

							else

								retval = Assoc.CreateAssoc()
								retVal.OK = FALSE
								retVal.ApiError = Error.Get( errorConst )
								retVal.ErrMsg = [WFMain_ErrMsg.ErrorStartingStep]

							end

						end

						case 11	// WFConst.kCBSetTaskDoneData

							retVal = .SetTaskDoneData( prgCtx, work, workID, subWorkID, taskID, iterNum )

							if ( retVal.OK )

								.AddIndexNotifyRow(\
									prgCtx,\
									workID,\
									subWorkID,\
									$WFMain.WFConst.kIndexAddUpdate )

							end

						end

						case 12	// WFConst.kCBGetInitiator

							retVal = .GetInitiatorID( prgCtx, workID )

						end

						case 13	// WFConst.kCBSetGrpStepPerformer

							// Set the group step performer so that after a loopback
							// the step will be assigned to the whole group again

							retVal = cbInfo[ 2 ]

						end

						case 14	// WFConst.kCBExpandGroup

							Object      taskType

							Assoc       expandInfo = cbInfo[ 2 ]


							retVal = Error.Get( errorConst )

							taskType = $WFMain.WFTaskSubsystem.GetItem( { expandInfo.TYPE, expandInfo.SUBTYPE } )

							if ( IsDefined( taskType ) )

								retVal = taskType.SendToGroupMembers(
											prgCtx,
											work,
											workID,
											subWorkID,
											taskID,
											expandInfo )

								if ( retVal.OK )

									retVal = retVal.MapID

								end

							end

						end

						case 15	// WFConst.kCBExpandGroupDispo

							//
							// Force the disposition choice to Concensus if it was undefined.
							// An undefined disposition choice will never create a disposition value to be used by the host workflow
							//

							if ( Isundefined( cbInfo[ 2 ] ) )

								echo( "*** GenericCB: Setting disposition choice to Concensus ***" )
								// DO NOT XLATE THIS
								cbInfo[ 2 ] = 'Concensus'

							end

							Assoc       status
							Dynamic     task


							status = .GetGroupDispoChoice( prgCtx, workID, subWorkID, cbInfo[ 2 ] )

							if ( status.OK )

								if ( IsDefined( status.Choice ) )

									task = session.LoadTaskStatus( workID, returnSubWorkID, returnTaskID )

									if ( !IsError( task ) )

										task = task[ 1 ]

										retVal = .SaveDisposition( prgCtx, work, task, status.Choice )

									else

										retVal = task

									end

								end

							else

								session.fErrorMsg = status.ErrMsg

								if ( IsDefined( status.ApiError ) )

									retVal = status.ApiError

								else

									retVal = Error.Get( errorConst )

								end

							end

						end

						case 16	// WFConst.kCBSetExpandGroupData

							Assoc       status


							status = .SetExpandGroupData(\
										prgCtx,\
										work,\
										workID,\
										subWorkID,\
										taskID,\
										returnSubWorkID,\
										returnTaskID )

							if ( !status.OK )

								retVal = status.ApiError

							end

						end

						case 17	// WFConst.kCBGetExpandGroupData

							Assoc       status


							status = .GetExpandGroupData(\
										prgCtx,\
										workID,\
										subWorkID,\
										taskID,\
										returnSubWorkID,\
										returnTaskID )

							if ( !status.OK )

								retVal = status.ApiError

							end

						end

						case 18	// WFConst.kCBSetProcessTaskData

							Assoc       status
							Assoc       replaceData
							Object      pkgType
							RecArray    workData
							Record      r
							String      key


							work2 = prgCtx.wSession().AllocWork()
							WAPI.AccessWork( work2, workID, subWorkID )

							workData = .LoadWorkData( prgCtx, work2 )

							if ( !IsError( workData ) )

								replaceData.WorkID = workID
								replaceData.SubWorkID = subWorkID

								for r in workData

									key = Str.Format( '%1_%2', r.Type, r.SubType )

									if ( IsFeature( cbInfo[ 2 ], key ) )

										pkgType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )

										if ( IsDefined( pkgType ) )

											status = pkgType.SetProcessTaskData(\
														prgCtx,\
														workID,\
														subWorkID,\
														taskID,\
														r.USERDATA,\
														cbInfo[ 2 ].( key ),\
														replaceData )

											if ( !status.OK )

												retVal = ( IsDefined( status.ApiError ) ) ? status.ApiError : Error.Get( errorConst )

												if ( IsDefined( status.ErrMsg ) )

													prgCtx.WSession().fErrorMsg = status.ErrMsg

												end

												break

											end

										end

									end

								end

							else

								retVal = workData

							end

							WAPI.FreeWork( work2 )

							if ( !IsError( retVal ) )

								.AddIndexNotifyRow(\
									prgCtx,\
									workID,\
									subWorkID,\
									$WFMain.WFConst.kIndexAddUpdate )

							end

						end

						case 19 // WFConst.kCBRolePerformerCallback

							Object      obj

							Assoc       roleInfo = cbInfo[ 2 ]


							obj = $WFMain.WFRoleSubsystem.GetItem( { roleInfo.Type, roleInfo.SubType } )

							if ( IsDefined( obj ) )

								retVal = obj.PerformerCallback(\
											prgCtx,\
											work,\
											workID,\
											subWorkID,\
											taskID,\
											returnSubWorkID,\
											returnTaskID,\
											roleInfo.Data,\
											extraData )

								if ( !IsError( retVal ) )

									.AddIndexNotifyRow(\
										prgCtx,\
										workID,\
										subWorkID,\
										$WFMain.WFConst.kIndexAddUpdate )

								end

							else

								retVal = Undefined

							end

						end

						case 20 // WFConst.kCBAdvancedPerformer

							retVal = .SetAdvancedPerformer(\
										prgCtx,\
										workID,\
										subWorkID,\
										taskID,\
										cbInfo[ 2 ] )

							if ( retVal.OK )

								retVal = retVal.UserID
								.AddIndexNotifyRow(\
									prgCtx,\
									workID,\
									subWorkID,\
									$WFMain.WFConst.kIndexAddUpdate )

							end

						end

						// process email

						case 21 // WFConst.kCBProcessSendingEMail

							Object      taskObj = $WFMain.WFTaskSubsystem.GetItemByName( "Process" )


							if IsDefined( taskObj )

								retVal = taskobj.SendingEMail(\
											prgCtx,\
											workID,\
											subWorkID,\
											taskID,\
											cbInfo[ 2 ] )

							end

						end

						// determine if item handler step should auto complete

						case 22	// WFConst.kCBDMTAutoComplete

							Object      taskObj = $WFMain.WFTaskSubsystem.GetItemByName( "DocManipulationTask" )


							if IsDefined( taskObj )

								retVal = taskobj.AutoComplete(\
											prgCtx,\
											workID,\
											subWorkID,\
											taskID )

								retVal = TRUE

							end

						end

						// perform DMT operations

						case 23	// WFConst.kCBDMTPerformOperations

							Object      taskObj = $WFMain.WFTaskSubsystem.GetItemByName( "DocManipulationTask" )


							if IsDefined( taskObj )

								retVal = taskobj.PerformOperations(\
											prgCtx,\
											workID,\
											subWorkID,\
											taskID )

							end

						end

						// Workflow status set

						case 24	// WFConst.kCBWrkSetStatus

							retVal = .SetWFStatus( prgCtx, work, cbInfo[ 2 ], workID )

						end

						case 99	// WFConst.kCBRunEventScript

							// Find and run the script that the map designer attached to
							// the callback event

							List        objList
							Object      scriptObject

							String      scriptName = cbInfo[ 2 ]


							retVal = Undefined

							switch ( reason )

								case WAPI.CB_TASK_EVALUATEPERFORMER

									objList = $WFMain.WFCBPerformerSubsystem.GetItems()

								end

								case WAPI.CB_TASK_EVALUATESUBMAPID

									objList = $WFMain.WFCBSubmapSubsystem.GetItems()

								end

								default

									objList = $WFMain.WFCBGeneralSubsystem.GetItems()

								end

							end

							for scriptObject in objList

								if ( OS.IsObject( scriptObject ) && OS.IsFeature( scriptObject, scriptName ) )
									// patched by kpowfextention
									if length(cbInfo) == 3 && IsDefined(cbInfo[3]) && length(cbInfo[3]) > 0 && isFeature(scriptObject, 'fAdditionalParams')
										scriptObject.fAdditionalParams = cbInfo[3]
									end
									// patch end
									retVal = scriptObject.( scriptName )(\
												prgCtx,\
												work,\
												workID,\
												subWorkID,\
												taskID,\
												returnSubWorkID,\
												returnTaskID,\
												extraData )

									break

								end

							end

							if ( !IsError( retVal ) && ( retVal != FALSE ) )

								.AddIndexNotifyRow(\
									prgCtx,\
									workID,\
									subWorkID,\
									$WFMain.WFConst.kIndexAddUpdate )

							end

						end

						default

							retVal = .CustomCB(\
										prgCtx,\
										work,\
										workID,\
										subWorkID,\
										taskID,\
										returnSubWorkID,\
										returnTaskID,\
										cbInfo,\
										extraData )

							if ( !IsError( retVal ) )

								.AddIndexNotifyRow(\
									prgCtx,\
									workID,\
									subWorkID,\
									$WFMain.WFConst.kIndexAddUpdate )

							end

						end

					end



					// If running performer callback scripts, set extraData equal to
					// the retVal from the script so that it can be passed into the
					// next performer script that is scheduled to run

					if ( performerCB && IsDefined( retVal ) && !IsError( retVal ) )

						extraData = retVal

					end

					if ( Type( retVal ) == Assoc.AssocType )

						if ( !retVal.OK )

							if ( IsDefined( retVal.ErrMsg ) )

								session.fErrorMsg = retVal.ErrMsg

							end

							if ( IsDefined( retVal.ApiError ) )

								retVal = retVal.ApiError

							else

								retVal = Error.Get( errorConst )

							end

						end

					end

					breakif ( ( ( Type( retVal ) == BooleanType ) && !retVal ) || IsError( retVal ) )

				end

				//Update Summary Data Table Here if reason is TASKDONE ( 224 )
				// OR sub work map initiated ( 201 )

				if( reason == $WFMain.WFConst.kWFTaskDone || reason == $WFMain.WFConst.kWFSubmapInitiated )

					if ( Type( retVal ) == Assoc.AssocType && retVal.OK )

						processSummaryTableUpdate = TRUE

					elseif ( Type( retVal ) == BooleanType && retVal )

						processSummaryTableUpdate = TRUE

					elseif ( IsNotError( retVal ) )

						processSummaryTableUpdate = TRUE

					end

					if( processSummaryTableUpdate )

						// Update Summary Table Here
						retVal = $WFMain.WAPIPkg.SaveWSubWorkTaskSummaryDetails( prgCtx, workID, subWorkID )

						if( retVal.OK != TRUE )

							if ( IsDefined( retVal.ErrMsg ) )

								session.fErrorMsg = retVal.ErrMsg

							end

							if ( IsDefined( retVal.ApiError ) )

								retVal = retVal.ApiError

							else

								retVal = Error.Get( errorConst )

							end

						end

					end

				end

			end

		end

		// We must return an error if retVal is a boolean that is
		// set to false.

		if ( Type( retVal ) == BooleanType )

			if ( !retVal )

				retVal = Error.Get( errorConst )

			end

		end


		if ( $WFMain.WFLogHelper.IsTraceEnabled() )

			$WFMain.WFLogHelper.TraceFunctionReturnValue( functionName, retVal )
			$WFMain.WFLogHelper.TraceFunctionReturn( functionName, Date.Tick() - startTime )

		end

		return( retVal )

	end
	
	override Script SetWFStatus


		function Integer SetWFStatus(\
			Object			prgCtx,\
			WAPIWORK		work,\
			Integer			which,\
			Integer			workID )

			Integer status
			List    data

			Integer retVal = 0
			Object  session = prgCtx.WSession()

			Assoc   rtnVal


			.fAuditStatus = TRUE

			switch ( which )

				case WAPI.WORK_STATUS_SUSPENDED

					retVal = SuspendWorkflow( prgCtx, work, workID )

					if ( retVal == WAPI.WORK_STATUS_SUSPENDED )

						rtnVal = $LLIAPI.AuditSubsystem.Audit(\
									$AuditWorkflowStatusChanged,\
									prgCtx,\
									workID,\
									Undefined,\
									Undefined,\
									[WFMAIN_STATUS.Suspended] )

						if !rtnVal.OK

							.fAuditStatus = FALSE

						end

					end

				end

				case WAPI.WORK_STATUS_EXECUTING

					retVal = ResumeWorkflow( prgCtx, work, workID )

					if ( retVal == WAPI.WORK_STATUS_EXECUTING )

						rtnVal = $LLIAPI.AuditSubsystem.Audit(\
									$AuditWorkflowStatusChanged,\
									prgCtx,\
									workID,\
									Undefined,\
									Undefined,\
									[WFMAIN_STATUS.Resumed] )

						if !rtnVal.OK

							.fAuditStatus = FALSE

						end

					end

				end

				case WAPI.WORK_STATUS_STOPPED

					data = session.LoadWorkStatus( workID )

					if ( session.CheckRetVal( data ) )

						status = data[ 1 ][ 1 ].WORK_STATUS

						retVal = StopWorkflow( prgCtx, work, workID, status )

						if ( retVal == WAPI.WORK_STATUS_STOPPED )

							rtnVal = $LLIAPI.AuditSubsystem.Audit(\
										$AuditWorkflowStatusChanged,\
										prgCtx,\
										workID,\
										Undefined,\
										Undefined,\
										[WFMAIN_STATUS.Stopped] )

							if !rtnVal.OK

								.fAuditStatus = FALSE

							end

						else

							if ( retVal == WAPI.WORK_STATUS_SUSPENDED )

								rtnVal = $LLIAPI.AuditSubsystem.Audit(\
											$AuditWorkflowStatusChanged,\
											prgCtx,\
											workID,\
											Undefined,\
											Undefined,\
											[WFMAIN_STATUS.Suspended] )

								if !rtnVal.OK

									.fAuditStatus = FALSE

								end

							end

						end

					end

				end

				case WAPI.WORK_STATUS_ARCHIVED

					retVal = ArchiveWorkflow( prgCtx, work, workID )

					if ( retVal == WAPI.WORK_STATUS_ARCHIVED )

						rtnVal = $LLIAPI.AuditSubsystem.Audit(\
									$AuditWorkflowStatusChanged,\
									prgCtx,\
									workID,\
									Undefined,\
									Undefined,\
									[WFMAIN_STATUS.Archived] )

						if !rtnVal.OK

							.fAuditStatus = FALSE

						end

					end

				end

				default

					if ( which == $WFMain.WFConst.kWFDelete )

						data = session.LoadWorkStatus( workID )

						retVal = DeleteWorkflow( prgCtx, work, workID )

						if ( retVal == $WFMain.WFConst.kWFDelete )

							rtnVal = $LLIAPI.AuditSubsystem.Audit(\
										$AuditWorkflowStatusChanged,\
										prgCtx,\
										workID,\
										Undefined,\
										Undefined,\
										[WFMAIN_STATUS.Deleted],\
										data[2][1].SUBWORK_TITLE )

							if !rtnVal.OK

								.fAuditStatus = FALSE

							end
							
							string sqlStr = "UPDATE KPO_InitiateWF_Data SET DeletedUserID = :A1, DeletedDate = :A2 WHERE WorkID = :A3"
							$SSCommon.Utils.execSQL( prgCtx, this, sqlStr, false, {prgCtx.fUserID, Date.Now(), workID} )
							
							sqlStr = str.format( "delete from KPO_PPA_WFHistory where WorkID = %1", workID )
							$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
							
						end

					end

				end

			end

			return( retVal )

		end


		function Integer ArchiveWorkflow(\
			Object			prgCtx,\
			WAPIWORK		work,\
			Integer			workID )

			Integer retStatus = 0


			if ( prgCtx.WSession().CheckRetVal( WAPI.ArchiveWork( work, workID ) ) )

				retStatus = WAPI.WORK_STATUS_ARCHIVED

			end

			return( retStatus )

		end


		function Integer SuspendWorkflow(\
			Object			prgCtx,\
			WAPIWORK		work,\
			Integer			workID )

			Integer retStatus = 0


			if ( prgCtx.WSession().CheckRetVal( WAPI.SuspendWork( work, workID ) ) )

				retStatus = WAPI.WORK_STATUS_SUSPENDED

			end

			return( retStatus )

		end


		function Integer ResumeWorkflow(\
			Object			prgCtx,\
			WAPIWORK		work,\
			Integer			workID )

			Integer retStatus = 0


			if ( prgCtx.WSession().CheckRetVal( WAPI.ResumeWork( work, workID ) ) )

				retStatus = WAPI.WORK_STATUS_EXECUTING

			end

			return( retStatus )

		end


		function Integer StopWorkflow(\
			Object			prgCtx,\
			WAPIWORK		work,\
			Integer			workID,\
			Integer			origStatus )

			Integer retStatus

			Boolean ok = TRUE
			Object  session = prgCtx.WSession()


			if ( origStatus != WAPI.WORK_STATUS_SUSPENDED )

				if ( session.CheckRetVal( WAPI.SuspendWork( work, workID ) ) )

					retStatus = WAPI.WORK_STATUS_SUSPENDED

				else

					ok = FALSE

				end

			end

			if ( ok )

				if ( session.CheckRetVal( WAPI.StopWork( work, workID ) ) )

					retStatus = WAPI.WORK_STATUS_STOPPED

				end

			end

			return( retStatus )

		end


		function Integer DeleteWorkflow(\
			Object	prgCtx,\
			WAPIWORK		work,\
			Integer	workId )

			Boolean		success

			Integer		retStatus = 0
			Object		WSession = prgCtx.WSession()


			success = WSession.CheckRetVal( WAPI.DeleteWork( work, workID ) )

			if ( success )

				retStatus = $WFMain.WFConst.kWFDelete

			end

			return( retStatus )

		end



	endscript

end

