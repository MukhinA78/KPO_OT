package KPOMARKETING::EventScripts

public Object UpdateWfAttachFolderWorldPerm inherits KPOMARKETING::GeneralCallback
	
	public		String	fKPO_UpdateWfAttachFolderWorldPerm = 'KPO: Marketing: Update wf attachment folders world permissions'
	
	override	Boolean	fEnabled = true
	
	public script KPO_UpdateWfAttachFolderWorldPerm
	
		function assoc KPO_UpdateWfAttachFolderWorldPermExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Assoc		res, attachments
			Object		llNode = $LLIAPI.LLNodeSubsystem.GetItem( $TypeFolder )
			Object		llNodeDoc = $LLIAPI.LLNodeSubsystem.GetItem( $TypeDocument )
			Integer		permType	= DAPI.PERMTYPE_WORLD
			Integer		rightId		= 0
			Dynamic		attachment
			DAPINODE	attachmentsNode
			string		errorMessage
			Object		pkgType = $WFMain.WFPackageSubsystem.GetItemByName( 'DAPIAttachments' )
			Boolean		flagRestore
			
			res = $KPOMARKETING.WorkUtils.GetNodeAttachments(prgCtx, work, workId, pkgType)
			
			if(!res.ok)
				$KPOMARKETING.LOG( Str.Format("UpdateWfAttachFolderWorldPerm failed: %1", res.errMsg))	
				return res
			end
			
			attachmentsNode = res.value
			
			if ( !IsDefined( attachmentsNode ) )
				
				errorMessage = str.Format([KPOMARKETING.CantGetWfAttachments], workID)
				$KPOMARKETING.LOG( Str.Format("UpdateWfAttachFolderWorldPerm failed: %1", errorMessage))
				return $KPOMARKETING.ERR(errorMessage)
			end
			
			attachments = pkgType.GetAllWorkflowAttachments( prgCtx, attachmentsNode )
			
			if( IsDefined(attachments) && Length(attachments) > 0)
				
				for attachment in attachments
					
					if ( attachment.pSUBTYPE == $TypeFolder \ 
							&&  attachment.pWORLDPERM != attachmentsNode.pWORLDPERM )
						
						// We need to make sure that the world access is restored on the new node before setting it
						res = $LLIApi.NodeUtil.WorldPermIsEnabled( prgCtx.DSession(), attachment )
						
						if(!res.ok)
							errorMessage = str.Format([KPOMARKETING.CantGetWorldPerm], attachment.pNAME, res.errMsg)
							$KPOMARKETING.LOG( Str.Format("UpdateWfAttachFolderWorldPerm failed: %1", errorMessage))
							return res
						end
						
						flagRestore = res.IsEnabled
						
						if ( flagRestore)
							res = llNode.NodeRightUpdate(attachment, \
													permType, \
													rightId, \
													attachmentsNode.pWORLDPERM \
													)
						else
						
							res = llNode.NodeRightRestore(attachment, \
													permType, \
													attachmentsNode.pWORLDPERM, \
													rightId )
						end
						
						if(!res.ok)
						
							errorMessage = str.Format("%4 for wf attachment folder '%1' not completed. ErrMsg: %2, ApiError: %3.", \
														attachment.pNAME, res.errMsg, res.apiError, flagRestore ? "NodeRightUpdate":"NodeRightRestore")
							$KPOMARKETING.LOG( Str.Format("UpdateWfAttachFolderWorldPerm failed: %1", errorMessage))
							return res
						end
						
						attachment.pWorldPerm = attachmentsNode.pWorldPerm
						res = llNode.NodeUpdate( attachment )
						
						if(!res.ok)
							
							errorMessage = str.Format("NodeUpdate for wf attachment folder '%1' not completed. ErrMsg: %2, ApiError: %3.", \
															attachment.pNAME, res.errMsg, res.apiError)
							$KPOMARKETING.LOG( Str.Format("UpdateWfAttachFolderWorldPerm failed: %1", errorMessage))
							return res
						end
					end	
					
					if ( attachment.pSUBTYPE == $TypeDocument \ 
							&&  attachment.pWORLDPERM != attachmentsNode.pWORLDPERM )
						
						// We need to make sure that the world access is restored on the new node before setting it
						res = $LLIApi.NodeUtil.WorldPermIsEnabled( prgCtx.DSession(), attachment )
						
						if(!res.ok)
							errorMessage = str.Format([KPOMARKETING.CantGetWorldPerm], attachment.pNAME, res.errMsg)
							$KPOMARKETING.LOG( Str.Format("UpdateWfAttachDocumentWorldPerm failed: %1", errorMessage))
							return res
						end
						
						flagRestore = res.IsEnabled
						
						if ( flagRestore)
							res = llNodeDoc.NodeRightUpdate(attachment, \
													permType, \
													rightId, \
													attachmentsNode.pWORLDPERM \
													)
						else
							
							res = llNodeDoc.NodeRightRestore(attachment, \
													permType, \
													attachmentsNode.pWORLDPERM, \
													rightId )
						end
						
						if(!res.ok)
							
							errorMessage = str.Format("%4 for wf attachment document '%1' not completed. ErrMsg: %2, ApiError: %3.", \
													   attachment.pNAME, res.errMsg, res.apiError, flagRestore ? "NodeRightUpdate":"NodeRightRestore")
							$KPOMARKETING.LOG( Str.Format("UpdateWfAttachDocumentWorldPerm failed: %1", errorMessage))
							return res
						end
						
						attachment.pWorldPerm = attachmentsNode.pWorldPerm
						res = llNodeDoc.NodeUpdate( attachment )
						
						if(!res.ok)
							
							errorMessage = str.Format("NodeUpdate for wf attachment document '%1' not completed. ErrMsg: %2, ApiError: %3.", \
														attachment.pNAME, res.errMsg, res.apiError)
							$KPOMARKETING.LOG( Str.Format("UpdateWfAttachDocumentWorldPerm failed: %1", errorMessage))
							return res
						end
					end
				end
			end
	 		return $KPOMARKETING.OK()
		end
	endscript
end
