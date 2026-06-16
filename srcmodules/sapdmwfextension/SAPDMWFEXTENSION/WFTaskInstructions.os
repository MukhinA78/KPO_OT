package SAPDMWFEXTENSION

public object WFTaskInstructions inherits SAPDMWFEXTENSION::SapdmwfextensionRoot

	/* abramov - ???????? ??????? ??? ??? ?????? ?????????? ? ????????? */
	
	public function String GetTaskInstructions(Integer workId)
		String 		instructions
		Object		prgCtx = Undefined
		
		prgCtx = $SAPDMUTILS.UserUtils.GetPrgCtx()
		
		CAPICONNECT	LLConnect = prgCtx.fDBConnect.fConnection
	
		String sqlTemplate = "select INSTRUCTIONS from SAPDM_WF_TASK_INSTRUCTIONS t where WORK_ID = :A1"
		
		Dynamic result = CAPI.Exec(LLConnect, sqlTemplate, workId)
	
		if (IsNotError(result) && Length(result) == 1)
			instructions = result[1].INSTRUCTIONS
		end
	
		return instructions
	end

end
