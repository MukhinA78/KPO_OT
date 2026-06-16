package DIGITALCATALOG::Utils

public Object DDMWFUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	public script InitiateWF
		
		function Assoc InitiateWF(\
				object		prgCtx,\
				integer		MapID, \
				string		WFName, \
				string		userName = undefined, \
				string		disciplines = undefined, \
				integer		DDMID = undefined \
				)
			
			assoc		res
			
			if( isDefined( userName ) )
				
				res = $KPOFIN.Utils.getUserSession(prgCtx, userName )
				
				if !res.ok
					return res
				end
				
				prgCtx = res.data
			end
			
			dynamic		mapDapi
			object		dapiCtx	= prgCtx.DSession()
			
			mapDapi = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, MapID )
			
			if( isError( mapDapi ) )
				return assoc{"ok":false, "errMsg" : Error.ErrorToString( mapDapi ) }
			end
			Object tmpData = $WFMain.WFMapPkg.SetMapTempStorage( \
					prgCtx, \
					mapDapi, \
					0, \
					Undefined, \
					Undefined, \
					true )
			Record		  mapInfo = tmpData.mapInfo
			
			while Str.ByteLength(WFName) > 248
				WFName = WFName[1:length(WFName) - 1]
			end
			
			mapInfo.mapInfo.TITLE = WFName
			
			res = StartWorkflow( prgCtx, mapInfo, MapID, disciplines, DDMID)
			if IsError(res) || !res.ok
				return assoc{"ok":res.ok, "errMsg" : res.ErrMsg }
			end
			
			return assoc{ "ok" : true, "data" : res.WorkID, "errMsg" : undefined }
		end
		
		function Assoc StartWorkflow( \
			Object		prgCtx, \
			Record		mapInfo, \
			Integer		mapID,
			string		disciplines, \
			integer		DDMID )
			
			Assoc		retVal, workData
			Dynamic		status
			List		data
			RecArray	pkgCopy
			
			retVal.OK = True
			
			// If data was to be added at the start step, then check that
			// all required data was added
			
			if ( mapInfo.Tasks[ 1 ].UserData.Display )
				pkgCopy = $LLIAPI.RecArrayPkg.CopyRec( mapInfo.WORK_PACKAGES )
				
				// Strip away data not available to the start step
				
				$WebWork.WFPkg.GetStartTaskData( prgCtx, mapInfo.Tasks[ 1 ], pkgCopy, mapID )
				
				data = $WFMain.WAPIPkg.CheckWrkPkgTaskDone( prgCtx, pkgCopy )
				
				if ( !data[ 1 ] )
					retVal.OK = False
					retVal.ErrMsg = data[ 2 ]
				end
			end
			
			if ( retVal.OK )
				// make sure title is set to something
				
				if ( !IsDefined( mapInfo.mapInfo.TITLE ) )
					mapInfo.mapInfo.TITLE = [Web_Misc.UntitledWorkflow]
				end
				
				// start the workflow
				status = .StartWF( \
					prgCtx, \
					mapInfo, \
					mapInfo.mapInfo.TITLE, \
					undefined, \
					undefined, \
					undefined, \
					disciplines, \
					DDMID )
				
				if ( Type( mapInfo.MAPINFO ) == RecArray.RecArrayType )
					mapInfo.MAPINFO = mapInfo.MAPINFO[ 1 ]
				end
				
				if ( status.OK )
					workData.WorkID = status.WorkID
					workData.SubWorkID = status.WorkID
					
					retVal.CustomMsg = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, mapInfo.MAPINFO.EXATTS.CustomMsg, workData )
					retVal.WorkID = status.WorkID
					// OVERRIDE <<
					integer OrignObjID = -1, OrignMapObjID = -1, workID = -1, userID
					if(isFeature( mapInfo.mapInfo.customData.wfinitiation, 'docId' ) )
						OrignObjID = mapInfo.mapInfo.customData.wfinitiation.docId
					end
					OrignMapObjID = mapID
					workID = status.WorkID
					userID = prgCtx.fUserID
					string sqlStr = "insert into [KPO_InitiateWF_Data]( [NodeID], [UserID], [OriginalMapID], [WorkID], [InitiatedDate] ) values( %1, %2, %3, %4, '%5' )"
					sqlStr = str.format( sqlStr, OrignObjID, userID, OrignMapObjID, workID, Date.DateToString(Date.Now(), '%Y-%m-%d %H:%M:%S' ) )
					$SSCommon.Utils.execSQL( prgCtx, this, sqlStr, true )
					// OVERRIDE >>
				else
					retVal = status
				end
			end
			
			return( retVal )
		end
	endscript
		
	script StartWF
		function Assoc StartWF(
			Object		prgCtx,
			Record		mapInfo,
			String		name				= Undefined,
			List		additions			= Undefined,
			Boolean		addEmailAudit		= FALSE,
			String		emailUID			= "",
			string		disciplines			= undefined, \
			integer		DDMID				= undefined)
			
			Assoc			checkVal, data, retVal, workData
			Dynamic			status
			Integer			workID
			Object			obj, session
			Record			mapRec, taskRecord
			String			title
			WAPIMAP			map
			WAPIMAPTASK		task
			WAPIWORK		work
			Boolean			replaceInstructions		 = FALSE
			
			session	= prgCtx.WSession()
			
			//Start Override
			mapInfo = recallMdictData( prgCtx, mapInfo )
			//End Override 
			
			session.fErrorMsg = Undefined
			
			retVal.OK = True
			
			data.OK = True
			data.Name = name
			data.additions = additions
			
			//validate links because it happens that a loop link on one step can crash CS
			checkVal = $WFMain.WAPIPkg.VerifyLinks( mapInfo )
			
			if ( !checkVal.OK )
				
				retVal.OK = checkVal.OK
				retVal.ErrMsg = checkVal.ErrMsg
			end
			
			//validate role IDs since Role IDs can invalid if not using GUI to assign User IDs
			checkVal = $WFMain.WAPIPkg.VerifyRoleID( prgCtx, mapInfo )
			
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
						data = $WFMain.WAPIPkg.CustomStartWF( prgCtx, mapInfo, data.Name, data.Additions )
					end
					
					if ( data.OK && IsDefined( data.Name ) )
						
						// Packages are needed for the call to PrepareMapData because it eventually calls ReplaceVariable
						// and without the packages you cannot replace the variables correctly if you are using
						// replacement variables that are attribute or form data.
						// 
						workData.WorkPackage = mapInfo.WORK_PACKAGES
						
						if ( Type( mapInfo.MAPINFO ) == RecArray.RecArrayType )
							
							mapInfo.MAPINFO[ 1 ].TITLE = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, data.Name, workData )
						
						elseif ( Type( mapInfo.MAPINFO ) == RecArray.RecordType )
							
							mapInfo.MAPINFO.TITLE = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, data.Name, workData )
						end
						
						//mapInfo.MAPINFO.TITLE = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, data.Name, workData )
						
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
									
									dynamic dWorkID = 'null'
									dynamic dSubWorkID = 'null'
									dynamic dSubTaskID = 'null'
									dynamic dStatusID = 'null'
									
									string sqlStr = "insert into KPO_DDM_WWork_Extension( CtrlWorkID, CtrlSubWorkID, CtrlTaskID, WorkID, SubWorkID, TaskID, StatusID, DisciplinesIDS, DDMID, DisciplineID ) " + \
										" values( %1, %2, %3, %4, %5, %6, %7, N'%8', %9, %(10) )"
									
									sqlStr = str.format( sqlStr, workID, workID, 1, dWorkID, dSubWorkID, dSubTaskID, dStatusID, disciplines, ddmID, 'null' )
									assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
									if( res.ok )
										
										title = $WFMain.WAPIPkg.ReplaceVariable( prgCtx, data.Name, workData )
										
										// In UI the title is fetched from mapInfo, so this must also be replaced (e.g. for WorkID)
										if ( Type( mapInfo.MAPINFO ) == RecArray.RecArrayType )
										
											mapInfo.MAPINFO[ 1 ].TITLE = title
										elseif ( Type( mapInfo.MAPINFO ) == RecArray.RecordType )
										
											mapInfo.MAPINFO.TITLE = title
										end
										
										if ( addEmailAudit )
											
											$WFMain.WAPIPkg.AddAuditData( prgCtx, work, workID, workID, 0, emailUID )
										end
										
										status = WAPI.StartWork( work, title )
										
										if ( !IsError( status ) )
											
											retVal.WorkID = workID
											EchoDebug( Str.Format( "mapInfo: %1", mapInfo ) )
											
											// Update Summary Table Here
											retVal = $WFMain.WAPIPkg.SaveWSubWorkTaskSummaryDetails( prgCtx, workID, workID )
											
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
													EchoDebug( Str.Format( "replaceInstructions for map.pPainter: %1", mapRec ) )
													
													// Resolve instructions for all tasks
													
													if ( IsDefined( mapRec ) )
														
														for taskRecord in mapRec.TASKS
															
															task = WAPI.AllocNthMapTask( map, taskRecord.TASKID + 1 )
															
															if ( !IsError( task ) )
																
																EchoDebug(
																	Str.Format(
																		"Instructions before: %1",
																		task.pINSTRUCTIONS ) )
																task.pINSTRUCTIONS = 
																	$WFMain.WAPIPkg.ReplaceVariable( prgCtx, task.pINSTRUCTIONS, workData )
																EchoDebug(
																	Str.Format(
																		"Instructions after: %1",
																		task.pINSTRUCTIONS ) )
																WAPI.FreeMapTask( task )
															end
														end
														
														// Replace existing map (WAPI.SaveMap saves the map with different id, so this cannot be used at this point)
														status = WAPI.ReplaceMap( map )
														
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
										retVal.ErrMsg = "Error saving data to [KPO_DDM_WWork_Extension]"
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
			
			return ( retVal )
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
end
