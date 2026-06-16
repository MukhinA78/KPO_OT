package KPOINTEGRATIONS::Utils

public object EmocUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	public 		String	fLogFile = "C:\OPENTEXT\logs\agents\kpointegrations_emocsinchronisation_agent.txt"
	script runSynchronizationAgent
		function Assoc runSynchronizationAgent( object prgCtx = undefined )
			String logFile = .fLogFile
			integer logLevel = 0
			$SSCOMMON.Utils.AgentLog("agent started ===>", logFile, 1)
			if( !isDefined( prgCtx ) )
				prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			end
			Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EmocSynchronizationAgentSettings' )
			
			if!( IsDefined( settings ) && isNotError( settings ) )
				$SSCOMMON.Utils.AgentLog(" Error incorrect settings 1", logFile, 1)
				return Assoc{"ok":false}
			end
			
			if( isFeature( settings, 'detailedLogging') && settings.detailedLogging )
				logLevel = 1
			end
			
			if!(	isFeature( settings, 'tableName') \
					&& isFeature( settings, 'locationColumn' ) \
					&& isFeature( settings, 'completeNumberColumn') \
					&& settings.locationColumn \
					&& settings.completeNumberColumn \
					&& settings.tableName )
				$SSCOMMON.Utils.AgentLog(" Error incorrect settings 2", logFile, logLevel)
				return Assoc{"ok":false}
			end
			
			if!(	isFeature( settings, 'emocTemplateFolderID') \
					&& isFeature( settings, 'emocTemplateFolderID' ) \ 
					&& isFeature( settings, 'emocTemplateFolderID') \
					&& settings.emocTemplateFolderID )
				$SSCOMMON.Utils.AgentLog(" Error incorrect settings 3", logFile, logLevel)
				return Assoc{"ok":false}
			end
			
			if!(	isFeature( settings, 'emocLinkedDocumentsFolderID') \
					&& isFeature( settings, 'emocLinkedDocumentsFolderID' ) \ 
					&& isFeature( settings, 'emocLinkedDocumentsFolderID') \
					&& settings.emocLinkedDocumentsFolderID )
				$SSCOMMON.Utils.AgentLog(" Error incorrect settings 4", logFile, logLevel)
				return Assoc{"ok":false}
			end
			
			if( Type( settings.emocTemplateFolderID ) == StringType )
				settings.emocTemplateFolderID = Str.StringToValue( settings.emocTemplateFolderID )
			end
			if( Type( settings.emocLinkedDocumentsFolderID ) == StringType )
				settings.emocLinkedDocumentsFolderID = Str.StringToValue( settings.emocLinkedDocumentsFolderID )
			end
			
			string sqlStr = str.format( "select [%1], [%2] from %3", settings.locationColumn, settings.completeNumberColumn, settings.tableName )
			Assoc	res	=	$SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			
			if!( res.ok && Length( res.data ) > 0 )
				$SSCOMMON.Utils.AgentLog(" Error execute SQL: " + sqlStr, logFile, logLevel)
				return Assoc{"ok":false}
			end
			
			Dynamic item 
			for item in res.data
				//check location ( already created )
				//$SSCOMMON.Utils.AgentLog(" current location: " + item.( settings.locationColumn ), logFile, logLevel)
				Assoc check = checkExistLocation( prgCtx, item, settings )
				if( !check.ok )
					// create location
					$SSCOMMON.Utils.AgentLog(" Try create new location: " + item.( settings.locationColumn ), logFile, logLevel)
					//check = createLocation( prgCtx, item, settings, recycleBinVolume )
					check = createLocation( prgCtx, item, settings )
					if( check.ok )
						CopyPermissions( prgCtx, check.node.pID, settings.emocTemplateFolderID )
					end
					$SSCOMMON.Utils.AgentLog(" Location: " + item.( settings.locationColumn ) + " was successuly created.", logFile, logLevel)
				end
				DAPINODE locationNode
				if( check.ok )
					locationNode = check.node
				else
					continue
				end
				//check location ( already created )
				//$SSCOMMON.Utils.AgentLog(" Try create completeNumber: " + item.( settings.completeNumberColumn ), logFile, logLevel)
				Boolean		checkExistComleteNumber = checkExistNodeComleteNumber( prgCtx, locationNode.pID, item.( settings.completeNumberColumn ) )
				if( !checkExistComleteNumber )
					DAPINODE	templateNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, settings.emocTemplateFolderID )
					DAPINode 	cNode = DAPI.CopyNode( templateNode, locationNode, DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV | DAPI.COPY_SRC_PERMS, item.( settings.completeNumberColumn ) )
					if ( IsError( cNode ) )
						$SSCOMMON.Utils.AgentLog("Error: " + Str.Format( [LLAPI_LLNodeErr.ErrorCopying1To2], templateNode, templateNode.pName ), logFile, logLevel)
					else
						if( isNotError( cNode ) )
							nodeRename( prgCtx, cNode, item.( settings.completeNumberColumn ) )
						end
						$SSCOMMON.Utils.AgentLog(" completeNumber: " + item.( settings.completeNumberColumn ) + " successfuly created", logFile, logLevel)
					end
				else
					//$SSCOMMON.Utils.AgentLog(" completeNumber: " + item.( settings.completeNumberColumn ) + " already exist", logFile, logLevel)
				end
				
			end
			$SSCOMMON.Utils.AgentLog("===> agent finished", logFile, 1)
			return Assoc{"ok":true}
		end
		
		function Assoc CopyPermissions( object prgCtx, Integer nodeID, Integer inheritNodeID )
	
			Assoc result = Assoc.CreateAssoc();
			
			Dynamic node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
			Dynamic	node1 = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, inheritNodeID )
					
			Dynamic	status, llnode, llnode1, webNode, webNode1, dapiCtx, checkVal
			Integer i
			
			if( IsNotError( node ) && IsNotError( node1 ) )
				
				checkVal = $LLIApi.NodeUtil.FindDapiCtx( node )
				if ( checkVal.OK == TRUE )		
					dapiCtx = checkVal.DapiCtx
					webNode = $WebNode.WebNodes.GetItem( node.pSubType )
					webNode1 = $WebNode.WebNodes.GetItem( node1.pSubType )
					if( IsNotError( webNode ) && IsNotError( webNode1 ) )
						llnode = webNode.LLNode();
						llnode1 = webNode1.LLNode();
						if( IsNotError( llnode ) && IsNotError( llnode1 ) )
							result = $LLIApi.NodeUtil.WorldPermIsEnabled( prgCtx, node1 )
							if ( result.IsEnabled )
								$LLIApi.NodeUtil.WorldPermEnable( dapiCtx, node )
							else
								$LLIApi.NodeUtil.WorldPermDisable( dapiCtx, node )
							end
							
							status = llNode1.NodeRightsGet( node1 ) 
							if( status.ok )
								// update and delete rights destination if required
								Assoc rsettings = Assoc.CreateAssoc()
								rsettings.ClearACLs = TRUE
								
								for ( i = 1; i <= Length( status.Rights ); i += 1 )
									if !IsFeature( status.Rights[i], 'Type' ) 
										status.Rights[i].Type = $LLIApi.UpdateRightAddReplace
									end
								end
								
								$Doctemplates.CopyUtil.AddAssignedAccessCopy( prgCtx, node1, node, true, status.Rights, true )
								$Doctemplates.CopyUtil.CopyOwnerAccess( prgCtx, node1, node )
								
								status = llNode.NodeRightsUpdate( node, status.Rights, rsettings )
							end
							result = status
						else
							result = Assoc{ "ok":false, "errMsg":"Can't get ll nodes."}
						end
					else
						result = Assoc{ "ok":false, "errMsg":"Can't get web nodes."}
					end
				else
					result = Assoc{ "ok":false, "errMsg":"Can't get dapiCtx"}
				end		
			else
				result = Assoc{ "ok":false, "errMsg":"Can't get nodes."}
			end
			
			return result
		end
		
		function boolean checkExistNodeComleteNumber( Object prgCtx, integer parentId, string completeNumber )
		
			string sqlStr = str.format( "select * from DTree where ParentID = %1 and Name=N'%2'", 
										parentId, 
										completeNumber )
			Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( res.ok && Length( res.data ) > 0 )
				return true
			end 
			return false
		end
		
		function Assoc nodeRename( Object prgCtx, DAPINODE node, string nodeName )
			
			Object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			Assoc nodeRetInfo = $LLIAPI.LanguagePkg.GetMultilingualNames( prgCtx, node.pID )
			Assoc multilingualName = $LLIAPI.LanguagePkg.GetMultilingualNamesWithCoreValue( prgCtx, node.pID )
			Assoc checkVal
			if ( nodeRetInfo.ok == true && multilingualName.ok == true && Length( Assoc.Keys( multilingualName.names ) ) > 0 )
				Assoc newNames
				Dynamic l
				for l in Assoc.Keys( multilingualName.names )
					newNames.( l ) = nodeName
				end
				checkVal = llnode.NodeRename( node, newNames )
			else
				checkVal = llnode.NodeRename( node, nodeName )
			end
			return 	checkVal
		end
		
		function Assoc createLocation( Object prgCtx, Dynamic item, Assoc settings )
		
			DAPINODE newNode
			Object	llnode = $LLIApi.LLNodeSubsystem.GetItem( 0 )
			Assoc	res, allocInfo = Assoc.CreateAssoc()
			
			if( Type( settings.emocTemplateFolderID ) == StringType )
				settings.emocTemplateFolderID = Str.StringToValue( settings.emocTemplateFolderID )
			end
			if( Type( settings.emocLinkedDocumentsFolderID ) == StringType )
				settings.emocLinkedDocumentsFolderID = Str.StringToValue( settings.emocLinkedDocumentsFolderID )
			end
			
			DAPINODE	templateNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, settings.emocTemplateFolderID )
			if!( isDefined( templateNode) && IsNotError( templateNode ) )
				return Assoc{"ok":false, "errMsg": str.format( "Can't get node by ID=", settings.emocTemplateFolderID ) }
			end
			
			DAPINODE	parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, settings.emocLinkedDocumentsFolderID )
			if!( isDefined( parentNode ) && IsNotError( parentNode ) )
				return Assoc{"ok":false, "errMsg": str.format( "Can't get node by ID=", settings.emocLinkedDocumentsFolderID ) }
			end
			String nodeName = item.( settings.locationColumn )
			res = llnode.NodeAlloc( parentNode, nodeName, allocInfo, undefined )
			if (res.ok)
				newNode = res.node
			else
				return Assoc{"ok":false, "errMsg": Str.String(res.errMsg) }
			end
			Assoc createInfo = Assoc{"InheritNode": templateNode }
			res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
			if (!res.ok)
				return Assoc{"ok":false, "errMsg": Str.String(res.errMsg) }
			end
			return Assoc{ "ok":true, "node": res.node }
		end
		
		/*
		function Assoc checkExistLocation( Object prgCtx, Dynamic item, Assoc settings, integer recycleBinVolume )
		
			string sql = str.format( "select * from DTree where ParentID = %1 and OwnerID != %2 and OwnerID != -%2 and Name=N'%3'", settings.emocLinkedDocumentsFolderID, recycleBinVolume, item.( settings.locationColumn ) )
			Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sql )		
			DAPINODE node
			if( res.ok && Length( res.data ) > 0 )
				node = DAPI.GetNodeByID( prgCtx.DSession().fSession, res.data[1].DataID )
			end 
			return Assoc{ "ok":( res.ok && Length( res.data ) > 0 ), "node":node }
		end
		*/
		function Assoc checkExistLocation( Object prgCtx, Dynamic item, Assoc settings )
		
			string sqlStr = str.format( "select * from DTree where ParentID = %1 and Name=N'%2'", settings.emocLinkedDocumentsFolderID, item.( settings.locationColumn ) )
			Assoc res	= $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			DAPINODE node
			if( res.ok && Length( res.data ) > 0 )
				node = DAPI.GetNodeByID( prgCtx.DSession().fSession, res.data[1].DataID )
			end 
			return Assoc{ "ok":( res.ok && Length( res.data ) > 0 ), "node":node }
		end
	endscript
end