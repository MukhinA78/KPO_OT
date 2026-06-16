package KPOFIN::SimpleJobs

public Object UpdateFinStructure inherits KPOFIN::SimpleJobs::SimpleJob
	
	override	Dynamic	fKey = "KPOFIN_UpdateFinStructureJob"
	override	String	fName = "UpdateFinStructureJob"
	override	Boolean	fEnabled = true
	override	String	fDisplayName = "KPOFIN UpdateFinStructure Job"
	
	override function Assoc GetFingerprint()
		
		Assoc 		rtnVal
		String		errMsg
		Dynamic		apiError
		String		fingerprint
		
		Boolean		ok	= TRUE
		
		fingerprint = Str.Format( "%1 dataid: %2", .Key(), .fTaskData.DataID )
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		rtnVal.fingerprint = fingerprint
		
		return rtnVal
	end
	
	override function Assoc Map()
		
		Object	prgCtx = $sscommon.Utils.getAdminPrgCtx()
		Integer nodeId = (isDefined(.fTaskData)) ? .fTaskData.DataID : -1
		
		Integer now = Date.Systime()//DateInteger(Date.Now())
		Integer go = now + 10
		
		while (now < go)
			
			now = Date.Systime()
		end
		
		$KPOFIN.FinStructureUtils.updateFinStructureByNodeID(prgCtx, nodeId)
		return assoc{"ok":true, "errMsg":"", "errDetail":""}
	end
end
