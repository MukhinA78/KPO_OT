package KPOWFEXTENTION::RequestHandlers::WFStepsMultyPerforming

public object WFStepsPerforming inherits KPOWFEXTENTION::RequestHandlers::RequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype = { \ 
		{ 'mapIDs', listType, 'mapIDs', FALSE } }
	override	Dynamic	fHTMLFile = "WFStepsMultyPerforming/index.html"
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
			
		Object		prgCtx	= .PrgSession()
		integer userID = prgCtx.fUserID
		string sqlStr = "with userGroups(ParentID, ChildID) as " + \
			"( " + \
				"select top 1 ID, cast(0 as bigint) " + \
				"from KUAF " + \
				"where ID = %1 and Deleted=0 " + \
				"union all " + \
				"select c.ID, c.ChildID " + \
				"from KUAFChildren c " + \
				"join userGroups a on a.ParentID = c.ChildID " + \
			")" + \
			"select 	WMap.Map_MapObjID, " + \
			"dt.Name WfMapName, " + \
			"WMap.Map_Title InitiatedWFName, " + \
			"ww.Work_ManagerID, " + \
			"case kuma.Type " + \
				"when 1 then '(G) ' + isnull( kuma.Name, '' ) " + \
				"when 0 then	'(U) ' + isnull( kuma.LastName, '' ) + ' ' +isnull( kuma.FirstName, '' ) + ' (' + isnull( kuma.Name, '' ) + ')' " + \
			"end ManagerName, " + \
			"ww.Work_OwnerID, " + \
			"case kuow.Type " + \
				"when 1 then '(G) ' + isnull( kuow.Name, '' ) " + \
				"when 0 then	'(U) ' + isnull( kuow.LastName, '' ) + ' ' +isnull( kuow.FirstName, '' ) + ' (' + isnull( kuow.Name, '' ) + ')' " + \
			"end OwnerName, " + \
			"WSubWork.SubWork_WorkID WorkID, " + \
			"WSubWork.SubWork_SubWorkID SubWorkID, " + \
			"WSubWorkTask.SubWorkTask_TaskID TaskID, " + \
			"WSubWorkTask.SubWorkTask_Title Task_Title, " + \
			"WSubWorkTask.SubWorkTask_DateReady DateInitiatedTask, " + \
			"ww.Work_DateInitiated DateInitiatedWF, " + \
			"WSubWorkTask.SubWorkTask_PerformerID PerformerID, " + \
			"case ku.Type " + \
				"when 1 then '(G) ' + ku.Name " + \
				"when 0 then	'(U) ' + ku.LastName + ' ' + ku.FirstName + ' (' + ku.Name + ')' " + \
			"end PerformerName, " + \
			"case when WSubWork.SubWork_Status = 1 then 'Assigned' else  str(WSubWork.SubWork_Status) end Task_status, " + \
			"case when ww.Work_Status = 2 then 'In progress' end WF_status " + \
		"from WMap " + \
		"inner join WSubWork on WSubWork.SubWork_MapID = WMap.Map_MapID " + \
		"inner join WSubWorkTask WSubWorkTask on WSubWorkTask.SubWorkTask_WorkID = WSubWork.SubWork_WorkID " + \
			"and WSubWorkTask.SubWorkTask_DateReady is not null " + \
			"and WSubWorkTask.SubWorkTask_DateDone is null " + \
		"inner join WWork ww on	ww.Work_WorkID = WSubWork.SubWork_WorkID " + \
			"and ww.Work_Status != -2/*Stoped*/ and ww.Work_Status != -3/*Archived*/ " + \
		"left join KUAF ku on ku.ID = WSubWorkTask.SubWorkTask_PerformerID " + \
		"left join KUAF kuow on kuow.ID = ww.Work_OwnerID " + \
		"left join KUAF kuma on kuma.ID = ww.Work_ManagerID " + \
		"left join DTree dt on dt.DataID = WMap.Map_MapObjID " + \
		"where	(1=1) " + \
			"and WMap.Map_MapObjID is not null " + \
			"and WMap.Map_MapObjID in ( %2 ) " + \ 
			"and WSubWorkTask.SubWorkTask_PerformerID is not null " + \
			"and WSubWorkTask.SubWorkTask_PerformerID in ( select ParentID from userGroups )"
		sqlStr = str.Format( sqlStr, userID, Str.Join( r.mapIDs, ", " ) )
		$SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		return undefined
	end
end
