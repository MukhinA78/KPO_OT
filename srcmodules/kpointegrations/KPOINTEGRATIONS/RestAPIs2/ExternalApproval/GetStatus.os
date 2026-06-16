package KPOINTEGRATIONS::RestAPIs2::ExternalApproval

public Object GetStatus inherits KPOINTEGRATIONS::RestAPIs2::ExternalApproval::ExternalApproval
	override	String	fAction = "GetStatus"
	
	override function List GetPrototypes()
		List		prototypes
		prototypes = { @prototypes,
						{ 'sys_id'			, StringType	, 'sap system id'	, false },
						{ 'wf_id'			, IntegerType	, 'workflow id'		, false },
						{ 'step_id'			, IntegerType	, 'step id'			, false }
					 }
		return prototypes
	end
	
	override function void SubclassExecute( ObjRef self )
		
		objRef	prgCtx = self.fPrgCtx
		
		assoc retVal = assoc{"ok":true, "status":"Message received from SAP", "errMsg":""}
		
		assoc res = $KPOINTEGRATIONS.Utils.GetExternalApprovalAudit(
				prgCtx,
				self.fEnvelope.sys_id,
				self.fEnvelope.wf_id,
				self.fEnvelope.step_id)
		
		if res.ok
			if length(res.data) > 0
				retVal = assoc{"ok":true, "status":"Success", "data":res.data, "errMsg":""}
			else
				retVal = assoc{"ok":true, "status":"No data found", "data":Undefined, "errMsg":""}
			end	
		else
			retVal = assoc{"ok":false, "status": "Error", "data":Undefined, "errMsg":res.errMsg}
		end
		
		.result( self, retVal )
		
	end
end
