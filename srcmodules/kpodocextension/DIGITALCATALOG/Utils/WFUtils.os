package DIGITALCATALOG::Utils

public Object WFUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	function assoc getUserTasksForDDM( object prgCtx, list mapIDs, integer ddmID, integer userID )
		
		string mapIdsStr = Str.Join( mapIDs, ", " )
		string sqlStr = str.format( "with ddmWWork as ( " + \
						"select distinct CtrlWorkID, DDMID, WorkID, DisciplineID from KPO_DDM_WWork_Extension " + \ 
						") " + \
						"select distinct ddw.DDMID, " + \
						"ddml.ProjectName + " + \
						"' - ' + case  when  di.Attr_Discipline is null then 'Ctrl_Process' else di.Attr_Discipline end + " + \ 
						"' - ' + case kuma.Type 	when 1 then '(G) ' + isnull( kuma.Name, '' )	when 0 then	'(U) ' + isnull( kuma.LastName, '' ) + ' ' +isnull( kuma.FirstName, '' ) + ' (' + isnull( kuma.Name, '' ) + ')' end + " + \
						"' - ' + CONVERT(varchar, WSubWorkTask.SubWorkTask_DateReady, 20) displayName, " + \
						"WMap.Map_MapObjID, " + \
						"dt.Name WfMapName, " + \
						"WMap.Map_Title InitiatedWFName, " + \
						"ww.Work_ManagerID, " + \
						"case kuma.Type " + \
						"	when 1 then '(G) ' + isnull( kuma.Name, '' ) " + \
						"	when 0 then	'(U) ' + isnull( kuma.LastName, '' ) + ' ' +isnull( kuma.FirstName, '' ) + ' (' + isnull( kuma.Name, '' ) + ')' " + \
						"end ManagerName, " + \
						"ww.Work_OwnerID, " + \
						"case kuow.Type " + \
						"	when 1 then '(G) ' + isnull( kuow.Name, '' ) " + \
						"	when 0 then	'(U) ' + isnull( kuow.LastName, '' ) + ' ' +isnull( kuow.FirstName, '' ) + ' (' + isnull( kuow.Name, '' ) + ')' " + \
						"end OwnerName, " + \
						"WSubWork.SubWork_WorkID WorkID, " + \
						"WSubWork.SubWork_SubWorkID SubWorkID, " + \
						"WSubWorkTask.SubWorkTask_TaskID TaskID, " + \
						"WSubWorkTask.SubWorkTask_Title Task_Title, " + \
						"WSubWorkTask.SubWorkTask_DateReady DateInitiatedTask, " + \
						"ww.Work_DateInitiated DateInitiatedWF, " + \
						"WSubWorkTask.SubWorkTask_PerformerID PerformerID, " + \
						"case ku.Type " + \
						"	when 1 then '(G) ' + ku.Name " + \
						"	when 0 then	'(U) ' + ku.LastName + ' ' + ku.FirstName + ' (' + ku.Name + ')' " + \
						"end PerformerName, " + \
						"case when WSubWork.SubWork_Status = 1 then 'Assigned' else  str(WSubWork.SubWork_Status) end Task_status, " + \
						"case when ww.Work_Status = 2 then 'In progress' end WF_status " + \
		"from WMap " + \
		"inner join WSubWork on WSubWork.SubWork_MapID = WMap.Map_MapID " + \
		"inner join WSubWorkTask WSubWorkTask on WSubWorkTask.SubWorkTask_WorkID = WSubWork.SubWork_WorkID " + \
		"										and WSubWorkTask.SubWorkTask_DateReady is not null " + \
		"										/*and WSubWorkTask.SubWorkTask_DateDone is null*/ " + \
		"										and WSubWorkTask.SubWorkTask_Status != -1 " + \
		"inner join WWork ww on	ww.Work_WorkID = WSubWork.SubWork_WorkID  " + \
		"						and ww.Work_Status != -2/*Stoped*/ and ww.Work_Status != -3/*Archived*/ and ww.Work_Status != -1/*Completed*/ " + \
		"left join KUAF ku on ku.ID = WSubWorkTask.SubWorkTask_PerformerID " + \
		"left join KUAF kuow on kuow.ID = ww.Work_OwnerID " + \
		"left join KUAF kuma on kuma.ID = ww.Work_ManagerID " + \
		"left join DTree dt on dt.DataID = WMap.Map_MapObjID " + \
		"left join ddmWWork ddw on ( ddw.CtrlWorkID = WSubWork.SubWork_WorkID and ddw.WorkID is null ) or ( ddw.WorkID = WSubWork.SubWork_WorkID and ddw.WorkID is not null ) " + \
		"left join KPO_EDPM_DDMList ddml on ddml.ID = ddw.DDMID " + \
		"left join KPO_EDPM_DisciplineEngineers di on di.Attr_RecordID = ddw.DisciplineID " + \
		"where	(1=1) " + \
		"		and WMap.Map_MapObjID is not null " + \
		"		and ( WMap.Map_MapObjID in ( %1 ) ) " + \
		"		and WSubWorkTask.SubWorkTask_PerformerID is not null " + \
		"		and WSubWorkTask.SubWorkTask_DateReady = ( select max( ww1.SubWorkTask_DateReady) from WSubWorkTask ww1 where ww1.SubWorkTask_SubWorkID = WSubWork.SubWork_WorkID  ) " + \
		"		and WSubWorkTask.SubWorkTask_PerformerID = %2 "+ \
		"		and ddw.DDMID = %3", mapIdsStr, userID, ddmID )
		
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		
		return res
	end
	
	function Assoc GetWorkAttrValues(\
		Object prgCtx, \
		Integer workID, \
		WAPIWORK work = UNDEFINED)
		
		Object wSession = prgCtx.WSession()
		
		Boolean freeWork = FALSE
		
		if IsUndefined(work)
			freeWork = TRUE
			
			work = wSession.AllocWork()
			WAPI.AccessWork( work, workID, workID )
		end
		
		RecArray workData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
		if !(IsNotError(workData) && isDefined(workData) && (Length(workData) > 0 ) )
			return .err( str.format( "DIGITALCATALOG::Utils::WFUtils->GetWorkAttrValues[ LoadWorkData ]: ( %1 ) ",
						Str.Format( "Can't load work data by WorkID=%1.", workID ) ) )
		end
		
		if (freeWork)
			WAPI.FreeWork(work)
		end
		
		Boolean findPkg = FALSE
		
		Dynamic pkg
		for pkg in workData
			if ( { pkg.TYPE, pkg.SUBTYPE } == { 1, 3 } )
				findPkg = TRUE
				break
			end
		end
		
		if (!findPkg)
			return .err( str.format( "DIGITALCATALOG::Utils::WFUtils->GetWorkAttrValues[ Packages find ]: ( %1 ) ",
						Str.Format( "Can't find Attributes package in work data: WorkID=%1.", workID ) ) )
		end
		
		Assoc attrPkg = pkg.USERDATA.Content.RootSet
		Assoc attrData = attrPkg.ValueTemplate.Values[1]
		
		Assoc attrDefs = UNDEFINED
		
		Assoc res = .GetWorkAttrDefs( prgCtx, workID, attrPkg )
		if (!res.ok)
			return .err( str.format( "DIGITALCATALOG::Utils::WFUtils->GetWorkAttrValues[ GetWorkAttrDefs ]: ( %1 ) ",
						res.errMsg ) )
		end
		attrDefs = res.data.defsName
		
		List attrNames = Assoc.Keys(attrDefs)
		
		Assoc attrVals
		String attrName
		for attrName in attrNames
			if IsFeature( attrDefs, attrName )
				Integer attrID = attrDefs.(attrName)
				if IsFeature( attrData, attrID )
					attrVals.( attrName ) = attrData.( attrID ).Values
				end
			end
		end
		
		return .ok( attrVals )
	end
	
	function Assoc GetWorkAttrDefs(\
		Object prgCtx, \
		Integer workID, \
		Assoc attrPkg)
		
		Assoc defsName, defsID, defsAttr, attr
		for attr in attrPkg.Children
			if (IsFeature( attr, "DisplayName" ) && IsDefined( attr.DisplayName ) )
				defsName.( attr.DisplayName ) = attr.ID
				defsID.( attr.ID ) = attr.DisplayName
				defsAttr.(attr.DisplayName) = attr
			end
		end
		
		return .ok( Assoc{ "defsName": defsName, "defsID": defsID, "defsAttr": defsAttr } )
	end
	
	public function Assoc GetWfAttrValueByName(Object prgCtx, \
		WAPIWORK	work, \
		Integer		workID, \
		String 	attrName )
		
		Dynamic attrValue
		
		Assoc res = .GetWorkAttrValues( prgCtx, workID, work )
		
		if( !res.ok )
			
			return .err( str.format( "DIGITALCATALOG::Utils::WFUtils->GetWfAttrValueByName[ GetWorkAttrValues ]: ( %1 ) ",
						res.errMsg ) )
		end
		
		Assoc  attrVals = res.data
		
		if ( IsDefined( attrVals ) && IsFeature( attrVals, attrName ) && \
				IsDefined( attrVals.( attrName ) ) && Length( attrVals.( attrName ) ) > 0 )
			attrValue  = attrVals.( attrName )[ 1 ]
		end
		
		return .ok( attrValue )
	end
end
