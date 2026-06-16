package WAREHOUSEDOCS::WFEventScripts

public object CheckMRRFile inherits WAREHOUSEDOCS::WFEventScripts::EventScripts
	public		String	fKPO_CheckPDFFile = 'KPO : WAREHOUSE : MRR : Check PDF File (Obsolete)'
	override	Boolean	fEnabled = true
	
	public Script KPO_CheckPDFFile
		function assoc fKPO_CheckPDF( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Integer		docID
			Integer		currentUserID
			Object	wapiCtx = prgCtx.WSession()
			
			Dynamic dispositionData = $WFMain.WAPIPkg.GetDispositionData( prgCtx,	workID,	TaskID )
			
			if dispositionData[1].VALUE == 'Reject'
				return assoc{ "ok" : true}
			end	
			
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
			if !currentTaskInfo
				return assoc{ "ok" : false, "errMsg" : "ERROR: Can't get task info current"}
			end
			
			docID = currentTaskInfo[1].SubWork_CustomData.wfinitiation.pdfID
			currentUserID = prgCtx.fUSession.fUserId
			
			if !docID or !currentUserID
				return assoc{ "ok" : false, "errMsg" : "ERROR: Can't get UserID Or DocID"}
			end
			
			String  query  = Str.Format("select d.ModifiedBy from DTree d  where d.DataID = %1", docID)
			Dynamic res    = CAPI.Exec(prgCtx.fDBConnect.fConnection, query)
			
			if !res[1].ModifiedBy
				return assoc{ "ok" : false, "errMsg" : "ERROR: Can't find the document in the system"}
			end
			
			if res[1].ModifiedBy == currentUserID
				return assoc{ "ok" : true}
			else
				String Err = Str.Format("DEAR USER. THE LAST CHANGES IN PDF FILE (" +currentTaskInfo[1].SubWork_CustomData.wfinitiation.pdfName+ ")  WERE NOT MADE BY YOU, PLEASE CHECK YOUR SIGNATURE.")
				return assoc{ "ok" : false, "errMsg" : Err}
			end
		
		end
	endscript
end