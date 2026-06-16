package DIGITALCATALOG::Utils

public Object DDMUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	function assoc getLeadByDisciplineID( object prgCtx, integer disciplineID )
		
		string sqlStr = "select l.Attr_LeadID [id], k.Name [name], e.Attr_Discipline [disciplineName] from [EDPM_SUB_Leads_Engineers] l " + \
			"left join KUAF k on k.ID=l.Attr_LeadID " + \
			"left join KPO_EDPM_DisciplineEngineers e on e.Attr_RecordID = l.[Attr_Discipline] " + \
			"where l.[Attr_Discipline]=%1"
		sqlStr = str.format( sqlStr, disciplineID )
			
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		if( res.ok )
			if( length( res.data ) > 0 && res.data[ 1 ].id )
				return .ok( res.data[ 1 ] )
			else
				return .err( "User isn't assign for discipline id=%1.", disciplineID )
			end
		else
			return .err( res.errMsg )
		end
	end
	
	function assoc deleteUserFromDDMDiscipline( object prgCtx, integer ddmID, integer disciplineID, integer userID )
		
		string sqlStr = "delete from [KPO_EDPM_DisciplinesForProjects] " + \
			"where projectID = %1 and disciplineID = %2 and userID = %3"
		sqlStr = str.format( sqlStr, ddmID, disciplineID, userID )
			
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		if( res.ok )
			
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
		
	end
	
	function assoc deleteDDMDocument( object prgCtx, integer documentID )
		
		string sqlStr = "delete from [KPO_EDPM_DDMDocumentsRoles] " + \
			"where ID in (select r.ID from [KPO_EDPM_DDMDocumentsRoles] r " + \
			"inner join [KPO_EDPM_DDMDocumentsList] dl on  dl.ID=r.DocumentID and r.DocumentID = %1 ); " + \
			"delete from [KPO_EDPM_DDMDocumentsList] where ID = %1 "
		sqlStr = str.format( sqlStr, documentID )
			
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		if( res.ok )
			
			CAPI.EndTransaction( con, CAPI.COMMIT )
			return .ok( res.data )
		else
			
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( res.errMsg )
		end
	end
	
	function assoc deleteDDM( object prgCtx, integer ddmID )
		
		string sqlStr = "delete from [KPO_EDPM_DDMList] where ID=%1; " + \
			"delete from [KPO_EDPM_DDMDocumentsRoles] " + \
			"where ID in (select r.ID from [KPO_EDPM_DDMDocumentsRoles] r " + \
			"inner join [KPO_EDPM_DDMDocumentsList] dl on  dl.ID=r.DocumentID and dl.DDMID = %1 );" + \
			"delete from [KPO_EDPM_DDMDocumentsList] where DDMID = %1 "
		sqlStr = str.format( sqlStr, ddmID )
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		if( res.ok )
			
			CAPI.EndTransaction( con, CAPI.COMMIT )
			return .ok( res.data )
		else
			
			CAPI.EndTransaction( con, CAPI.rollback )
			return .err( res.errMsg )
		end
	end
	
	function assoc getDDMByID( object prgCtx, integer ddmID )
		
		string sqlStr = str.format( "select * from [KPO_EDPM_DDMList] where ProjectID = %1", ddmID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
	
	function assoc getDDMDisciplinesList( object prgCtx )
		
		string sqlStr = "select d.Attr_RecordID [id], d.Attr_Discipline [name], 0 [selected] from [EDPM_SUB_Leads_Engineers] i " + \
			"left join KPO_EDPM_DisciplineEngineers d on d.Attr_RecordID = i.Attr_Discipline"
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
	
	function assoc getDDMListData( object prgCtx )
		
		
		string sqlStr = "with " + \
			"	ddmWWork as ( select distinct CtrlWorkID, DDMID  from KPO_DDM_WWork_Extension ), " + \
			"	wSW as ( select  SubWorkTask_WorkID, SubWorkTask_SubWorkID, SubWorkTask_DateReady, SubWorkTask_DateDone from WSubWorkTask ) " + \
			"select distinct w.CtrlWorkID [workID], " + \
			"case when swt.SubWorkTask_WorkID is null then 0 when swt.SubWorkTask_WorkID is not null then 1 end  [wfexist], " + \
			"case when swt2.SubWorkTask_WorkID is null then 0 when swt2.SubWorkTask_WorkID is not null then 1 end  [completed], " + \
			"case " + \
			"	when w.CtrlWorkID is null then '/img/kpodocextension/digitalcatalog/img/ddm.png' " + \
			"	when w.CtrlWorkID is not null then " + \
			"	case " + \
			"		when swt2.SubWorkTask_WorkID is null then '/img/kpodocextension/digitalcatalog/img/tracker.png' " + \
			"		when swt2.SubWorkTask_WorkID is not null then '/img/kpodocextension/digitalcatalog/img/ok.png' " + \
			"	end " + \
			"end " + \
			"[icon], ProjectName [fullname], ProjectName, ProjectID, l.ID, l.ID [DDMID] from [KPO_EDPM_DDMList] l " + \
			"left join ddmWWork  w on w.DDMID = l.ID " + \
			"left join wSW swt on swt.SubWorkTask_SubWorkID = w.CtrlWorkID and swt.SubWorkTask_DateReady is not null " + \
			"left join wSW swt2 on swt2.SubWorkTask_SubWorkID = w.CtrlWorkID and swt2.SubWorkTask_DateReady is not null and swt2.SubWorkTask_DateDone is not null " + \
			"order by ProjectName"
		
		/*
		string sqlStr = "with ddmWWork as ( " + \
			"	select distinct CtrlWorkID, DDMID  from KPO_DDM_WWork_Extension " + \
			") " + \
			"select w.CtrlWorkID [workID], case when w.CtrlWorkID is null then '/img/kpodocextension/digitalcatalog/img/ddm.png' when w.CtrlWorkID is not null then '/img/kpodocextension/digitalcatalog/img/tracker.png' end [icon], ProjectName [fullname], * from [KPO_EDPM_DDMList] l " + \
			"left join ddmWWork  w on w.DDMID = l.ID " + \
			"order by ProjectName"
		*/
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( res.ok )
			integer i, j
			for( i = 1; i <= length( res.data ); i+=1 )
				for( j = 1; j <= length( res.data[ i ] ); j+=1 )
					
					res.data[ i ][ j ] = assoc{ "value": res.data[ i ][ j ], "type" : "text", "edited":false }
					echo(1)
				end
			end
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
	
	function assoc getTaskDisciplinesData( object prgCtx, integer workID, integer subWorkID, integer taskID )
		
		string	sqlStr, sqlStr2 = ""
		assoc	res
		boolean	isControllerProces = .isControllerProcess( prgCtx, workID, subWorkID, taskID )
		if( !isControllerProces )
			sqlStr =
				"select e.Attr_Discipline [id], e2.Attr_Discipline [name], 1 [isEditable], 0 [isSub] from EDPM_SUB_Leads_Engineers e " + \
				"left join KPO_EDPM_DisciplineEngineers e2 on e2.Attr_RecordID = e.Attr_Discipline " + \
				"where e.Attr_Discipline = ( select top 1 DisciplineID from [KPO_DDM_WWork_Extension] where WorkID=%1 and SubWorkID=%2 and TaskID=%3 ) " + \ 
				"union all " + \
				"select e.Attr_Sub_Discipline [id], e2.Attr_Discipline [name], 1 [isEditable], 1 [isSub] from EDPM_SUB_Leads_Engineers e " + \
				"left join KPO_EDPM_DisciplineEngineers e2 on e2.Attr_RecordID = e.Attr_Sub_Discipline " + \
				"where e.Attr_Discipline = ( select top 1 DisciplineID from [KPO_DDM_WWork_Extension] where WorkID=%1 and SubWorkID=%2 and TaskID=%3 )"
			sqlStr = str.format( sqlStr, workID, subWorkID, taskID )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		else
			sqlStr = "select * from KPO_DDM_WWork_Extension where CtrlWorkID = %1 and CtrlSubWorkID = %2 /*and CtrlTaskID = %3*/ and  WorkID is not null and StatusID = 5"
			sqlStr = str.format( sqlStr, workID, subWorkID, taskID )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok || length( res.data ) <= 0 )
				
				return .err( "Can't get data for child processes." )
			end
			
			sqlStr =
				"select e.Attr_Discipline [id], e2.Attr_Discipline [name], 1 [isEditable], 0 [isSub] from EDPM_SUB_Leads_Engineers e " + \
				"left join KPO_EDPM_DisciplineEngineers e2 on e2.Attr_RecordID = e.Attr_Discipline " + \
				"where e.Attr_Discipline = ( select top 1 DisciplineID from [KPO_DDM_WWork_Extension] where WorkID=%1 and SubWorkID=%2 and TaskID=%3 ) " + \ 
				"union all " + \
				"select e.Attr_Sub_Discipline [id], e2.Attr_Discipline [name], 1 [isEditable], 1 [isSub] from EDPM_SUB_Leads_Engineers e " + \
				"left join KPO_EDPM_DisciplineEngineers e2 on e2.Attr_RecordID = e.Attr_Sub_Discipline " + \
				"where e.Attr_Discipline = ( select top 1 DisciplineID from [KPO_DDM_WWork_Extension] where WorkID=%1 and SubWorkID=%2 and TaskID=%3 ) "
			
			record r
			integer i = 1 
			for( i = 1; i <= length( res.data ); i+=1 )
				r = res.data[ i ]
				sqlStr2 += str.format( sqlStr, r.workID, r.subWorkID, r.taskID )
				if( i < length( res.data ) )
					sqlStr2 += "union all "
				end
			end
			
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr2 )
		end
		
		if( res.ok )
			
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
	
	function boolean isControllerProcess( object prgCtx, integer workID, integer subWorkID, integer taskID )
		
		string sqlStr = "select * from KPO_DDM_WWork_Extension where CtrlWorkID = %1"
		sqlStr = str.format( sqlStr, workID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok && length( res.data ) > 0 )
			
			return true
		end
		
		return false
	end
	
	function assoc getDisciplineUsersForDDM( object prgCtx, integer ddmID )
		
		string sqlStr = "select * from [KPO_EDPM_DisciplinesForProjects] where [projectID]=%1"
		sqlStr = str.format( sqlStr, ddmID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok )
			return .err( "Error reading data from [KPO_EDPM_DisciplinesForProjects]." )
		end
		
		return res
	end
	
	function assoc getDDMDocumentsDataByTask( object prgCtx, integer workID, integer subWorkID, integer taskID )
		
		string sqlStr = "select top 1 DDMID from [KPO_DDM_WWork_Extension] where [CtrlWorkID]=%1 or WorkID=%1"
		sqlStr = str.format( sqlStr, workID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok || length( res.data ) <= 0 )
			return .err( "Can't find DDM by WorkID." )
		end
		
		integer ddmID = res.data[ 1 ].DDMID
		
		sqlStr = "select ROW_NUMBER() OVER(ORDER BY [ContractorDocNum], [DocumentName] ASC) AS RowNumber, '/img/kpodocextension/digitalcatalog/img/document3.png' [icon],DocumentName [fullname], * from [KPO_EDPM_DDMDocumentsList] where DDMID = %1 order by [ContractorDocNum], [DocumentName]"
		sqlStr = str.format( sqlStr, ddmID )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			integer i, j
			for( i = 1; i <= length( res.data ); i+=1 )
				for( j = 1; j <= length( res.data[ i ] ); j+=1 )
					
					res.data[ i ][ j ] = assoc{ "value": res.data[ i ][ j ], "type" : "text", "edited":false }
					echo(1)
				end
			end
			
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
	
	function assoc getDDMDocumentsDataByID( object prgCtx, integer ddmID )
		
		string sqlStr = "select ROW_NUMBER() OVER(ORDER BY [ContractorDocNum], [DocumentName] ASC) AS RowNumber, '/img/kpodocextension/digitalcatalog/img/document3.png' [icon],DocumentName [fullname], * from [KPO_EDPM_DDMDocumentsList] where DDMID = %1 order by [ContractorDocNum], [DocumentName]"
		sqlStr = str.format( sqlStr, ddmID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			integer i, j
			for( i = 1; i <= length( res.data ); i+=1 )
				for( j = 1; j <= length( res.data[ i ] ); j+=1 )
					
					res.data[ i ][ j ] = assoc{ "value": res.data[ i ][ j ], "type" : "text", "edited":false }
					echo(1)
				end
			end
			
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
	
	function assoc setDDMHeader( object prgCtx, integer ddmID, assoc data )
		
		string sqlStr = "merge [KPO_EDPM_DDMList] as target " + \
			"USING ( select %1 as ID ) as source " + \
			" ON ( target.ID = source.ID ) " + \
			" WHEN MATCHED THEN UPDATE SET target.[ContractorID]=%2 " + \
			"						,target.[ContractorName]=%3 "+ \
			"						,target.[ContractID]=%4 "+ \
			"						,target.[ContractName]=%5 "+ \
			"						,target.[ProjectDependency]=%6 " + \
			"						,target.[ProjectID]=%7 "+ \
			"						,target.[ProjectName]=%8 " + \
			"						,target.[ModifyDate]= GETDATE() " + \
			" WHEN NOT MATCHED THEN INSERT " + \
			" ( [ContractorID], [ContractorName], [ContractID], [ContractName], [ProjectDependency], [ProjectID], [ProjectName], [CreateDate], [ModifyDate] ) " + \
			" VALUES ( %2, %3, %4, %5, %6, %7, %8, GETDATE(), GETDATE() ); select scope_identity() as 'newDDMID';"
		
		String contractorName = ( data.ContractorName ) ? Str.ReplaceAll( data.ContractorName, "'", "''" ) : undefined
		String contractName = ( data.ContractName ) ? Str.ReplaceAll( data.ContractName, "'", "''" ) : undefined
		String projectDependency = ( data.ProjectDependency ) ? Str.ReplaceAll( data.ProjectDependency, "'", "''" ) : undefined
		String projectName = ( data.ProjectName ) ? Str.ReplaceAll( data.ProjectName, "'", "''" ) : undefined
			
		sqlStr = str.format( sqlStr,
			( ddmID ) ? ddmID : -1,															//1
			( data.ContractorID ) ? data.ContractorID : 'null',								//2
			( data.ContractorName ) ? str.format( "N'%1'", contractorName ) : 'null',		//3
			( data.ContractID ) ? data.ContractID : 'null',									//4
			( data.ContractName ) ? str.format( "N'%1'", contractName ) : 'null',			//5
			( data.ProjectDependency ) ? str.format( "N'%1'", projectDependency ) : 'null',	//6
			( data.ProjectID ) ? data.ProjectID : 'null',									//7
			( data.ProjectName ) ? str.format( "N'%1'", projectName ) : 'null'				//8
		)
		
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
	
	function assoc setDDMDocuments( object prgCtx, integer ddmID, assoc data )
		
		string sqlStr = "merge [KPO_EDPM_DDMDocumentsList] as target " + \
			"USING ( select %1 as DDMID , %2 ContractorDocNum ) as source " + \
			" ON ( target.DDMID = source.DDMID and target.ContractorDocNum = source.ContractorDocNum ) " + \
			" WHEN MATCHED THEN UPDATE SET target.[ContractorDocNum]=%2 " + \
			"						,target.[KPODocNum]=%3 "+ \
			"						,target.[DocumentName]=%4 "+ \
			"						,target.[CompaundID]=%5 "+ \
			"						,target.[Discipline]=%6 " + \
			"						,target.[StatusInt]=%7 "+ \
			"						,target.[StatusText]=%8 " + \
			"						,target.[ModifyDate]= GETDATE() " + \
			" WHEN NOT MATCHED THEN INSERT " + \
			" ( [DDMID], [ContractorDocNum], [KPODocNum], [DocumentName], [CompaundID], [Discipline], [StatusInt], [StatusText], [CreateDate], [ModifyDate] ) " + \
			" VALUES ( %1, %2, %3, %4, %5, %6, %7, %8, GETDATE(), GETDATE() ); select scope_identity() as 'newDocument';"
		
		String contractorDocNum = ( data.ContractorDocNum ) ? Str.ReplaceAll( data.ContractorDocNum, "'", "''" ) : undefined
		String KPODocNum = ( data.KPODocNum ) ? Str.ReplaceAll( data.KPODocNum, "'", "''" ) : undefined
		String documentName = ( data.DocumentName ) ? Str.ReplaceAll( data.DocumentName, "'", "''" ) : undefined
		String discipline = ( data.Discipline ) ? Str.ReplaceAll( data.Discipline, "'", "''" ) : undefined
		String statusText = ( data.StatusText ) ? Str.ReplaceAll( data.StatusText, "'", "''" ) : undefined
		
		sqlStr = str.format( sqlStr,
			( ddmID ) ? ddmID : -1,																	//1
			( data.ContractorDocNum && data.ContractorDocNum != 'null' ) ? str.format( "N'%1'",contractorDocNum ) : 'null',			//2
			( data.KPODocNum ) ? str.format( "N'%1'", KPODocNum ) : 'null',							//3
			( data.DocumentName && data.DocumentName != 'null' ) ? str.format( "N'%1'", documentName ) : 'null',					//4
			( data.CompaundID ) ? data.CompaundID : 'null',											//5
			( data.Discipline && data.Discipline != 'null' ) ? str.format( "N'%1'", discipline ) : 'null',						//6
			( data.StatusInt ) ? data.StatusInt : 'null',											//7
			( data.StatusText && data.StatusText != 'null' ) ? str.format( "N'%1'", statusText ) : 'null'						//8
		)
		
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
	
	function assoc createNewDDMDocument( object prgCtx, integer ddmID, assoc data )
		string sqlStr = "select * from [KPO_EDPM_DDMDocumentsList] where [DDMID] = %1 and [ContractorDocNum]=%2"
		sqlStr = str.format( sqlStr,
			( ddmID ) ? ddmID : 'null',																//1
			( data.ContractorDocNum ) ? str.format( "N'%1'", data.ContractorDocNum ) : 'null'		//2
		)
		
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		
		if( !res.ok )
			return .err( res.errMsg )
		end
		
		if( length( res.data ) > 0 )
			return .err( "Document already exist." )
		end
		sqlStr = "insert into [KPO_EDPM_DDMDocumentsList]( [DDMID], [ContractorDocNum] " + \
			"	,[KPODocNum] "+ \
			"	,[DocumentName] "+ \
			"	,[CompaundID] "+ \
			"	,[Discipline] " + \
			"	,[StatusInt] "+ \
			"	,[StatusText] " + \
			"	,[CreateDate] " + \
			"	,[ModifyDate] )" + \
			" values( %1, %2, %3, %4, %5, %6, %7, %8, GETDATE(), GETDATE() ); select scope_identity() as 'newDocument'"
		sqlStr = str.format( sqlStr,
			( ddmID ) ? ddmID : 'null',																//1
			( data.ContractorDocNum ) ? str.format( "N'%1'", data.ContractorDocNum ) : 'null',		//2
			( data.KPODocNum ) ? str.format( "N'%1'", data.KPODocNum ) : 'null',					//3
			( data.DocumentName ) ? str.format( "N'%1'", data.DocumentName ) : 'null',				//4
			( data.CompaundID ) ? data.CompaundID : 'null',											//5
			( data.Discipline ) ? str.format( "N'%1'", data.Discipline ) : 'null',					//6
			( data.StatusInt ) ? data.StatusInt : 'null',											//7
			( data.StatusText ) ? str.format( "N'%1'", data.StatusText ) : 'null'					//8
		)
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !res.ok )
			return .err( res.errMsg )
		end
		integer newDocID = res.data[ 2 ][ 1 ].newDocument
		res = .setDDMDocumentsRoles(prgCtx, newDocID, assoc{
			"DocumentID" : newDocID,
			"DisciplineID" : undefined,
			"DisciplineText" : undefined,
			"RoleID" : undefined,
			"RoleText" : undefined
		} )
		
		if( res.ok )
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
	
	function assoc updateDDMDocument( object prgCtx, assoc data )
		
		string sqlStr = "UPDATE [KPO_EDPM_DDMDocumentsList] SET [ContractorDocNum]=%2 " + \
			"	,[KPODocNum]=%3 "+ \
			"	,[DocumentName]=%4 "+ \
			"	,[CompaundID]=%5 "+ \
			"	,[Discipline]=%6 " + \
			"	,[StatusInt]=%7 "+ \
			"	,[StatusText]=%8 " + \
			"	,[LeadsData]=%9 " + \
			"	,[ModifyDate]= GETDATE() " + \
			" WHERE ID = %1"
		sqlStr = str.format( sqlStr,
			( data.ID ) ? data.ID : 'null',															//1
			( data.ContractorDocNum ) ? str.format( "N'%1'", data.ContractorDocNum ) : 'null',		//2
			( data.KPODocNum ) ? str.format( "N'%1'", data.KPODocNum ) : 'null',					//3
			( data.DocumentName ) ? str.format( "N'%1'", data.DocumentName ) : 'null',				//4
			( data.CompaundID ) ? data.CompaundID : 'null',											//5
			( data.Discipline ) ? str.format( "N'%1'", data.Discipline ) : 'null',					//6
			( data.StatusInt ) ? data.StatusInt : 'null',											//7
			( data.StatusText ) ? str.format( "N'%1'", data.StatusText ) : 'null',					//8
			( data.LeadsData ) ? str.format( "N'%1'", data.LeadsData ) : 'null'						//9
		)
		
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
	
	function assoc setDDMDocumentsRoles( object prgCtx, integer DocumentID, assoc data )
		
		string sqlStr = "merge [KPO_EDPM_DDMDocumentsRoles] as target " + \
			"USING ( select %1 as DocumentID  ) as source " + \
			" ON ( target.DocumentID = source.DocumentID ) " + \
			" WHEN MATCHED THEN UPDATE SET target.[DisciplineID]=%2 " + \
			"						,target.[DisciplineText]=%3 "+ \
			"						,target.[RoleID]=%4 "+ \
			"						,target.[RoleText]=%5 "+ \
			" WHEN NOT MATCHED THEN INSERT " + \
			" ( [DocumentID], [DisciplineID], [DisciplineText], [RoleID], [RoleText] ) " + \
			" VALUES ( %1, %2, %3, %4, %5 ); select scope_identity() as 'newRoleID';"
		sqlStr = str.format( sqlStr,
			( DocumentID ) ? DocumentID : 'null',													//1
			( data.DisciplineID ) ? data.DisciplineID : 'null',										//2
			( data.DisciplineText ) ? str.format( "N'%1'", data.DisciplineText ) : 'null',			//3
			( data.RoleID ) ? data.RoleID : 'null',													//4
			( data.RoleText ) ? str.format( "N'%1'", data.RoleText ) : 'null'						//5
		)
		
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			return .ok( res.data )
		else
			return .err( res.errMsg )
		end
	end
end
