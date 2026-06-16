package KPOJOC::WFEventScripts

public object AddAliasesForAttachments inherits KPOJOC::WFEventScripts::EventScripts
	public		String	fKPO_AddAliasesForAttachments = 'KPO: Add aliases (shortcuts) for Attachments and Support materials'
	override	Boolean	fEnabled = true
	
	public Script KPO_AddAliasesForAttachments
		function assoc KPO_AddAliasesForAttachments( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			//temporary solution to the "You don't have permissions" error of $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			prgCtx = $sscommon.Utils.getAdminPrgCtx()
			//
			
			Object		dapiCtx	= prgCtx.DSession()
			recarray	array = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			boolean 	attachmentsIsFind = false
			integer 	attachObjID
			Assoc 		res
			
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
			
			Integer mainDocID = work.pCUSTOMDATA.wfinitiation.DocID
			DAPINODE mainDoc = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, mainDocID )
			// get Attachment and support materials folders at the same level
			List resolutionChildren = $SSCOMMON.Utils.GetListSubNodes(prgCtx, mainDoc.pPARENTID)
			Dynamic item
			for item in resolutionChildren
				if item.pSUBTYPE == $TypeFolder
					res = $WFInitiateFromItem.Utils.CreateAlias( prgCtx, item.pID, attacFolderNode )
					if !res.ok
						return assoc{"ok":false, "errMsg":res.errMsg}
					end
				end
			end
			
			return assoc{"ok":true, "errMsg":""}
			
		end
	endscript

end
