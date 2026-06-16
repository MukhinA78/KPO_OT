package DIGITALCATALOG::WFEventScripts::ddm

public Object addInfoCompleteTaskFillDDM inherits DIGITALCATALOG::WFEventScripts::EventScripts
	public		String	fKPO_CompleteFillDDMChilds = 'KPO : DDM FILL: Add Info Complete Task.'
	override	Boolean	fEnabled = TRUE
	
	public Script KPO_CompleteFillDDMChilds
		
		function Assoc KPO_CompleteFillDDMChilds(\
			Object			prgCtx,\
			WAPIWORK		work,\
			Integer			workID,\
			Integer			subWorkID,\
			Integer			taskID,\
			Integer			returnSubWorkID,\
			Integer			returnTaskID,\
			Dynamic			extraData = Undefined )
			
			CAPICONNECT	con = prgCtx.fDbConnect.fConnection
			CAPI.StartTransaction( con )
			
			Object		wapiCtx = prgCtx.WSession()
			Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
							workID, \
							subWorkID, \
							taskID )
			
			dynamic dWorkID = taskInfo[1].SubWorkTask_WorkID
			dynamic dSubWorkID = taskInfo[1].SubWorkTask_SubWorkID
			dynamic dSubTaskID = taskInfo[1].SubWorkTask_TaskID
			dynamic dStatusID = taskInfo[1].SubWorkTask_Status
			
			string sqlStr = "select [CtrlWorkID], [CtrlSubWorkID], [CtrlTaskID], [DisciplinesIDS], [DDMID], [DisciplineID] from KPO_DDM_WWork_Extension where WorkID=%1 and SubWorkID=%2 and TaskID=%3"
			sqlStr = str.format( sqlStr, dWorkID, dSubWorkID, dSubTaskID )
			
			assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			
			if( !res.ok || length( res.data ) <= 0 )
				return assoc{"ok":false, "errMsg" : "Error retriving data about main WF and DDM." }
			end
			
			integer	ddmID = res.data[ 1 ].DDMID
			integer	disciplineID = res.data[ 1 ].DisciplineID
			String	disciplinesIDSstr = res.data[ 1 ].DisciplinesIDS
			
			string sqlInsStr = 
				"insert into KPO_DDM_WWork_Extension( CtrlWorkID, CtrlSubWorkID, CtrlTaskID, WorkID, SubWorkID, TaskID, StatusID, DisciplinesIDS, DDMID, DisciplineID ) " + \
					" values( %1, %2, %3, %4, %5, %6, %7, N'%8', %9, %(10) )"
			sqlInsStr = str.format( sqlInsStr, \
				res.data[ 1 ].CtrlWorkID, \
				res.data[ 1 ].CtrlSubWorkID, \
				res.data[ 1 ].CtrlTaskID, \
				dWorkID, \
				dSubWorkID, dSubTaskID, dStatusID, disciplinesIDSstr, ddmID, disciplineID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlInsStr )
			
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg" : res.errMsg } 
			end
			
			CAPI.EndTransaction( con, CAPI.COMMIT )
			
			return res
		end
	endscript
end
