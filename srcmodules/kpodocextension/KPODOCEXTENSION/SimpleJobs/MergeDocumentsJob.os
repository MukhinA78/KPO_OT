package KPODOCEXTENSION::SimpleJobs

public object MergeDocumentsJob inherits KPODOCEXTENSION::SimpleJobs::SimpleJob
	override	Dynamic	fKey = "KPODOCEXTENSION_MergeDocumentsJob"
	override	String	fName = "MergeDocumentsJob"
	override	String	fGroupName = "KPODOCEXTENSION jobs"
	override	Boolean	fEnabled = true
	override	String	fDisplayName = "KPODOCEXTENSION MergeDocumentsJob"


	override function Assoc GetFingerprint() 
			
		Assoc 		rtnVal
		String		errMsg
		Dynamic		apiError
		String		fingerprint
		
		Boolean		ok	= TRUE
		
		fingerprint = Str.Format( "KPODOCEXTENSION_MergeDocumentsJob %1", Date.Systime() )
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		rtnVal.fingerprint = fingerprint
	
		return rtnVal	
	end
	
	override function Assoc Map()
		
		Object		prgCtx = .fPrgCtx
		assoc ret = $KPODOCEXTENSION.MergeUtils.merge( prgCtx, .fTaskData.masterID, .fTaskData.coverID )
		return assoc{"ok":true, "errMsg":"", "errDetail":""}
	end
end
