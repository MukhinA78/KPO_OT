package KPOMARKETING::PatchedObjects::WEBWORK

public Object WFMap inherits WEBWORK::WorkNode::WorkStreamNode::WFMap

	override Script Action-Initiate
		
		function void Initiate(\
			Dynamic		parm )
					
			Assoc		confirmData
			Assoc		status
			Assoc		taskInfo
			Assoc		tmpData
			Boolean		displayPrompt
			Boolean		authenticate
			DAPINODE	node
			DAPINODE	WRNode
			DAPIVERSION	version
			Dynamic		statusSettings
			Integer		origID
			Integer		verIndex
			Integer		WRIDInt
			List		param
			Object		obj
			Record		mapInfo
			String		nextURL
			String		WRIDStr
					
			Boolean		ok = True
			Integer		index = 1
			Integer		verNum = -1
			Integer		pSignature = $WFPSignature
			Object		prgCtx = parm.prgCtx				//	Program context.
			Object		dbConnect = parm.prgCtx.fDBConnect	//	CAPI session.
			Object		dSession = prgCtx.DSession()		//	DAPI session
			Dynamic		request = parm.request				//	Request object.
			Dynamic		response = parm.response			//	Response object.
				
			Boolean		attachmentsView = FALSE
			Boolean		initiateInSmartView = False
			Boolean		locationSet = FALSE
			String		url	= request.SCRIPT_NAME
			String		smartViewUrl = "/app/draftprocesses/%1?reload_classic_ui=true"
		
				
			//	Set the error prefix.
			response.error.prefix = [WebWork_ErrMsg.ErrorInitiatingMap]
					
			node = request.Node
					
			if ( node.pVersionNum > 0 )
		
				// Get the version of the map to initiate
						
				if ( RecArray.IsColumn( request, 'Version' ) )
				
					if( IsDefined( request.Version ) )
							
						verNum = Str.StringToInteger( request.Version )
								
					end		
							
					//Ensure that verNum is properly defined (might occur if Str.StringToInteger() returns Undefined)
		
					if( IsUndefined( verNum ) )
							
						verNum = node.pVersionNum
							
					end								
						
					version = DAPI.GetVersion( node, verNum )
				
				end
							
				if ( ._IsNotError( dbConnect, version, response.error, [WFMain_ErrMsg.CouldNotRetrieveSpecifiedVersionFromMap] ) )
		
					mapInfo = $WFMain.WFMapPkg.LoadMap( prgCtx, { node, version } )
							
					if ( IsDefined( mapInfo ) )
		
						// Set the appropriate dirty flag
		
						if ( RecArray.IsColumn( request, 'MapDirty' ) )
							request.NextURL = $WebWFP.WFPkg.SetURLDirtyFlag( request.NextUrl, Str.StringToValue( request.MapDirty ) )
		
		
		
		
						end
								
						response.data.mapName = mapInfo.mapInfo.TITLE
								
						displayPrompt = ( mapInfo.Tasks[ 1 ].UserData.Display ) || ( mapInfo.MapInfo.Prompt ) || ( mapInfo.Tasks[ 1 ].EXATTS.SetDueDate )
		
		
						authenticate = ( mapInfo.Tasks[ 1 ].EXATTS.Signature & pSignature ) == pSignature
								
						if ( IsFeature( mapInfo.Tasks[ 1 ].EXATTS, 'InitiateInSmartView' ) )
		
							initiateInSmartView = mapInfo.Tasks[ 1 ].EXATTS.InitiateInSmartView
						else
		
		
							initiateInSmartView = False
		
						end
							
						if ( displayPrompt || authenticate )
		
							if ( !RecArray.IsColumn( request, 'NoCopy' ) )
				
								// Make a copy of the map to use so that we don't
								// mess up the original
										
								origID = node.pID
									
								tmpData = $WFMain.WFMapPkg.SetMapTempStorage( \
											prgCtx, \
											node, \
											0, \
											Undefined, \
											mapInfo, \
											True )
																		
								if ( tmpData.OK )
		
									mapInfo = tmpData.MapInfo
										
									if ( initiateInSmartView )
		
										// workflow is configured to be started in smart view
										// redirect to draftprocesses perspective with the just created temp map id
										smartViewUrl = Str.Format( smartViewUrl, tmpData.MapHolder.pID )
		
										// TL MODIFICATIONS START
										if ( IsDefined(request.Node) && IsDefined(request.Node.pID) )
											$KPOMARKETING.WorkUtils.RecreateDraftCache( request.Node.pID, tmpData.MapHolder.pID )
										end
										// TL MODIFICATIONS END
		
										if ( IsFeature( mapInfo.Tasks[ 1 ].EXATTS, 'SmartViewAttachmentsView' ) &&
												IsDefined( mapInfo.Tasks[ 1 ].EXATTS.SmartViewAttachmentsView ) )
		
											attachmentsView = mapInfo.Tasks[ 1 ].EXATTS.SmartViewAttachmentsView
														 
											smartViewUrl +=  Str.Format( "&attachmentsview=%1", ( attachmentsView ? 1 : 0 ) ) 
		
		
		
										end
												
										if ( IsFeature( request, 'nextURL' ) && IsDefined( request.nextURL ) )
		
											smartViewUrl = 
												smartViewUrl + "&nexturl=" + Web.EncodeForURL( request.nextURL )
		
										end
		
										url += smartViewUrl
										response.Location = url
		
										return
		
									end
												
									request.ObjID = tmpData.MapHolder.pID
											
									if ( IsFeature( request, 'version' ) )
		
										request.version = Undefined
		
									end
																	
									// Change the QUERY_STRING and LLPARAMS_LIST so any sub pages trying to get 
									// their URLs from here will reference the new node ID
										
									request.QUERY_STRING = Str.Replace( \
															request.QUERY_STRING, \
															Str.String( origID ), \
															Str.String( request.ObjID ) )
											
									for param in request.LLPARAMS_LIST
		
										if ( Str.Upper( param[ 1 ] ) == 'OBJID' )
		
											param[ 2 ] = Str.String( request.ObjID )
													
											request.LLPARAMS_LIST[ index ] = param
		
										end
												
										if ( Str.Upper( param[ 1 ] ) == 'VERSION' )
		
											verIndex = index
		
										end
												
										index += 1
		
									end
											
									if ( verIndex > 0 )
		
										Dynamic		tmp
												
												
										tmp = Str.Format( '&%1=%2', \
												request.LLPARAMS_LIST[ verIndex ][ 1 ], \
												request.LLPARAMS_LIST[ verIndex ][ 2 ] )
																
										request.QUERY_STRING = Str.Replace( \
																request.QUERY_STRING, \
																tmp, \
																'' )
												
										tmp = request.LLPARAMS_LIST[ verIndex ]
												
										request.LLPARAMS_LIST = List.SetRemove( request.LLPARAMS_LIST, tmp )
		
									end
											
									// Now we modify the QUERY_STRING and LLPARAMS_LIST to add a noCopy parameter
									// so that anyplace that does an ArgsToURL will get it.  This is not a nice
									// thing to do, but the performance gain makes it worth it.
				
									if ( RecArray.IsColumn( request, 'LLPARAMS_LIST' ) )
		
										request.LLPARAMS_LIST = { @request.LLPARAMS_LIST, { 'noCopy', '1' } }
									end
		
		
									request.QUERY_STRING = request.QUERY_STRING + '&noCopy=1'
								else
		
		
									ok = False
											
									response.error.message = tmpData.ErrMsg
								end
		
		
							end
												
							if ( ok )
		
								if ( displayPrompt )
		
									obj = $WebWork.WFTaskSubsystem.GetItemByName( 'Start' )
											
									if ( IsDefined( obj ) )
		
										status = obj.GetTaskEditData( prgCtx, mapInfo.Tasks[ 1 ], request, mapInfo )
												
										if ( ._IsNotError( dbConnect, status, response.error, status.ErrMsg ) )
		
											if ( IsDefined( status.RHandler ) )
		
												response.Location = status.RHandler
											else
		
		
												response.Data = status.Data
												
												if ( IsDefined( status.CookieData ) )
		
													response.Headers = status.CookieData
												end
											end
										end
									end
								else
		
		
		
		
		
		
									// prompt for user authentication and go directly to initdone
											
									response.data.ModuleName = "webwork"
									response.data.HTMLFile = "initconfirm.html"		
											
									._BrowseGUIComponents( prgCtx, request, response )							
															
								end
		
							end					
												
							// Use new HTML infrastructure
							response.webScript = .Module( 'webwork' ).HTMLPrefix() + "initheader.html"
						else
		
		
							// If this is the type of map that doesn't
							// even get a name from the user...
									
							status = $WebWork.WFPkg.StartWorkflow( prgCtx, mapInfo, node.pID )
												
							if ( status.OK )
										
								statusSettings = $WebLL.UserSettingsSubsystem.GetItem( 'Workflow' ).SettingsGet( prgCtx )
															
								if ( statusSettings.ok && ( IsFeature( statusSettings, "Settings" ) ) && 
										( IsDefined ( statusSettings.Settings ) ) && 
										( IsFeature( statusSettings.Settings, "TaskAutoDisplay" ) ) && 
										( IsDefined ( statusSettings.Settings.TaskAutoDisplay ) ) && statusSettings.Settings.TaskAutoDisplay )
		
									taskInfo.Work_WorkID = status.WorkID
									response.Location = $WebWork.WFPkg.GetNextTask(
															prgCtx,
															Assoc.ToRecord( taskInfo ),
															request )
									locationSet = TRUE
		
								end
		
								// Code for WebReport "On Initiate show" message option, if none of Start Step On Initiate options are selected.
		
								if ( ( IsFeature( mapInfo.MAPINFO.EXATTS, "WebReport" ) ) &&
										( IsDefined ( mapInfo.MAPINFO.EXATTS.WebReport ) ) &&
										( Assoc.IsKey( mapInfo.MAPINFO.EXATTS.WebReport, "WR_ID" ) ) &&
										( IsDefined ( mapInfo.MAPINFO.EXATTS.WebReport.WR_ID ) ) &&
										( mapInfo.MAPINFO.EXATTS.WebReport.WR_ID != '' ) )
		
									WRIDStr = mapInfo.MAPINFO.EXATTS.WebReport.WR_ID
		
									WRIDInt = Str.StringToInteger( WRIDStr )
		
									if ( IsDefined( WRIDInt ) )
		
										node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, WRIDInt )
		
										if ( Type( node ) == DAPI.DapiNodeType )
		
											response.Location =  Str.Format( '%1?func=ll&objId=%2&objAction=RunReport&WorkId=%3&nexturl=%4',
		
																	request.SCRIPT_NAME,
																	WRIDStr,
																	status.WorkId,
																	Web.Escape( request.nexturl ) )
		
											locationSet = TRUE
		
										end
		
									end
		
								end
		
								if ( locationSet != TRUE )
		
									if( IsFeature( request, "NextURL" ) && IsDefined( request.NextURL ) )
									
										nextURL = request.NextURL
									
									elseif( IsFeature( request, "HTTP_HOST" ) && IsDefined( request.HTTP_HOST ) && IsFeature( request, "SCRIPT_NAME" ) && IsDefined( request.SCRIPT_NAME ) )
								
										nextURL = $WebDsp.RequestHandlerUtils.ServiceString( request ) + "://" + request.HTTP_HOST + request.SCRIPT_NAME
		
										
									else
									
										nextURL = ""
									
									end
											
									if ( IsDefined( status.CustomMsg ) )
											
										response.Location = Str.Format( "%1?func=work.mapinit&custommsg=%2&maptitle=%3&nexturl=%4", request.SCRIPT_NAME, Web.escape( status.CustomMsg ),  Web.escape( mapInfo.mapInfo.TITLE ), Web.escape( nextURL ) )	
										
									else
										
										response.Location = Str.Format( "%1?func=work.mapinit&maptitle=%2&nexturl=%3", request.SCRIPT_NAME, Web.escape( mapInfo.mapInfo.TITLE ), Web.escape( nextURL ) )	
									
									end															
		
								end
											
							else
		
		
		
		
		
		
		
		
		
		
								if ( IsDefined( status.ErrMsg ) )
									response.error.message = Str.Format( [WebWork_ErrMsg.CouldNotStartWorkflow1], \
		
																status.ErrMsg )
		
								elseif ( IsDefined( prgCtx.WSession().fErrorMsg ) )
									response.error.message = Str.Format( [WebWork_ErrMsg.CouldNotStartWorkflow1], \
		
																prgCtx.WSession().fErrorMsg )
								else
		
		
									response.error.message = [Web_ErrMsg2.CouldNotStartwf]
								end
							end
									
						end
					else
		
		
		
		
						response.error.message = [WebWork_ErrMsg.CouldNotLoadmap]
					end
				end
			else
		
		
		
		
				response.error.message = [WebWork_ErrMsg.WorkflowMapHasNoVersions]
			end
					
		end
	endscript


	override function Void __Init()
	
		//	Is this web node enabled?	
		if ._Enabled()
			
			//TL to avoid double registration
			if ! $WebNode.WebNodes.IsRegisteredItem( .fSubType )
				
				Object  obj = OS.NewTemp( this )
		
				//	Create a cached filename assoc
				obj.fCacheHTML = Assoc.CreateAssoc()
		
				//	Register.
				$WebNode.WebNodes.RegisterItem( obj, .fSubtype )
		
				//	Call any subclass stuff
				obj._SubclassInit()
			end
		end
	end
	
end
