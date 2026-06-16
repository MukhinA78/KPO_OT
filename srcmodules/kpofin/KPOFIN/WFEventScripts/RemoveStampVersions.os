package KPOFIN::WFEventScripts

public object RemoveStampVersions inherits KPOFIN::WFEventScripts::EventScripts
	public		String	fKPO_RemoveStampVersions = 'KPO FIN: Remove stamp versions'
	override	Boolean	fEnabled = true
	
	public script KPO_RemoveStampVersions
	
		function assoc KPO_RemoveStampVersions( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object		wapiCtx = prgCtx.WSession()
			Object		dapiCtx	= prgCtx.DSession()
			
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
									WorkID, \
									SubWorkID, \
									TaskID )
			if IsError(taskInfo)
				return assoc{"ok":false, "errMsg":Str.String(taskInfo)}
			end
			Integer mainDocID = taskInfo[1].Work_CustomData.wfinitiation.DocID
			DAPINODE mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
			if  isUndefined( mainDoc ) or isError ( mainDoc )
				return assoc{"ok" : true, "errMsg" : "Cant get mainDoc node: " + Str.String(mainDoc) } 
			end
			
			List versions = DAPI.ListVersions(mainDoc)
			if IsError(versions)
				assoc{"ok" : false, "errMsg" : Str.String(versions) }
			end
			
			DAPIVERSION ver
			for ver in versions
				if IsDefined(Str.LocateI(ver.pFILENAME, "Reviewed")) || IsDefined(Str.LocateI(ver.pFILENAME, "Agreed"))
					DAPI.DeleteVersion(ver)
				end
			end
			return assoc{"ok" : true, "errMsg" : "Test error" }
			
		end
	endscript
end
