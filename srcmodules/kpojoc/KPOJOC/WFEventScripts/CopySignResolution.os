package KPOJOC::WFEventScripts

public object CopySignResolution inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_CopySignResolution = 'KPO: Copy sign resolution to executed'
	override	Boolean	fEnabled = true
	
	public script KPO_CopySignResolution
	
		function assoc KPO_CopySignResolution( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object		dapiCtx	= prgCtx.DSession()
			recarray	array = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )							
			boolean 	attachmentsIsFind = false
			integer 	attachObjID
			
			if !isError( array ) && isDefined( array ) && Length( array ) > 0
				dynamic r
				for r in array
					Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
					if ( IsDefined( dataType ) )
						if( dataType.OSName == 'DAPIAttachments' )
							attachmentsIsFind = true
							attachObjID = r.USERDATA
							break
						end
					end
				end
			end
			DAPINODE	attacFolderNode
			if( attachmentsIsFind )
				attacFolderNode		 = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, attachObjID )
				if ( IsError( attacFolderNode ) ) 
					return assoc{"ok" : false, "apiError": attacFolderNode, "errMsg" : Str.Format( [WFMAIN_ERRMSG.CouldNotFetchWorkflowAttachmentFolderNode1], attachObjID )}
				end
			else
				return assoc{"ok":true, "errMsg":""}
			end
			Assoc ids
			ids.$TypeDocument = true
			ids.$TypeAlias = true
			
			RecArray rawAttachments = DAPI.ListContents( 
				 dapiCtx.fSession,
				 attacFolderNode.pVOLUMEID,
				 attacFolderNode.pID,
				 'WebNodes',
				 $LLIAPI.FormatPkg.GetIDsClause( ids, 'SubType', true ),
				 $PSeeContents )				 
			recarray buf = RecArray.Copy( rawAttachments )
			integer i = 1
			integer mainDocumentID
			for( i = 1; i<=Length( buf ); i+=1 )
				
				dynamic attachment = buf[i]
				integer attachmentSubType = attachment.SubType
				integer attachOriginalID = attachment.OriginDataID
				if( attachmentSubType == $TypeAlias )
					//main node 
					mainDocumentID = attachOriginalID
				end
			end	 
			if( isDefined( mainDocumentID ) && mainDocumentID > 0 ) 
				// copy to executed resolutions folder
				DAPINODE mainNode = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, mainDocumentID )
				if ( IsError( mainNode ) ) 
					return assoc{"ok" : false, "apiError": mainNode, "errMsg" : Str.Format( [WFMAIN_ERRMSG.CouldNotFetchWorkflowAttachmentFolderNode1], mainDocumentID )}
				end
				
				assoc copyRes = $KPOJOC.ResolutionsUtils.copyToExecuted( prgCtx, mainNode )
				DAPINODE exResolutionNode
				if( copyRes.ok )
					echo( "nodes has been copied." )
					// move attachments and materials to executed
					exResolutionNode = copyRes.node
					$KPOJOC.ResolutionsUtils.moveFromDraftToExecuted( prgCtx, mainNode, exResolutionNode )
				end
			end
			return assoc{"ok":true, "errMsg":""}
		end
	endscript
end
