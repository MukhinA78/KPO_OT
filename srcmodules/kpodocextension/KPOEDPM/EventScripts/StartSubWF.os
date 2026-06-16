package KPOEDPM::EventScripts

public Object StartSubWF inherits KPOEDPM::GeneralCallback
	
	override	Boolean	fEnabled = TRUE
	public		String	fEDPM_StartSubWF = 'KPO: EDPM: Start Subworkflows'
	
	public script EDPM_StartSubWF 
		
		function assoc EDPM_StartSubWFExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			
			//fill tables
			/*List		values = {
	 			"MainWFID, Action, UserID",
				{ workID, 'Main WF Started', prgCtx.USession().fUserID}
			}

	 		$KPOEDPM.WFUtils.insertWFTableRecord(prgCtx,"KPO_EDPM_WF_Audit", values)
			
	 		values = {
	 			"WFID, Status",
				{ workID, 'In Progress'}
			}
			
			$KPOEDPM.WFUtils.insertWFTableRecord(prgCtx,"KPO_EDPM_WF_MainWF", values)
			*/
			
	 		return assoc{ "ok" : true, "errMsg" : "" }
		end
		
	endscript

end
