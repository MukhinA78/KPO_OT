package KPOFIN::SimpleJobs

public Object UpdateFinAuditUser inherits KPOFIN::SimpleJobs::SimpleJob
	override	Dynamic	fKey = "KPOFIN_UpdateFinAuditUser"
	override	String	fName = "UpdateFinAuditUser"
	override	Boolean	fEnabled = true
	override	String	fDisplayName = "KPOFIN UpdateFinAuditUser"
	
	override function Assoc GetFingerprint()
		
		Assoc 		rtnVal
		String		errMsg
		Dynamic		apiError
		String		fingerprint
		
		Boolean		ok	= TRUE
		
		fingerprint = Str.Format( "%1 dataid:%2 rowid:%3", .Key(), .fTaskData.DataID, .fTaskData.ID )
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		rtnVal.fingerprint = fingerprint
		
		return rtnVal
	end
	
	override function Assoc Map()
		assoc	retVal = assoc{ "ok": true, "errMsg":""}
		Object	prgCtx = .fPrgCtx
		assoc res = $kpofin.AuditUtils.updateInvoiceAuditRecordByUser(prgCtx, .fTaskData)
		if !res.ok
			Object logger = $kpofin.Logger
			logger.logError("Simple job UpdateFinAuditUser. Error: %errMsg%. inputParams: %inputParams%", 
			assoc{'errMsg':res.errMsg, 'inputParams': .fTaskData, 'nodeid': .fTaskData.DataID})
		end
		return retVal
	end
	
	function void _test()
		//Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc ret 
		.fPrgCtx = $sscommon.Utils.GetAdminPrgCtx()
		.fTaskData = Str.StringToValue("A<1,?,'DataID'=11102809,'EventTypeCode'=1,'EventTypeStr'='status attribute changed','ID'=1359,'NewValue'='From User','NodeName'='ESF-050840001729-20250915-67487393.pdf','OldValue'='From User','SubType'=144,'UserFullName'='Voropaev, Mikhail (VoropM)','UserID'=10810572>")
		ret = .Map()
		echo(ret)
	end
end
