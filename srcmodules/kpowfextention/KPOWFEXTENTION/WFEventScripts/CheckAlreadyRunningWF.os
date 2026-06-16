package KPOWFEXTENTION::WFEventScripts

public object CheckAlreadyRunningWF inherits KPOWFEXTENTION::WFEventScripts::EventScripts
	public		String	fKPO_CheckAlreadyRunningWF = 'KPO : Check already running WF.'
	override	Boolean	fEnabled = true
	
	public Script KPO_CheckAlreadyRunningWF
		function assoc KPO_CheckAlreadyRunningWF( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession()
			
			integer mainDocID = work.pCUSTOMDATA.wfinitiation.DocId
			
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
								
			if IsError(currentTaskInfo)
				return assoc{"ok":false, "errMsg":Str.String(currentTaskInfo)}
			end
			string sqlStr = str.format( "select WMap.* from WSubWork inner join WMap on WSubWork.SubWork_MapID = WMap.Map_MapID where SubWork_MapID=%1", currentTaskInfo[1].SubWork_MapID )
			assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				return assoc{"ok" : false,"errMsg":"Event-KPO: Check already running WF. Error: " + res.errMsg }
			end
			if!( length( res.data ) > 0 )
				return assoc{ "ok" : false,"errMsg":"Event-KPO: Check already running WF. Error: Can't get Origin map ID." }
			end
			integer MapObjID = res.data[1].Map_MapObjID
			
			if IsDefined(currentTaskInfo[1].Work_CustomData.wfinitiation.DocID)
				mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
			end
			
			sqlStr = "select ws.* from WSubWork ws " + \
					"inner join WMap on ws.SubWork_MapID = WMap.Map_MapID " + \
					"inner join WWork ww on	ww.Work_WorkID = ws.SubWork_WorkID " + \
					"where WMap.Map_MapObjID=%1 and upper(ww.Work_CustomData) like '%%''DOCID''=%2%%'"
			sqlStr = str.format( sqlStr, MapObjID, mainDocID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				return assoc{"ok" : false,"errMsg":"Event-KPO: Check already running WF. Error: " + res.errMsg }
			end
			if( length( res.data ) > 1 )
				return assoc{ "ok" : false,"errMsg":"It's impossible initiate more than one WF of this type for one document." }
			end
			
			return assoc{"ok":true,"errMsg":""}
		end
	endscript
end