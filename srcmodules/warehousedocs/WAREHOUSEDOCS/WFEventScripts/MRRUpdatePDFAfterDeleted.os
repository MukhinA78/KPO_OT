package WAREHOUSEDOCS::WFEventScripts

public object MRRUpdatePDFAfterDeleted inherits WAREHOUSEDOCS::WFEventScripts::EventScripts
	public		String	fKPO_MRRUpdatePDFAfterDeleted = 'KPO : WAREHOUSE : MRR : Update Custom WF Data (Obsolete)'
	override	Boolean	fEnabled = true
	
	public Script KPO_MRRUpdatePDFAfterDeleted
		function assoc KPO_MRRUpdatePDFAfterDeleted( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object		wapiCtx = prgCtx.WSession()
			Object		prgCtxAdm	 = $sscommon.Utils.GetAdminPrgCtx()
			
			String		attrDocID = "DocID", attrDocName = "DocName"
			
			String 		query, subQuery
			String 		docName
			Integer		initDocID, initDocVers, docID
			Dynamic 	res
									
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
			if !currentTaskInfo
				return assoc{ "ok" : false, "errMsg" : "ERROR: Can't get task info current"}
			end
			
			initDocID   	= currentTaskInfo[1].SubWork_CustomData.wfinitiation.docID
			initDocVers 	= currentTaskInfo[1].SubWork_CustomData.wfinitiation.DocVersion
			
			query   	= Str.Format("Select  distinct top 1 d.DataID, d.CreateDate, d.Name " + \
										"from DTree d " + \
										"INNER JOIN DVersData dtc ON dtc.DocID = d.DataID " + \
										"where d.ParentID = %1 " + \ 
										"and dtc.MimeType = 'application/pdf' " + \
										"order by d.CreateDate DESC ", initDocID)
										
			res     	= CAPI.Exec(prgCtxAdm.fDBConnect.fConnection, query)
			
			if Length(res) == 0
				return assoc{ "ok" : false, "errMsg" : "ERROR: Can't get new PDF file"}
			end	
			
			docName  = res[1].Name
			docID	= res[1].DataID
						
			res = $KPOMARKETING.WorkUtils.UpdateWFAttrValueByName( prgCtx, work, workID, attrDocID, docID )
			if !res.ok
				return res
			end
			
			res = $KPOMARKETING.WorkUtils.UpdateWFAttrValueByName( prgCtx, work, workID, attrDocName, docName )
			if !res.ok
				return res
			end
			
			if !initDocID || !IsDefined(initDocVers) || !(docID) || !isDefined(docName)
				return assoc{ "ok" : false, "errMsg" : "ERROR: Can't get data to update"}
			end	
	  
	  		subQuery = Str.Format("A<1,?,''wfinitiation''=A<1,?,''DocID''=%1,''DocVersion''=%2,''pdfID''=%3,''pdfName''=''%4''>>",
									initDocID, initDocVers, docID, docName )
			
			query = Str.Format("update WSubWork " + \
						  " set SubWork_CustomData = '%1'" + \
						  " where SubWork_WorkID = %2 ", subQuery, subWorkID)
			res = CAPI.Exec(prgCtxAdm.fDBConnect.fConnection, query)
			
			if res == 1
				return assoc{"ok":true}	
			else
				return assoc{ "ok" : false, "errMsg" : "ERROR: during execution of SQL update request"}
			end

		end
	endscript
end