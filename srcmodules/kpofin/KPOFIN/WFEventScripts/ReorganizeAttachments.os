package KPOFIN::WFEventScripts

public object ReorganizeAttachments inherits KPOFIN::WFEventScripts::EventScripts
	public		String	fKPO_ReorganizeAttachments = 'KPO FIN: Set parent folder like attachment'
	override	Boolean	fEnabled = true
	
	public script KPO_ReorganizeAttachments
	
		function assoc KPO_ReorganizeAttachments( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			prgCtx = $sscommon.Utils.getAdminPrgCtx()
			Object		wapiCtx = prgCtx.WSession()
			//Object		dapiCtx	= prgCtx.DSession()
			
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
									WorkID, \
									SubWorkID, \
									TaskID )
			if IsError(taskInfo)
				return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
			end
			Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
			if IsError(taskInfo)
				return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
			end
			
			recarray	workPackages = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			dynamic r
			if !isError( workPackages ) && isDefined( workPackages ) && Length( workPackages ) > 0
				for r in workPackages
					Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
					if ( IsDefined( dataType ) )
						if( dataType.OSName == 'DAPIAttachments' )
							assoc children
							dynamic attachFolder = DAPI.GetNodeByID( prgCtx.DSession().fSession, r.USERDATA )
							if( isError( attachFolder ) )
								return assoc{"ok":false, "errMsg" : Error.ErrorToString( attachFolder ) }
							end
							dataType.GetAttachmentIDs( prgCtx, attachFolder, children )
							dynamic mLink
							if( length( Assoc.Keys( children ) ) > 0 )
								
								integer linkID = children.( Assoc.Keys( children )[ 1 ] ).DataID
								mLink = DAPI.GetNodeByID( prgCtx.DSession().fSession, linkID )
								if( isError( mLink ) )
									return assoc{"ok":false, "errMsg" : Error.ErrorToString( mLink ) }
								end
								dynamic mDoc = DAPI.GetNodeByID( prgCtx.DSession().fSession, mainDocID )
								if( isError( mDoc ) )
									return assoc{"ok":false, "errMsg" : Error.ErrorToString( mDoc ) }
								end
								dynamic mCompaund = DAPI.GetNodeByID( prgCtx.DSession().fSession, mDoc.pParentID )
								if( isError( mCompaund ) )
									return assoc{"ok":false, "errMsg" : Error.ErrorToString( mCompaund ) }
								end
								//Create link to Parent
								object llnode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeAlias )
								assoc res = llnode.NodeAlloc( mCompaund, mCompaund.pName )
								if( !res.ok )
									return assoc{"ok":false, "errMsg" : res.errMsg }
								end
								dapinode attachchedCompaunLink = res.node
								assoc createNodeInfo
								createNodeInfo = assoc{ "InheritNode": attachFolder, "SourceNode" : mCompaund }
								
								res = llnode.NodeCreate( attachchedCompaunLink, attachFolder, createNodeInfo )
								if ( !res.ok )
									return assoc{"ok":false, "errMsg" : res.errMsg }
								end
							else
								return assoc{ "ok" : true, "errMsg" : Undefined }
							end
							//clear permissions
							deleteUserRights( prgCtx, mLink.pID )
							break
						end
					end
				end
			end
			
			return assoc{ "ok" : true, "errMsg" : Undefined }
		end
		
		function void deleteUserRights( object prgCtx, integer nodeID )
			
			DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
			if( isError( node ) )
				return
			end
			Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			llnode.NodeRightRemove( node, DAPI.PERMTYPE_USER )
			llnode.NodeRightRemove( node, DAPI.PERMTYPE_GROUP )
			llnode.NodeRightRemove( node, DAPI.PERMTYPE_WORLD )
		end
	endscript
end