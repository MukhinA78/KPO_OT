package DIGITALCATALOG::WFEventScripts::ddm

public object addInfoStartTaskFillDDM inherits DIGITALCATALOG::WFEventScripts::EventScripts
	public		String	fKPO_StartFillDDMChilds = 'KPO : DDM FILL: Add Info Start Task.'
	override	Boolean	fEnabled = true
	
	public script KPO_StartFillDDMChilds
		
		function assoc KPO_StartFillDDMChilds( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			CAPICONNECT	con = prgCtx.fDbConnect.fConnection
			CAPI.StartTransaction( con )
			
			string sqlStr = "insert into KPO_DDM_WWork_Extension( CtrlWorkID, CtrlSubWorkID, CtrlTaskID, WorkID, SubWorkID, TaskID, StatusID, DisciplinesIDS, DDMID, DisciplineID ) " + \
					" values( %1, %2, %3, %4, %5, %6, %7, N'%8', %9, %(10) )"
			
			dynamic dWorkID = 'null'
			dynamic dSubWorkID = 'null'
			dynamic dSubTaskID = 'null'
			dynamic dStatusID = 'null'
			assoc res
			/*	
			sqlStr = str.format( sqlStr, workID, subWorkID, taskID, dWorkID, dSubWorkID, dSubTaskID, dStatusID, disciplinesIDSstr, ddmID, d )
			assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg" : res.errMsg } 
			end
			*/
			sqlStr = "select [DisciplinesIDS], [DDMID] from KPO_DDM_WWork_Extension where CtrlWorkID=%1"
			sqlStr = str.format( sqlStr, workID )
			
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			
			if( !res.ok || length( res.data ) <= 0 )
				return assoc{"ok":false, "errMsg" : "Error retriving data about main WF and DDM." }
			end
			
			integer	ddmID = res.data[ 1 ].DDMID
			String	_guid = Str.Format( "%1", prgCtx.fDbConnect.GenerateGUID() ),
					disciplinesIDSstr = res.data[ 1 ].DisciplinesIDS
			list disciplines = Web.FromJSON( disciplinesIDSstr )
			dynamic		xs = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
			
			integer d
			
			for d in disciplines
				
				res = $DIGITALCATALOG.DDMUtils.getLeadByDisciplineID( prgCtx, d )
				if( !res.ok )
					CAPI.EndTransaction( con, CAPI.rollback )
					return assoc{"ok":false, "errMsg" : res.errMsg }
				end
				
				string disciplineName = res.data.disciplineName
				
				res = $kpowfextention.WFUtils.InitiateWF( prgCtx, xs.DDMFillingWFMapID, \
					str.format( "DDM_Filling_%1_%2", disciplineName, _guid, res.data.uname ) )
				
				if( !res.ok )
					CAPI.EndTransaction( con, CAPI.rollback )
					return assoc{"ok":false, "errMsg" : res.errMsg }
				end
				
				dWorkID = res.data
				
				Object		wapiCtx = prgCtx.WSession()
				Dynamic		taskInfo = wapiCtx.LoadTaskStatus( \
							dWorkID, \
							dWorkID )
				
				dSubTaskID = taskInfo[ 1 ].TASKS[ 1 ].SubWorkTask_TaskID
				
				sqlStr = "select SubWorkTask_WorkID WorkID, SubWorkTask_SubWorkID SubWorkID, SubWorkTask_TaskID TaskID, SubWorkTask_Status StatusID from WSubWorkTask where SubWorkTask_WorkID = %1 and SubWorkTask_PerformerID is not null"
				sqlStr = str.format( sqlStr, dWorkID )
				res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
				
				if( !res.ok )
					CAPI.EndTransaction( con, CAPI.rollback )
					return assoc{"ok":false, "errMsg" : res.errMsg }
				end
				
				dSubWorkID = res.data[ 1 ].SubWorkID
				dSubTaskID = res.data[ 1 ].TaskID
				
				sqlStr = "insert into KPO_DDM_WWork_Extension( CtrlWorkID, CtrlSubWorkID, CtrlTaskID, WorkID, SubWorkID, TaskID, StatusID, DisciplinesIDS, DDMID, DisciplineID ) " + \
					" values( %1, %2, %3, %4, %5, %6, %7, N'%8', %9, %(10) )"
				
				sqlStr = str.format( sqlStr, workID, subWorkID, taskID, dWorkID, dSubWorkID, dSubTaskID, dStatusID, disciplinesIDSstr, ddmID, d )
				res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
				
				if( !res.ok )
					CAPI.EndTransaction( con, CAPI.rollback )
					return assoc{"ok":false, "errMsg" : res.errMsg } 
				end
				
			end
			
			CAPI.EndTransaction( con, CAPI.COMMIT )
			
			return assoc{"ok" : true, "errMsg" : "" }
		end
	endscript
end