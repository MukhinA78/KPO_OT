package KPOWFEXTENTION::WFEventScripts

public Object BackupWFData inherits KPOWFEXTENTION::WFEventScripts::EventScripts
	public		String	fKPO_BackupWFData = 'KPO : Backup workflow data'
	override	Boolean	fEnabled = true
	public 		String fAdditionalParams
	
	public Script KPO_BackupWFData
		function assoc KPO_BackupWFData( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession()
			
			//integer mainDocID = work.pCUSTOMDATA.wfinitiation.DocId
			
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
								
			if IsError(currentTaskInfo)
				return assoc{"ok":false, "errMsg":Str.String(currentTaskInfo)}
			end
			
			CAPICONNECT	con = prgCtx.fDbConnect.fConnection
			CAPI.StartTransaction( con )
						
			// WData
			string sqlStr = str.format( "delete from KPO_WData where Data_WorkID = %1; insert into KPO_WData SELECT * FROM WData w WHERE w.Data_WorkID = %1;", workID )
			assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WData: " + res.errMsg }
			end
			
			//WMap
			sqlStr = str.format( "delete from KPO_WMap where Map_MapID = (select w.SubWork_MapID from WSubWork w where w.SubWork_WorkID = %1);" + \
				" insert into KPO_WMap SELECT m.* FROM WMap m inner join WSubWork w on w.SubWork_MapID = m.Map_MapID where w.SubWork_WorkID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WMap: " + res.errMsg }
			end
			
			//WMapTask
			/*
			sqlStr = str.format( "delete from KPO_WMapTask where MapTask_MapID = (select w.SubWork_MapID from WSubWork w where w.SubWork_WorkID = %1);" + \
				" insert into KPO_WMapTask SELECT m.* FROM WMapTask m inner join WSubWork w on w.SubWork_MapID = m.MapTask_MapID where w.SubWork_WorkID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WMapTask: " + res.errMsg }
			end
			*/
			// WWork
			sqlStr = str.format( "delete from KPO_WWork where Work_WorkID = %1; insert into KPO_WWork SELECT * FROM WWork w WHERE w.Work_WorkID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WWork: " + res.errMsg }
			end
			
			// WSubWork
			sqlStr = str.format( "delete from KPO_WSubWork where SubWork_WorkID = %1; insert into KPO_WSubWork SELECT * FROM WSubWork w WHERE w.SubWork_WorkID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WSubWork: " + res.errMsg }
			end
			
			// WSubWorkTask
			sqlStr = str.format( "delete from KPO_WSubWorkTask where SubWorkTask_WorkID = %1; insert into KPO_WSubWorkTask SELECT * FROM WSubWorkTask w WHERE w.SubWorkTask_WorkID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WSubWorkTask: " + res.errMsg }
			end
			
			// WSubWorkTaskDateSummary
			/*
			sqlStr = str.format( "delete from KPO_WSubWorkTaskDateSummary where SubWorkTaskSummary_WorkID = %1; insert into KPO_WSubWorkTaskDateSummary SELECT * FROM WSubWorkTaskDateSummary w WHERE w.SubWorkTaskSummary_WorkID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WSubWorkTaskDateSummary: " + res.errMsg }
			end
			*/
			// WWorkAudit
			sqlStr = str.format( "delete from KPO_WWorkAudit where WorkAudit_WorkID = %1; insert into KPO_WWorkAudit SELECT * FROM WWorkAudit w WHERE w.WorkAudit_WorkID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WWorkAudit: " + res.errMsg }
			end
			
			// WWorkACL
			/*
			sqlStr = str.format( "delete from KPO_WWorkACL where WorkACL_WorkID = %1; insert into KPO_WWorkACL SELECT * FROM WWorkACL w WHERE w.WorkACL_WorkID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WWorkACL: " + res.errMsg }
			end
			*/
			// WFAttrData
			sqlStr = str.format( "delete from KPO_WFAttrData where WF_ID = %1; insert into KPO_WFAttrData SELECT * FROM WFAttrData w WHERE w.WF_ID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WFAttrData: " + res.errMsg }
			end
			
			// WFAttrDataVersions
			/*
			sqlStr = str.format( "delete from KPO_WFAttrDataVersions where WF_ID = %1; insert into KPO_WFAttrDataVersions SELECT * FROM WFAttrDataVersions w WHERE w.WF_ID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WFAttrDataVersions: " + res.errMsg }
			end
			*/
			// WFComments
			sqlStr = str.format( "delete from KPO_WFComments where WF_WorkflowID = %1; insert into KPO_WFComments SELECT * FROM WFComments w WHERE w.WF_WorkflowID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WFComments: " + res.errMsg }
			end
			
			// WFComments
			sqlStr = str.format( "delete from KPO_WFDispositions where WF_WorkflowID = %1; insert into KPO_WFDispositions SELECT * FROM WFDispositions w WHERE w.WF_WorkflowID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WFDispositions: " + res.errMsg }
			end
			
			
			// Additional Info update main node path
			String mainNodePath = .getNodePath(prgCtx, workID)	
			if length(mainNodePath) > 0
				sqlStr = Str.Format("select AdditionalInfo from KPO_InitiateWF_Data WHERE WorkID = %1", workID)
				res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
				if( !res.ok )
					CAPI.EndTransaction( con, CAPI.rollback )
					return assoc{"ok":false, "errMsg":"WF Backup: KPO_InitiateWF_Data: AdditionalInfo: " + res.errMsg }
				end
					
				Assoc AdditionalInfo = IsDefined(res.data[1].AdditionalInfo) ? Str.StringToValue(res.data[1].AdditionalInfo) :  assoc{}
					
				AdditionalInfo.Main_document_path = mainNodePath
				
				sqlStr = "UPDATE KPO_InitiateWF_Data SET AdditionalInfo = :A1 WHERE WorkID = :A2"
				res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, false, {Str.ValueToString(AdditionalInfo), workID} )
				if( !res.ok )
					CAPI.EndTransaction( con, CAPI.rollback )
					return assoc{"ok":false, "errMsg":"WF Backup: KPO_InitiateWF_Data: " + res.errMsg }
				end
			end
			
			// KPO_InitiateWF_Data
			// it is optional, we already UPDATE KPO_InitiateWF_Data in KPOWFEXTENTION::PatchedObjects::WAPIPkg.SetWFStatus
			// but we may set .fAdditionalParams == 'delete' in other case like suspend or archive for test
			if .fAdditionalParams == 'delete' 
							
				// deleted user and date
				sqlStr = "UPDATE KPO_InitiateWF_Data SET DeletedUserID = :A1, DeletedDate = :A2 WHERE WorkID = :A3"
				res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr, false, {prgCtx.fUserID, Date.Now(), workID} )
				if( !res.ok )
					CAPI.EndTransaction( con, CAPI.rollback )
					return assoc{"ok":false, "errMsg":"WF Backup: KPO_InitiateWF_Data: " + res.errMsg }
				end
			end
			
			
			CAPI.EndTransaction( con, CAPI.COMMIT )
						
			return assoc{"ok":true,"errMsg":""}
		end
	endscript
	
	function Assoc _test()
			Integer workID = 9960572
			Object prgCtx = $SSCommon.Utils.getAdminPrgCtx()
			
			
			CAPICONNECT	con = prgCtx.fDbConnect.fConnection
			CAPI.StartTransaction( con )
			
			// WData
			string sqlStr = str.format( "delete from KPO_WData where Data_WorkID = %1; insert into KPO_WData SELECT * FROM WData w WHERE w.Data_WorkID = %1;", workID )
			assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WData: " + res.errMsg }
			end
			
			
			
			// WFComments
			sqlStr = str.format( "delete from KPO_WFComments where WF_WorkflowID = %1; insert into KPO_WFComments SELECT * FROM WFComments w WHERE w.WF_WorkflowID = %1;", workID )
			res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return assoc{"ok":false, "errMsg":"WF Backup: WFComments: " + res.errMsg }
			end
			
			CAPI.EndTransaction( con, CAPI.COMMIT )
						
			return assoc{"ok":true,"errMsg":""}
	end
	
	function String getNodePath(Object prgCtx, Integer workID)
			String sqlStr = Str.Format("select NodeID from KPO_InitiateWF_Data WHERE WorkID = %1", workID)
			Assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				return ""
			end
			
			if length( res.data ) == 0 
				return ""
			end
			
			DAPINODE node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].NodeID )
			if ( !IsError( node ) )
				res = $LLIAPI.LLNode.NodePath( node )
				if ( res.OK )
					return res.Path
				else
					return ""
				end
			end
			return ""
	end
	
end
