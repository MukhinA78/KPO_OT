package KPOEDPM::EventScripts

public Object MainWFStart inherits KPOEDPM::GeneralCallback

	override	Boolean	fEnabled = TRUE
	public		String	fEDPM_MainWFStart = 'KPO: EDPM: Main WF Start'
	
	public script EDPM_MainWFStart 
		
		function assoc EDPM_MainWFStartExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Integer		transID 
			Dynamic		res = $KPOMARKETING.WorkUtils.GetWfAttrValueByName( prgCtx, work, workID, "VDRID" )
			
			if res.ok
				transID = res.value
			else
				return assoc{ "ok" : false, "errMsg" : "Error getting transmittal ID" }
			end
			
			//fill tables
			List		values = {
	 			"MainWFID, Action, UserID",
				{ workID, 'Main WF Started', prgCtx.USession().fUserID}
			}

	 		$KPOEDPM.WFUtils.insertWFTableRecord(prgCtx,"KPO_EDPM_WF_Audit", values)
			
	 		values = {
	 			"WFID, Status",
				{ workID, 'In Progress'}
			}
			
			$KPOEDPM.WFUtils.insertWFTableRecord(prgCtx,"KPO_EDPM_WF_MainWF", values)
			
			//docs info
			$KPOEDPM.WFUtils.setTransmittalDocuments( prgCtx, transID, workID )
			
			//
			/*Assoc		res = $KPOMARKETING.WfAttrUtils.GetWorkAttrValues( prgCtx, workID, work )
			Object		wapiCtx = prgCtx.WSession()
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
									WorkID, \
									SubWorkID, \
									TaskID )
			//*/
			
	 		return Assoc{ "ok" : true, "errMsg" : "" }
		end
		
	endscript

end
