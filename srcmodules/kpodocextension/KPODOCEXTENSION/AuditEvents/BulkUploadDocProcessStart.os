package KPODOCEXTENSION::AuditEvents

public object BulkUploadDocProcessStart inherits KPODOCEXTENSION::AuditEvents::AuditEvent
	
	override boolean fEnabledToAudit = true
	override boolean fEnabledToRegister = true
	override integer fID = 1100001
	override string fDisplayName = "Bulkupload: Process start"
	
	/*
	override function assoc MungAdminRecordSubclass(object prgCtx, record dataRec)
		
		assoc rtnval
		dynamic apiError
		string errMsg
		boolean ok = TRUE
		
		if IsUndefined(rtnval.OK)
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return( rtnval )
	end */
	
end
