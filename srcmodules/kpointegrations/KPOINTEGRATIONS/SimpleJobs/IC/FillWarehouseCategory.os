package KPOINTEGRATIONS::SimpleJobs::IC

public object FillWarehouseCategory inherits KPODOCEXTENSION::SimpleJobs::SimpleJob
	override	String	fDisplayName = "KPOINTEGRATIONS Fill Warehouse Category"
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fKey = "KPOINTEGRATIONS_FillWarehouseCategory"
	
	override	String	fName = "FillWarehouseCategory"
	override	String	fGroupName = "KPOINTEGRATIONS"
	override	String	fGroupDisplayName = "KPOINTEGRATIONS"

	
	/*
	 * This script will create a fingerprint string that will be used to uniquely identify tasks.
	 * This is created from the data in the dataPkg.  If two tasks in the worker system have the
	 * same finger print then the first one will be executed on and subsequent ones will be deleted
	 * e.g. rtnVal.fingerprint = Str.Format( "%1 dataid:%2", .Key(), dataPkg.DataID )
	 * 
	 * @return {Assoc}
	 * @returnFeature {Boolean} ok			FALSE if an error occurred, TRUE otherwise
	 * @returnFeature {String} errMsg		Error message, if an error occurred
	 * @returnFeature {Dynamic} apiError		Application error, if applicable
	 * @returnFeature {String} fingerprint	A unique identifier for this task
	 */
	override function Assoc GetFingerprint()

		Assoc 		rtnVal
		String		errMsg
		Dynamic		apiError
		String		fingerprint

		Boolean		ok = TRUE

		fingerprint = Str.Format( "%1 dataid:%2", .Key(), .fTaskData.DataID )
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		rtnVal.fingerprint = fingerprint

		return rtnVal

	end

	/**
	 * This method will do the task.
	 * 
	 * The results of this script will be serialized and stored in the database, so do
	 * not attempt to store information that cannot be serialized or deserialized, such
	 * as Error objects, DAPINODEs, etc.
	 * 
	 * @return {Assoc}
	 * @returnFeature {Boolean} ok			FALSE if an error occurred, TRUE otherwise
	 * @returnFeature {String} errMsg		Error message, if an error occurred
	 * @returnFeature {RecArray} errDetail	Detailed information about errors
	 */
	override function Assoc Map()
		
		assoc	retVal = assoc{ "ok": true, "errMsg":""}
		Object		prgCtx = .fPrgCtx
		dapinode node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, .fTaskData.DataID )
		if( isError( node ) )
			retVal.ok = false
			retVal.errMsg = Str.Format("Can't get node ID = %1 : %2", .fTaskData.DataID, Str.String(node))
			return retVal
		end
		// if error occured, we logged it in ProcessNewDocFromIC to KPO_Warehouse_ICErrors
		$KPOINTEGRATIONS.ICUtils.ProcessNewDocFromIC(prgCtx, node, .fTaskData.mode)
		return retVal
	end
	
	function void _Test()
		Object prgCtx = .fPrgCtx //$sscommon.Utils.GetAdminPrgCtx()
		Assoc ret 
		ret = $DistributedAgent.MapReducePkg.Map( prgCtx, "KPOINTEGRATIONS_FillWarehouseCategory", Assoc{"DataID" : 123, "mode": "create" } )
		echo(ret)
		ret = $DistributedAgent.MapReducePkg.Map( prgCtx, "KPOINTEGRATIONS_FillWarehouseCategory", Assoc{"DataID" : 456, "mode": "create" } )
		echo(ret)
		ret = $DistributedAgent.MapReducePkg.Map( prgCtx, "KPOINTEGRATIONS_FillWarehouseCategory", Assoc{"DataID" : 789, "mode": "create" } )
		echo(ret)
		ret = $DistributedAgent.MapReducePkg.Map( prgCtx, "KPOINTEGRATIONS_FillWarehouseCategory", Assoc{"DataID" : 123, "mode": "create" } ) // skipped by the same DataID
		echo(ret)
		ret = $DistributedAgent.MapReducePkg.Map( prgCtx, "KPOINTEGRATIONS_FillWarehouseCategory", Assoc{"DataID" : 250, "mode": "create" } )
		echo(ret)
	end
	
end
