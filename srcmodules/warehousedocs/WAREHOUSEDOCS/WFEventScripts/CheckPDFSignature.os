package WAREHOUSEDOCS::WFEventScripts

public Object CheckPDFSignature inherits WAREHOUSEDOCS::WFEventScripts::EventScripts
	
	public		String	fKPO_CheckPDFSignature = 'KPO : WAREHOUSE : MRR : Check PDF Signature'
	override	Boolean	fEnabled = true
	
	public Script KPO_CheckPDFSignature
		
		function assoc KPO_CheckPDFSignature( \ 
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object		wapiCtx = prgCtx.WSession()
			String		nameDocID = "DocID", nameSigner = "SubWorkTask_PerformerID"
			Dynamic		DocID, Signer, res
			List		eList
			
			Dynamic dispositionData = $WFMain.WAPIPkg.GetDispositionData( prgCtx,	workID,	TaskID )
			
			if dispositionData[1].VALUE == 'Reject'
				return assoc{ "ok" : true}
			end	
			
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								workID, \
								subWorkID, \
								taskID )
			//get wf attributes
			res = $KPOMARKETING.WorkUtils.GetWfAttrValueByName( prgCtx, work, workID, nameDocID )
			if !res.ok
				return res
			end
			DocID = res.value
			
			
			if isFeature( currentTaskInfo[1], nameSigner ) && isDefined( currentTaskInfo[1].( nameSigner ) )

				Signer = currentTaskInfo[1].( nameSigner )
			else
				return assoc{ "ok" : false, "errMsg" : [WAREHOUSEDOCS_ERRMSG.CouldNotGetCurrentUserInfo] }
			end

			
			res = UAPI.GetUserByID( prgCtx.uSession().fSession , Signer )
			if( !isError( res ) && length( res ) > 0 )
				eList = List.SetAdd( eList, res[ 1 ].MailAddress )
			end
			
			//check pdf signature
			res = $Warehousedocs.UtilsNew.checkPDFSignatures( prgCtx, eList, DocID )
			if !res.ok
				return res
			end
			
			return assoc{"ok":true}
			
		end
		
	endscript

end
