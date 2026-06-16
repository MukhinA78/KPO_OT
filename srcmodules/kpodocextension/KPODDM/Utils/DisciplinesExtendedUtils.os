package KPODDM::Utils

public Object DisciplinesExtendedUtils inherits KPODDM::KPODDMRoot

	/*
	 * Assoc data = Assoc{
	 * 	'LeadID',
	 * 	'GroupID',
	 *  'Engineers',
	 * 	'MailAddress',
	 * 	'Projects': {}
	 * 	'users' : { Assoc{
	 * 		'ProjectID',
	 * 		'UserID'
	 * 	}}
	 * 
	 */
	//DisciplinesExtended
	function Assoc UpdateDisciplineExtended(Object prgCtx, Integer DisciplineID, Assoc data)
		Dynamic result, ProjectID, rec
		//check required data TODO
		CAPI.StartTransaction(prgCtx.fDBConnect.fConnection)
		
		result = .CheckDisciplineExists(prgCtx, DisciplineID)
		if !result.ok
			CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK)
			return result
		end
		
		Assoc DisciplineAttrs = Assoc.FromRecord(result.value)
		//check old value vs new value
		
		result = .UpdateDisciplineEngineers(prgCtx, DisciplineID, data.LeadID, data.GroupID, data.MailAddress, data.Engineers)
		if !result.ok
			CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK)
			return result
		end
		
		// WARNING: now we expect only one project in data.Projects!
		if isFeature(data, 'Projects') && isDefined(data.Projects)
			for ProjectID in data.Projects
				if !$KPODDM.isInteger(ProjectID)
					result = $KPODDM.Utils.convertValueToInteger(ProjectID)
					if !result.ok
						CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK)
						return result
					end
					
					ProjectID = result.value
				end
				
				if isDefined(ProjectID)
					result = .CreateDisciplinesExtendedProject(prgCtx, DisciplineID, ProjectID)
					if !result.ok
						CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK)
						return result
					end
				end
			end
			
			// TODO: refactor for looping through users by projects
		end
		
		// Audit discipline attributes
		
		if isFeature(data, 'LeadID')
			if DisciplineAttrs.LeadID != data.LeadID
				if isUndefined(DisciplineAttrs.LeadID) && isDefined(data.LeadID)
					$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Add attribute', 'Lead', undefined, data.LeadID, ProjectID)
				elseif isDefined(DisciplineAttrs.LeadID) && isUndefined(data.LeadID)
					$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Delete attribute', 'Lead', DisciplineAttrs.LeadID, undefined, ProjectID)
				else
					$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Change attribute', 'Lead', DisciplineAttrs.LeadID, data.LeadID, ProjectID)
				end
			end
		end
		
		if isFeature(data, 'GroupID')
			if DisciplineAttrs.GroupID != data.GroupID
				if isUndefined(DisciplineAttrs.GroupID) && isDefined(data.GroupID)
					$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Add attribute', 'Group', undefined, data.GroupID, ProjectID)
				elseif isDefined(DisciplineAttrs.GroupID) && isUndefined(data.GroupID)
					$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Delete attribute', 'Group', DisciplineAttrs.GroupID, undefined, ProjectID)
				else
					$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Change attribute', 'Group', DisciplineAttrs.GroupID, data.GroupID, ProjectID)
				end
			end
		end
		
		if isFeature(data, 'MailAddress')
			String oldMailAddress = $KPODDM.ifNULL(DisciplineAttrs.MailAddress, '')
			String newMailAddress = $KPODDM.ifNULL(data.MailAddress, '')
		
			if oldMailAddress != newMailAddress
				if oldMailAddress == '' && newMailAddress != ''
					$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Add attribute', 'E-mail', undefined, newMailAddress, ProjectID)
				elseif oldMailAddress != '' && newMailAddress == ''
					$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Delete attribute', 'E-mail', oldMailAddress, undefined, ProjectID)
				else
					$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Change attribute', 'E-mail', oldMailAddress, newMailAddress, ProjectID)
				end
			end
		end
		
		// Get current user list to compare for audit
		result = .GetDisciplineUsersForProject(prgCtx, DisciplineID, ProjectID, undefined, false)
		if !result.ok
			CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK)
			return result
		end
		
		List users = result.value
		
		// If user list is empty - delete all users from discipline
		if isFeature(data, 'users') && isDefined(data.users) && Length(data.users) < 1
			if isDefined(ProjectID)
				
				if Length(users) > 0
					$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Delete engineer', 'Responsible engineer', users, undefined, ProjectID)
				end
				
				result = .DeleteDisciplinesExtendedUser(prgCtx, undefined, DisciplineID, ProjectID)
				if !result.ok
					CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK)
					return result
				end
			end
			
			CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.COMMIT)
			return $KPODDM.ok()
		end
		
		// If user list is empty no need to check - we already deleted all
		if !(isFeature(data, 'users') && isDefined(data.users) && Length(data.users) > 0)
			CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.COMMIT)
			return $KPODDM.ok()
		end
		
		// Get new user list by current project
		List usersNew = {}
		for rec in data.users
			if rec.ProjectID == ProjectID
				usersNew = List.SetAdd(usersNew, rec.UserID)
			end
		end
		
		// Check delete users
		List usersDelete = {}
		for rec in users
			if rec in usersNew < 1
				usersDelete = List.SetAdd(usersDelete, rec)
			end
		end
		
		if Length(usersDelete) > 0
			
			$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Delete engineer', 'Responsible engineer', usersDelete, undefined, ProjectID)
			
			result = .DeleteDisciplinesExtendedUser(prgCtx, undefined, DisciplineID, ProjectID, usersDelete)
			if !result.ok
				CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK)
				return result
			end
		end
		
		List usersAdd = {}
		for rec in data.users
			result = .CreateDisciplinesExtendedUser(prgCtx, DisciplineID, rec.ProjectID, rec.UserID)
			if !result.ok
				CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK)
				return result
			end
			
			// Check add users
			if rec.UserID in users < 1
				usersAdd = List.SetAdd(usersAdd, rec.UserID)
			end
		end
		
		if Length(usersAdd) > 0
			$KPODDM.AuditUtils.Audit(prgCtx, 3, DisciplineID, 'Add engineer', 'Responsible engineer', undefined, usersAdd, ProjectID)
		end
		
		CAPI.EndTransaction(prgCtx.fDBConnect.fConnection, CAPI.COMMIT)
		return $KPODDM.ok()
	end
	
	//DisciplineEngineers
	function UpdateDisciplineEngineers(Object prgCtx, Integer ID, Integer LeadID, Integer GroupID, String SharedMail, String Engineers)
		if isUndefined(ID)
			return $KPODDM.err('Argument "ID" is required')
		end
	
		String query = 'update KPO_EDPM_DisciplineEngineers ' +
			'set Attr_LeadID = :A1, ' +
			'	Attr_GroupID = :A2, ' +
			'	Attr_SharedMail = :A3, ' +
			'	Attr_Engineers = :A4 ' +
			'where Attr_RecordID = :A5'
	
		List params = {
			LeadID,
			GroupID,
			$KPODDM.ifNULL(SharedMail, ''),
			$KPODDM.ifNULL(Engineers, ''),
			ID
		}
	
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.UpdateDisciplineEngineers", res.errMsg})
		end
	
		return $KPODDM.ok()
	end
	
	
	//DisciplinesExtendedProjects
	function Assoc CreateDisciplinesExtendedProject(Object prgCtx, Integer DisciplineID, Integer ProjectID)
		String sqlStr = 'merge KPO_DDM_DisciplineProjects as P '+
						'using (select :A1 as DisciplineID, :A2 as ProjectID) as S '+
						'	on  P.DisciplineID = S.DisciplineID and P.ProjectID = S.ProjectID '+
						'when not matched then '+
						'	insert (DisciplineID, ProjectID) values(S.DisciplineID, S.ProjectID); '
		Dynamic result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DisciplineID, ProjectID) // 1 - inserted, 0 - not inserted
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.CreateDisciplinesExtendedProject.Merge", Error.ErrorToString(result)})
		end
		return $KPODDM.ok()
	end
	
	function Assoc CreateDisciplinesExtendedProjects(Object prgCtx, List DisciplinesIDs, Integer ProjectID)
		// Check project and disciplines exists
		assoc res = $KPODDM.SQLUtils.recordsExists(prgCtx, "KPO_EDPM_ProjectNames", ProjectID)
		if !res.ok
			return res
		end
		if !res.value
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Project", res.missingValues})
		end
		res = $KPODDM.SQLUtils.recordsExists(prgCtx, "KPO_EDPM_DisciplineEngineers", DisciplinesIDs)
		if !res.ok
			return res
		end
		if !res.value
			return $KPODDM.err([KPODDM_ERROR.EntityValueNotFound], {"Discipline", res.missingValues})
		end
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err("Failed to start DB transaction")
		end
		integer DisciplineID
		for DisciplineID in DisciplinesIDs
			res = .CreateDisciplinesExtendedProject(prgCtx, DisciplineID, ProjectID)
			if !res.ok
				prgCtx.fDbConnect.EndTrans(false)
				return res
			end
		end
		
		return $KPODDM.ok(prgCtx.fDbConnect.EndTrans(true))
	end
	
	function Assoc DeleteDisciplinesExtendedProject(Object prgCtx, Integer ID = undefined, Integer DisciplineID = undefined, Integer ProjectID = undefined)
		CAPI.StartTransaction(prgCtx.fDBConnect.fConnection)
		
		String sqlStr
		Dynamic result
		
		//users
		if ( isDefined(ID) )
			sqlStr = 'delete from KPO_DDM_DisciplineProjectUsers where DisciplineProject = :A1'
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ID)
		elseif (isDefined(ProjectID) && isDefined(ProjectID))
			sqlStr = 	'delete from KPO_DDM_DisciplineProjectUsers where DisciplineProject = (' +
						'	Select TOP 1 ID from KPO_DDM_DisciplineProjects Where DisciplineID = :A1 and ProjectID = :A2 ' +
						')'
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DisciplineID, ProjectID)
		end
		if (isError(result))
			CAPI.EndTransaction( prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK )
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.DeleteDisciplinesExtendedProject.DeleteUsers", Error.ErrorToString(result)})
		end
		
		//project
		sqlStr = 'delete from KPO_DDM_DisciplineProjects where '
		if ( isDefined(ID) )
			sqlStr = sqlStr + ' ID = :A1'
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ID)
		elseif (isDefined(ProjectID) && isDefined(ProjectID))
			sqlStr = sqlStr + ' DisciplineID = :A1 and ProjectID = :A2'
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DisciplineID, ProjectID)
		else
			CAPI.EndTransaction( prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK )
			return $KPODDM.err([KPODDM_ERROR.RequiredOneOfFields], {"ID, ProjectID"})
		end
		if (isError(result))
			CAPI.EndTransaction( prgCtx.fDBConnect.fConnection, CAPI.ROLLBACK )
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.DeleteDisciplinesExtendedProject.DeleteProject", Error.ErrorToString(result)})
		end
		
		CAPI.EndTransaction( prgCtx.fDBConnect.fConnection, CAPI.COMMIT )
		return $KPODDM.ok()
	end
	
	//DisciplinesExtendedUsers
	function CreateDisciplinesExtendedUser(Object prgCtx, Integer DisciplineID, Integer ProjectID, Integer UserID)
		Dynamic result
		String sqlStr = 'merge KPO_DDM_DisciplineProjectUsers as P '+
						'using (select (Select TOP 1 ID from KPO_DDM_DisciplineProjects Where DisciplineID = :A1 and ProjectID = :A2) as DisciplineProject, :A3 as UserID) as S ' +
						'	on  P.DisciplineProject = S.DisciplineProject and P.UserID = S.UserID '+
						'when not matched then '+
						'	insert (DisciplineProject, UserID) values(S.DisciplineProject, S.UserID); '
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DisciplineID, ProjectID, UserID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.CreateDisciplinesExtendedUser.Merge", Error.ErrorToString(result)})
		end
		return $KPODDM.ok()
	end
	
	function Assoc DeleteDisciplinesExtendedUser(Object prgCtx, Integer ID = undefined, Integer DisciplineID = undefined, Integer ProjectID = undefined, List UserID = undefined)
		Dynamic result
		String sqlStr = 'delete from KPO_DDM_DisciplineProjectUsers where '
		if ( isDefined(ID) )
			sqlStr = sqlStr + ' ID = :A1'
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ID)
		elseif (isDefined(DisciplineID) && isDefined(ProjectID) && isDefined(UserID))
			sqlStr = sqlStr + 	' DisciplineProject = (' +
								'	Select TOP 1 ID from KPO_DDM_DisciplineProjects where DisciplineID = :A1 and ProjectID = :A2 ' +
								') and UserID in %1 '
			sqlStr = Str.Format(sqlStr, Str.SQLString(UserID))
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DisciplineID, ProjectID)
			//TODO create branch where userID is undefined
		elseif (isDefined(DisciplineID) && isDefined(ProjectID) )
			sqlStr = sqlStr + 	' DisciplineProject = (' +
								'	Select TOP 1 ID from KPO_DDM_DisciplineProjects where DisciplineID = :A1 and ProjectID = :A2 ' +
								') '
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DisciplineID, ProjectID)
		else
			return $KPODDM.err([KPODDM_ERROR.RequiredOneOfFields], {"ID, DisciplineID, ProjectID, UserID"})
		end
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.DeleteDisciplinesExtendedUser.Delete", Error.ErrorToString(result)})
		end
		return $KPODDM.ok()
	end
	
	

	//for ddm
	function Assoc GetDisciplinesForDDM(Object prgCtx, Integer DDMID, boolean sortColumns = true) 
		String query =	'Select DE.Attr_RecordID as DisciplineID, DE.Attr_LeadID as LeadID, DE.Attr_Discipline as DisciplineName, ' +
						'	DE.Attr_GroupID AS GroupID, DE.Attr_SharedMail as SharedMail, DE.Attr_Engineers as Engineers ' +
						'From KPO_DDM_Matrix D '+ 
						'Join KPO_EDPM_ProjectNames P on P.Attr_RecordID = D.ProjectID ' +
						'Join KPO_DDM_DisciplineProjects DP on DP.ProjectID = D.ProjectID ' + 
						'Join KPO_EDPM_DisciplineEngineers DE on DE.Attr_RecordID = DP.DisciplineID ' + // only to check that displines exists
						'Where D.ID = :A1 '
		list params = {DDMID}
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplinesForDDM.Select", res.errMsg})
		end
		
		if sortColumns
			List lst = {}
			Dynamic rec
			for rec in res.value
				lst = {@lst, Assoc.FromRecord(rec)}
			end
			res.value = lst
		end
	
		return $KPODDM.ok(res.value)
	end
	
	function Assoc GetDisciplinesIDsForDDM(Object prgCtx, Integer DDMID)
		assoc res = $KPODDM.DisciplinesExtendedUtils.GetDisciplinesForDDM(prgCtx, DDMID, /*sortColumns*/false)
		if (!res.ok)
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok(assoc{"disciplinesIDs": {}, "leadDisciplinesIDs": {}})
		end
		
		List disciplinesIDs = RecArray.ColumnToList(res.value, 'DisciplineID')
		disciplinesIDs = $KPODDM.cleanList(disciplinesIDs, RealType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		List leadDisciplinesIDs = RecArray.ColumnToList(res.value, 'LeadID')
		leadDisciplinesIDs = $KPODDM.cleanList(leadDisciplinesIDs, RealType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		return $KPODDM.ok(assoc{"disciplinesIDs": disciplinesIDs, "leadDisciplinesIDs": leadDisciplinesIDs})
	end
	
	function Assoc GetDisciplineUsersForProject(Object prgCtx, Integer DisciplineID, Integer ProjectID = undefined, Integer DDMID = undefined, Boolean includeGroup = true)
		
		//get regular users
		String query = 'Select DPU.UserID as users ' +
						'from KPO_DDM_DisciplineProjects as DP ' +
						'join KPO_EDPM_DisciplineEngineers as DE on DE.Attr_RecordID = DP.DisciplineID ' +
						'join KPO_DDM_DisciplineProjectUsers as DPU on DP.ID = DPU.DisciplineProject ' +
						'where DP.DisciplineID = :A1 '
		list params = {DisciplineID}
						
		if $KPODDM.isNotEmpty(ProjectID)
			query += ' and DP.ProjectID = :A2 '
			params = {@params, ProjectID}
		end
		if $KPODDM.isNotEmpty(DDMID)
			query += ' and DP.ProjectID = ( select TOP 1 ProjectID from KPO_DDM_Matrix where ID = :A3 ) '
			params = {@params, DDMID}
		end
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplineUsersForProject.SelectUsers", res.errMsg})
		end
		
		// TODO: Is this correct behavior when includeGroup = true and we do return from function anyway?
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok({})
		end
		List data = RecArray.ColumnToList(res.value, 'users')
		if ( includeGroup )
			//get users from KPO_EDPM_DisciplineEngineer.Attr_GroupID
			query = 	'with Recursive( ID, Name, Type ) as ( '+
						'	select k.ChildID, ku.Name, ku.Type '+
						'	from KUAFChildren as k '+
						'	join KUAF as ku on ku.ID = k.ChildID '+
						'	where k.ID = ( ' +
						'		select TOP 1 Attr_GroupID from KPO_EDPM_DisciplineEngineers where Attr_RecordID = :A1 ' +
						'	) '+
						' '+
						'	union all '+ 
						'	 '+
						'	select k.ChildID, ku.Name, ku.Type '+
						'	from Recursive r '+
						'	join KUAFChildren k on r.ID = k.ID '+
						'	join KUAF as ku on ku.ID = k.ChildID '+
						') '+ 
						'select distinct ID from Recursive where Type = 0'
			
			params = {DisciplineID}
			res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
			if !res.ok
				return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplineUsersForProject.SelectUsersFromGroup", res.errMsg})
			end
			data = List.SetUnion(data, RecArray.ColumnToList(res.value, 'ID'))
		end
		return $KPODDM.ok(data)
	end
	
	function Assoc HasUserAccessToAnyDiscipline(Object prgCtx, List disciplineIDs, Integer projectID, Integer userID)
		if $KPODDM.isEmpty(disciplineIDs) || Length(disciplineIDs) < 1
			return $KPODDM.ok(false)
		end
		if $KPODDM.isEmpty(projectID)
			return $KPODDM.err([KPODDM_ERROR.ArgumentEmpty], {"projectID"})
		end
		if $KPODDM.isEmpty(userID)
			return $KPODDM.err([KPODDM_ERROR.ArgumentEmpty], {"userID"})
		end
		
		// direct assignment in KPO_DDM_DisciplineProjectUsers
		String query = 'select top 1 1 as Found ' +
						'from KPO_DDM_DisciplineProjects as DP ' +
						'join KPO_EDPM_DisciplineEngineers as DE on DE.Attr_RecordID = DP.DisciplineID ' +
						'join KPO_DDM_DisciplineProjectUsers as DPU on DPU.DisciplineProject = DP.ID ' +
						'where DP.ProjectID = :A1 ' +
						'  and DPU.UserID = :A2 ' +
						'  and DP.DisciplineID in %1 '
		query = Str.Format(query, Str.SQLString(disciplineIDs))
		list params = {projectID, userID}
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return res
		end
		if $KPODDM.isNotEmpty(res.value)
			return $KPODDM.ok(true)
		end
	
		// access through Attr_GroupID -> KUAFChildren
		query = 	'with Recursive(DisciplineID, ID, Type) as ( ' +
					'	select de.Attr_RecordID, k.ChildID, ku.Type ' +
					'	from KPO_EDPM_DisciplineEngineers as de ' +
					'	join KUAFChildren as k on k.ID = de.Attr_GroupID ' +
					'	join KUAF as ku on ku.ID = k.ChildID ' +
					'	where de.Attr_RecordID in %1 ' +
					'	union all ' +
					'	select r.DisciplineID, k.ChildID, ku.Type ' +
					'	from Recursive r ' +
					'	join KUAFChildren as k on r.ID = k.ID ' +
					'	join KUAF as ku on ku.ID = k.ChildID ' +
					') ' +
					'select top 1 1 as Found ' +
					'from Recursive ' +
					'where Type = 0 ' +
					'  and ID = :A1 '
		query = Str.Format(query, Str.SQLString(disciplineIDs))
		params = {userID}
		res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return res
		end
		return $KPODDM.ok($KPODDM.isNotEmpty(res.value))
	end
	
	//utils
	function Assoc GetDisciplineExtended(Object prgCtx, Integer ID)
		Assoc res
		Dynamic result
		String sqlStr = 'Select Attr_RecordID as ID, Attr_Discipline As DisciplineName, Attr_Engineers as Engineers, Attr_SharedMail as SharedMail, ' +
						' Attr_LeadID as LeadID, Attr_GroupID as GroupID ' +
						'from KPO_EDPM_DisciplineEngineers ' +
						'where Attr_RecordID = :A1'
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplineExtended.SelectDiscipline", Error.ErrorToString(result)})
		end
		if (Length(result) < 1)
			return $KPODDM.err([KPODDM_ERROR.EntityNotFound], {"Discipline"})
		end
		res = Assoc.FromRecord(result[1])
		
		sqlStr = 'select ProjectID from KPO_DDM_DisciplineProjects where DisciplineID = :A1'
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplineExtended.SelectProjects", Error.ErrorToString(result)})
		end
		
		res.Projects = {}
		if ( Length(result) > 0)
			res.Projects = RecArray.ColumnToList(result, 'ProjectID')
		end
		sqlStr = 	'Select DPU.ID, DP.ProjectID, DPU.UserID ' +
					'from KPO_DDM_DisciplineProjects as DP ' +
					'join KPO_DDM_DisciplineProjectUsers as DPU on DPU.DisciplineProject = DP.ID ' +
					'where DisciplineID = :A1'
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplineExtended.SelectUsers", Error.ErrorToString(result)})
		end
		
		res.users = {}
		if (Length(result) > 0 )
			Dynamic rec 
			for rec in result
				res.users = {@res.users, Assoc.FromRecord(rec)}
			end
		end
		return $KPODDM.ok(res)
	end
	
	function Assoc GetDisciplinesExtended(Object prgCtx, Integer ProjectID = undefined)
		List res = {}
		Dynamic result 
		String sqlStr =	'Select DE.Attr_RecordID as ID, DE.Attr_Discipline as DisciplineName, DE.Attr_Engineers as Engineer, DE.Attr_SharedMail as SharedMail,  ' +
						'	DE.Attr_LeadID as LeadID, DE.Attr_GroupID as GroupID,  ' +
						'	string_agg(DP.ProjectID, '','' ) AS Projects '+
						'from KPO_EDPM_DisciplineEngineers as DE '+
						'left join KPO_DDM_DisciplineProjects as DP on DP.DisciplineID = DE.Attr_RecordID %1 '+
						'Group by DE.Attr_RecordID, DE.Attr_Discipline, DE.Attr_Engineers, DE.Attr_SharedMail, DE.Attr_LeadID, DE.Attr_GroupID '+ 
						'order by DE.Attr_RecordID '
		if ( isDefined(ProjectID) )
			sqlStr = Str.Format( sqlStr, ' and DP.ProjectID = :A1' )
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ProjectID)
		else
			sqlStr = Str.Format( sqlStr, ' ' )
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
		end
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplinesExtended.SelectProjects", Error.ErrorToString(result)})
		end
		
		if (Length(result) > 0)
 			Dynamic rec
 			for rec in result
 				Assoc tmp = Assoc.FromRecord(rec)
 				tmp.Projects = Str.Elements(tmp.Projects, ',')
 				res = {@res, tmp}
 				tmp = undefined
			end
		end
		
		sqlStr = 	'Select DPU.ID, DP.DisciplineID, DP.ProjectID, DPU.UserID ' +
					'from KPO_DDM_DisciplineProjects as DP ' +
					'join KPO_DDM_DisciplineProjectUsers as DPU on DPU.DisciplineProject = DP.ID %1 ' 
		if ( isDefined(ProjectID) )
			sqlStr = Str.Format( sqlStr, ' and DP.ProjectID = :A1' )
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ProjectID)
		else
			sqlStr = Str.Format( sqlStr, ' ' )
			result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
		end
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplinesExtended.SelectUsers", Error.ErrorToString(result)})
		end
		
		if (Length(result))
			Dynamic rec
			for rec in res
				Dynamic rec2
				for rec2 in result
					if ( rec.ID == rec2.DisciplineID)
						if (isFeature(rec, 'users'))
							rec.users = {@rec.users, Assoc{
								'ID' : rec2.ID,
								'ProjectID' : rec2.ProjectID,
								'UserID' : rec2.UserID
							}}
						else
							rec.users = { Assoc{
								'ID': rec2.ID,
								'ProjectID' : rec2.ProjectID,
								'UserID': rec2.UserID
							}}
						end
					end
				end
			end
		end
		
		return $KPODDM.ok(res) 
		/*
		 * 	Dynamic res =  { Assoc{
		 * 		'ID',
		 * 		'GroupID',
		 * 		'MailAddress',
		 * 		'Engineers',
		 * 		'users': {}
		 * 		'LeadDiscipline' : Assoc{
		 * 			'ID',
		 * 			'GroupID',
		 * 			'MailAddress',
		 * 			'Engineer',
		 * 			'users' : {}
		 * 		}		
		 * 	}} 
		 */
	end
	
	

	function Assoc GetDisciplineLeadEngineersForMatrix(Object prgCtx, Integer DDMID, Boolean needRE = false)
		List users = {}
		String sqlStr = 	'Select distinct '+
							'	case when DPU.UserID is null then DE.Attr_GroupID else DPU.UserID end as UserID, '+ 
							'	DP.DisciplineID as DisciplineID, '+ 
							'	case when DE.Attr_LeadID is null then 1	else 0 end as DLE,' +
							'	case when DPU.UserID is null then 1 else 0 end as isGroup '+
							'from KPO_DDM_DisciplineProjects as DP '+
							'join KPO_EDPM_DisciplineEngineers as DE on DE.Attr_RecordID = DP.DisciplineID '+ 
							'left join KPO_DDM_DisciplineProjectUsers as DPU on DP.ID = DPU.DisciplineProject '+ 
							'where DP.ProjectID = ( select TOP 1 ProjectID from KPO_DDM_Matrix where ID = :A1 ) ' +
							' and ( DPU.UserID is not null or DE.Attr_GroupID is not null ) '
		if (!needRE)
			sqlStr = sqlStr + ' and DE.Attr_LeadID is null '
		end
		Dynamic result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, DDMID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplineLeadEngineersForMatrix.Select", Error.ErrorToString(result)})
		end		
		users = RecArray.ColumnToList(result, 'UserID')
		Assoc retVal = $KPODDM.ok(users)
		retVal.rawData = result
		
		return retVal
	end
	
	function Assoc  GetDisciplinesExtendedByProject(Object prgCtx, Integer ProjectID)
		List res = {}
		Dynamic result
		if (!isDefined(ProjectID))
			return $KPODDM.err([KPODDM_ERROR.ArgumentEmpty], {"ProjectID"})
		end
		String sqlStr =	'Select DE.Attr_RecordID as ID, DE.Attr_Discipline as DisciplineName, DE.Attr_Engineers as Engineer, DE.Attr_SharedMail as SharedMail,  ' +
						'	DE.Attr_LeadID as LeadID, DE.Attr_GroupID as GroupID ' +
						'from KPO_EDPM_DisciplineEngineers as DE '+
						'join KPO_DDM_DisciplineProjects as DP on DP.DisciplineID = DE.Attr_RecordID ' +
						'Where DP.ProjectID = :A1 '
		result = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, ProjectID)
		if (isError(result))
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplinesExtendedByProject.Select", Error.ErrorToString(result)})
		end
		Dynamic rec
		for rec in result
			res = {@res, Assoc.FromRecord(rec)}
		end
		return $KPODDM.ok(res)
	end
	
	function Assoc CheckDisciplineExists(Object prgCtx, Integer ID)
		if isUndefined(ID)
			return $KPODDM.err('Argument "ID" is required')
		end
	
		String query = 'select ' +
			'	Attr_RecordID as ID, ' +
			'	Attr_LeadID as LeadID, ' +
			'	Attr_GroupID as GroupID, ' +
			'	Attr_SharedMail as MailAddress, ' +
			'	Attr_Engineers as Engineers ' +
			'from KPO_EDPM_DisciplineEngineers ' +
			'where Attr_RecordID = :A1'
	
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {ID})
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.CheckDisciplineExists.Select", res.errMsg})
		end
	
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err([KPODDM_ERROR.EntityNotFound], {"Discipline"})
		end
	
		return $KPODDM.ok(res.value[1])
	end
	
	/*
	 * Возвращает пользователей из группы дисциплины.
	 * Важно: метод раскрывает Attr_GroupID рекурсивно через KUAFChildren.
	 */
	function Assoc GetDisciplineGroupUsers(Object prgCtx, Integer DisciplineID)
		if $KPODDM.isEmpty(DisciplineID)
			return $KPODDM.err('DisciplineID is required')
		end

		String query = 	'with Recursive(ID, Name, Type) as ( ' +
						'	select k.ChildID, ku.Name, ku.Type ' +
						'	from KUAFChildren as k ' +
						'	join KUAF as ku on ku.ID = k.ChildID ' +
						'	where k.ID = ( ' +
						'		select top 1 Attr_GroupID ' +
						'		from KPO_EDPM_DisciplineEngineers ' +
						'		where Attr_RecordID = :A1 ' +
						'	) ' +
						'	union all ' +
						'	select k.ChildID, ku.Name, ku.Type ' +
						'	from Recursive as r ' +
						'	join KUAFChildren as k on r.ID = k.ID ' +
						'	join KUAF as ku on ku.ID = k.ChildID ' +
						') ' +
						'select distinct ID ' +
						'from Recursive ' +
						'where Type = 0'

		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {DisciplineID})
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"DisciplinesExtendedUtils.GetDisciplineGroupUsers.Select", res.errMsg})
		end

		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok({})
		end

		List users = RecArray.ColumnToList(res.value, 'ID')
		users = $KPODDM.cleanList(users, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)

		return $KPODDM.ok(users)
	end


	/*
	 * Получает EIS по DDMID.
	 * В текущей модели EIS = AuthorID матрицы DDM.
	 */
	function Assoc GetEISUserIDByDDMID(Object prgCtx, Integer DDMID)
		if $KPODDM.isEmpty(DDMID)
			return $KPODDM.err('DDMID is required')
		end

		String query = 	'select top 1 AuthorID as EISUserID ' +
						'from KPO_DDM_Matrix ' +
						'where ID = :A1'

		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {DDMID})
		if !res.ok
			return $KPODDM.err('Failed to get EIS user by DDMID. ' + res.errMsg)
		end

		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok(undefined)
		end

		Assoc rec = Assoc.FromRecord(res.value[1])
		return $KPODDM.ok(rec.EISUserID)
	end


	/*
	 * Собирает участников дисциплинарной задачи DDM:
	 * - Responsible Engineers текущей дисциплины;
	 * - Lead Discipline Engineers через Attr_LeadID;
	 * - группы текущей и lead-дисциплины;
	 * - shared mail;
	 * - EIS, если передан DDMID;
	 * - признаки роли currentPerformerID;
	 * - дедуплицированные списки получателей.
	 *
	 * Ключевое:
	 * - ResponsibleEngineer определяется только по прямому назначению в KPO_DDM_DisciplineProjectUsers.
	 * - Участие через группу возвращается отдельно и не смешивается с прямой ролью ResponsibleEngineer.
	 * - Один пользователь может одновременно быть ResponsibleEngineer и LeadDisciplineEngineer.
	 */
	function Assoc GetDDMDisciplineTaskParticipants(
		Object prgCtx,
		Integer ProjectID,
		Integer DisciplineID,
		Integer CurrentPerformerID = undefined,
		Integer DDMID = undefined,
		Boolean includeGroupsInRecipients = true,
		Boolean includeSharedMail = true
	)
		if $KPODDM.isEmpty(ProjectID) || $KPODDM.isEmpty(DisciplineID)
			return $KPODDM.err('ProjectID and DisciplineID are required')
		end
		
		// Проверяем, что дисциплина действительно привязана к проекту
		String query = 'select top 1 ID as DisciplineProjectID ' +
				'from KPO_DDM_DisciplineProjects ' +
				'where ProjectID = :A1 ' +
				'  and DisciplineID = :A2'

		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {ProjectID, DisciplineID})
		if !res.ok
			return $KPODDM.err('Failed to check discipline project relation. ' + res.errMsg)
		end

		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err('Discipline %1 is not assigned to project %2', {DisciplineID, ProjectID})
		end

		// Основные атрибуты текущей дисциплины и lead-дисциплины
		query = 	'select ' +
				'	de.Attr_RecordID as DisciplineID, ' +
				'	de.Attr_LeadID as LeadDisciplineID, ' +
				'	de.Attr_GroupID as GroupID, ' +
				'	de.Attr_SharedMail as SharedMail, ' +
				'	lde.Attr_GroupID as LeadGroupID, ' +
				'	lde.Attr_SharedMail as LeadSharedMail ' +
				'from KPO_EDPM_DisciplineEngineers as de ' +
				'left join KPO_EDPM_DisciplineEngineers as lde on lde.Attr_RecordID = de.Attr_LeadID ' +
				'where de.Attr_RecordID = :A1'

		res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {DisciplineID})
		if !res.ok
			return $KPODDM.err('Failed to get discipline metadata. ' + res.errMsg)
		end

		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err('Discipline %1 not found', DisciplineID)
		end

		Assoc meta = Assoc.FromRecord(res.value[1])

		Integer leadDisciplineID = meta.LeadDisciplineID
		Integer groupID = meta.GroupID
		Integer leadGroupID = meta.LeadGroupID

		// Responsible Engineers текущей дисциплины. Только прямые назначения, без группы
		res = .GetDisciplineUsersForProject(
			prgCtx,
			DisciplineID,
			ProjectID,
			/*DDMID*/undefined,
			/*includeGroup*/false
		)
		if !res.ok
			return res
		end

		List responsibleEngineers = res.value
		responsibleEngineers = $KPODDM.cleanList(responsibleEngineers, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)

		// Lead Discipline Engineers через Attr_LeadID
		List leadDisciplineEngineers = {}
		if $KPODDM.isNotEmpty(leadDisciplineID)
			res = .GetDisciplineUsersForProject(
				prgCtx,
				leadDisciplineID,
				ProjectID,
				/*DDMID*/undefined,
				/*includeGroup*/false
			)
			if !res.ok
				return res
			end

			leadDisciplineEngineers = res.value
			leadDisciplineEngineers = $KPODDM.cleanList(leadDisciplineEngineers, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		end

		// Пользователи группы текущей дисциплины
		List groupUsers = {}
		if $KPODDM.isNotEmpty(groupID)
			res = .GetDisciplineGroupUsers(prgCtx, DisciplineID)
			if !res.ok
				return res
			end
			groupUsers = res.value
		end

		// Пользователи группы lead-дисциплины
		List leadGroupUsers = {}
		if $KPODDM.isNotEmpty(leadDisciplineID) && $KPODDM.isNotEmpty(leadGroupID)
			res = .GetDisciplineGroupUsers(prgCtx, leadDisciplineID)
			if !res.ok
				return res
			end
			leadGroupUsers = res.value
		end

		// EIS через AuthorID матрицы, если известен DDMID
		Integer eisUserID = undefined
		if $KPODDM.isNotEmpty(DDMID)
			res = .GetEISUserIDByDDMID(prgCtx, DDMID)
			if !res.ok
				return res
			end
			eisUserID = res.value
		end

		Boolean isResponsibleEngineer = false
		Boolean isLeadDisciplineEngineer = false
		Boolean isDisciplineGroup = false
		Boolean isLeadDisciplineGroup = false
		Boolean isGroupMember = false
		Boolean isLeadGroupMember = false

		if $KPODDM.isNotEmpty(CurrentPerformerID)
			isResponsibleEngineer = CurrentPerformerID in responsibleEngineers > 0
			isLeadDisciplineEngineer = CurrentPerformerID in leadDisciplineEngineers > 0

			if $KPODDM.isNotEmpty(groupID)
				isDisciplineGroup = CurrentPerformerID == groupID
			end

			if $KPODDM.isNotEmpty(leadGroupID)
				isLeadDisciplineGroup = CurrentPerformerID == leadGroupID
			end

			isGroupMember = CurrentPerformerID in groupUsers > 0
			isLeadGroupMember = CurrentPerformerID in leadGroupUsers > 0
		end

		// Дедуплицированный список пользователей-получателей
		List recipientUserIDs = {}
		recipientUserIDs = List.SetUnion(recipientUserIDs, responsibleEngineers)
		recipientUserIDs = List.SetUnion(recipientUserIDs, leadDisciplineEngineers)

		if includeGroupsInRecipients
			recipientUserIDs = List.SetUnion(recipientUserIDs, groupUsers)
			recipientUserIDs = List.SetUnion(recipientUserIDs, leadGroupUsers)
		end

		if $KPODDM.isNotEmpty(eisUserID)
			recipientUserIDs = List.SetAdd(recipientUserIDs, eisUserID)
		end

		recipientUserIDs = $KPODDM.cleanList(recipientUserIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)

		// Shared mails отдельно от KUAF-пользователей
		List recipientSharedMails = {}
		if includeSharedMail
			if $KPODDM.isNotEmpty(meta.SharedMail)
				recipientSharedMails = List.SetAdd(recipientSharedMails, meta.SharedMail)
			end

			if $KPODDM.isNotEmpty(meta.LeadSharedMail)
				recipientSharedMails = List.SetAdd(recipientSharedMails, meta.LeadSharedMail)
			end
		end

		return $KPODDM.ok(Assoc{
			'ProjectID' : ProjectID,
			'DisciplineID' : DisciplineID,
			'CurrentPerformerID' : CurrentPerformerID,

			'ResponsibleEngineers' : responsibleEngineers,
			'LeadDisciplineID' : leadDisciplineID,
			'LeadDisciplineEngineers' : leadDisciplineEngineers,

			'GroupID' : groupID,
			'GroupUsers' : groupUsers,
			'SharedMail' : meta.SharedMail,

			'LeadGroupID' : leadGroupID,
			'LeadGroupUsers' : leadGroupUsers,
			'LeadSharedMail' : meta.LeadSharedMail,

			'EISUserID' : eisUserID,

			'IsResponsibleEngineer' : isResponsibleEngineer,
			'IsLeadDisciplineEngineer' : isLeadDisciplineEngineer,
			'IsDisciplineGroup' : isDisciplineGroup,
			'IsLeadDisciplineGroup' : isLeadDisciplineGroup,
			'IsGroupMember' : isGroupMember,
			'IsLeadGroupMember' : isLeadGroupMember,

			'RecipientUserIDs' : recipientUserIDs,
			'RecipientSharedMails' : recipientSharedMails
		})
	end
	
	function Assoc GetResponsibleEngineerProjects(Object prgCtx, Integer UserID)
		if $KPODDM.isEmpty(UserID)
			return $KPODDM.err('UserID is required')
		end
	
		String query = 	'select ' +
						'	dp.ProjectID, ' +
						'	p.Attr_Code as ProjectCode, ' +
						'	p.Attr_Description as ProjectName, ' +
						'	dp.DisciplineID, ' +
						'	de.Attr_Discipline as DisciplineName, ' +
						'	dp.ID as DisciplineProjectID, ' +
						'	dpu.UserID,' +
						'	k.Name as UserName ' +
						'from KPO_DDM_DisciplineProjectUsers dpu ' +
						'join KUAF k on k.ID = dpu.UserID ' +
						'join KPO_DDM_DisciplineProjects dp on dp.ID = dpu.DisciplineProject ' +
						'join KPO_EDPM_ProjectNames p on p.Attr_RecordID = dp.ProjectID ' +
						'join KPO_EDPM_DisciplineEngineers de on de.Attr_RecordID = dp.DisciplineID ' +
						'where dpu.UserID = :A1 ' +
						'order by p.Attr_Description, de.Attr_Discipline'

		return $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {UserID})
	end
	
	function Assoc ReplaceResponsibleEngineer(Object prgCtx, Integer DisciplineID, Integer ProjectID, Integer PreviousUserID, Integer NewUserID = undefined)	
		if $KPODDM.isEmpty(DisciplineID) || $KPODDM.isEmpty(ProjectID) || $KPODDM.isEmpty(PreviousUserID)
			return $KPODDM.err('DisciplineID, ProjectID and PreviousUserID are required')
		end
		
		if $KPODDM.isNotEmpty(NewUserID) && PreviousUserID == NewUserID
			return $KPODDM.err('PreviousUserID and NewUserID must be different')
		end
		
		Assoc res = $KPODDM.Utils.CheckUserExists(prgCtx, PreviousUserID)
		if !res.ok
			return res
		end
		
		if $KPODDM.isNotEmpty(NewUserID)
			res = $KPODDM.Utils.CheckUserExists(prgCtx, NewUserID)
			if !res.ok
				return res
			end
		end
		
		res = .GetDisciplineUsersForProject(prgCtx, DisciplineID, ProjectID, /*DDMID*/undefined, /*includeGroup*/false)
		if !res.ok
			return res
		end
		List currentUsers = res.value
		
		if PreviousUserID in currentUsers < 1
			return $KPODDM.err('Previous user %1 is not assigned to discipline %2 in project %3', {PreviousUserID, DisciplineID, ProjectID})
		end
		
		// delete only
		if $KPODDM.isEmpty(NewUserID)
			res = .DeleteDisciplinesExtendedUser(prgCtx, /*DisciplineProjectId*/undefined, DisciplineID, ProjectID, {PreviousUserID})
			if !res.ok
				return res
			end
			
			$KPODDM.AuditUtils.Audit(
				prgCtx,
				3, // ObjectType
				DisciplineID,
				'Delete engineer',
				'Responsible engineer',
				{PreviousUserID},
				undefined, // newData
				ProjectID
			)
			
			return $KPODDM.ok()
		end
		
		// if new user already assigned - only delete old one
		if NewUserID in currentUsers > 0
			res = .DeleteDisciplinesExtendedUser(prgCtx, /*DisciplineProjectId*/undefined, DisciplineID, ProjectID, {PreviousUserID})
			if !res.ok
				return res
			end
			
			$KPODDM.AuditUtils.Audit(
				prgCtx,
				3, // ObjectType
				DisciplineID,
				'Delete engineer',
				'Responsible engineer',
				{PreviousUserID},
				undefined, // newData
				ProjectID
			)
			
			return $KPODDM.ok()
		end
		
		res = .CreateDisciplinesExtendedUser(prgCtx, DisciplineID, ProjectID, NewUserID)
		if !res.ok
			return res
		end
		
		res = .DeleteDisciplinesExtendedUser(prgCtx, /*DisciplineProjectId*/undefined, DisciplineID, ProjectID, {PreviousUserID})
		if !res.ok
			return res
		end
		
		$KPODDM.AuditUtils.Audit(
			prgCtx,
			3, // ObjectType
			DisciplineID,
			'Delete engineer',
			'Responsible engineer',
			{PreviousUserID},
			undefined, // newData
			ProjectID
		)
		$KPODDM.AuditUtils.Audit(
			prgCtx,
			3, // ObjectType
			DisciplineID,
			'Add engineer',
			'Responsible engineer',
			undefined, // oldData
			{NewUserID},
			ProjectID
		)
		
		return $KPODDM.ok()
	end
	
	/*
	 * Возвращает список DisciplineID, доступных пользователю для редактирования.
	 *
	 * Логика поиска участия пользователя в дисциплине:
	 * - сначала проверяются direct Responsible Engineers из KPO_DDM_DisciplineProjectUsers;
	 * - если по DisciplineProject нет ни одного direct responsible, используется fallback-группа Attr_GroupID;
	 * - группа раскрывается через KUAFChildren, включая вложенные группы.
	 *
	 * Логика доступа:
	 * - DLE получает свою lead-дисциплину и дочерние дисциплины, где эта дисциплина указана как Attr_LeadID;
	 * - обычный engineer получает свои direct/fallback-дисциплины только при наличии активной задачи.
	 */
	function Assoc GetEngineerEditableDisciplinesByProject(Object prgCtx, Integer ProjectID, Integer UserID)
		if $KPODDM.isEmpty(ProjectID) || $KPODDM.isEmpty(UserID)
			return $KPODDM.err('ProjectID and UserID are required')
		end
		
		Assoc res = $KPODDM.DDMWorkUtils.HasActiveTaskForUser(prgCtx, ProjectID, UserID, $KPODDM.DDMWorkUtils.SelectingRolesOfDDMEngineersStepTypeName)
		if !res.ok
			return res
		end
		
		Integer hasActiveTask = res.value ? 1 : 0
		
		String query = 	'with P as ( ' +
						'	select ' +
						'		:A1 as ProjectID, ' +
						'		:A2 as UserID, ' +
						'		:A3 as HasActiveTask ' +
						'), ProjectDisciplines as ( ' +
						'	select ' +
						'		dp.ID as DisciplineProjectID, ' +
						'		dp.ProjectID, ' +
						'		dp.DisciplineID, ' +
						'		de.Attr_GroupID as GroupID ' +
						'	from P ' +
						'	join KPO_DDM_DisciplineProjects as dp on dp.ProjectID = P.ProjectID ' +
						'	join KPO_EDPM_DisciplineEngineers as de on de.Attr_RecordID = dp.DisciplineID ' +
						'), DirectResponsible as ( ' +
						'	select distinct ' +
						'		pd.ProjectID, ' +
						'		pd.DisciplineID, ' +
						'		''responsible'' as ParticipationSource ' +
						'	from P ' +
						'	join ProjectDisciplines as pd on pd.ProjectID = P.ProjectID ' +
						'	join KPO_DDM_DisciplineProjectUsers as dpu on dpu.DisciplineProject = pd.DisciplineProjectID ' +
						'	where dpu.UserID = P.UserID ' +
						'), GroupRecursive(DisciplineProjectID, ProjectID, DisciplineID, ID, Type) as ( ' +
						'	select ' +
						'		pd.DisciplineProjectID, ' +
						'		pd.ProjectID, ' +
						'		pd.DisciplineID, ' +
						'		k.ChildID, ' +
						'		ku.Type ' +
						'	from ProjectDisciplines as pd ' +
						'	join KUAFChildren as k on k.ID = pd.GroupID ' +
						'	join KUAF as ku on ku.ID = k.ChildID ' +
						'	where pd.GroupID is not null ' +
						' ' +
						'	union all ' +
						' ' +
						'	select ' +
						'		gr.DisciplineProjectID, ' +
						'		gr.ProjectID, ' +
						'		gr.DisciplineID, ' +
						'		k.ChildID, ' +
						'		ku.Type ' +
						'	from GroupRecursive as gr ' +
						'	join KUAFChildren as k on k.ID = gr.ID ' +
						'	join KUAF as ku on ku.ID = k.ChildID ' +
						'), GroupFallback as ( ' +
						'	select distinct ' +
						'		gr.ProjectID, ' +
						'		gr.DisciplineID, ' +
						'		''group'' as ParticipationSource ' +
						'	from P ' +
						'	join GroupRecursive as gr on gr.ProjectID = P.ProjectID ' +
						'	where gr.Type = 0 ' +
						'	  and gr.ID = P.UserID ' +
						'	  and not exists ( ' +
						'		select 1 ' +
						'		from KPO_DDM_DisciplineProjectUsers as dpu ' +
						'		where dpu.DisciplineProject = gr.DisciplineProjectID ' +
						'	  ) ' +
						'), UserBaseDisciplines as ( ' +
						'	select ProjectID, DisciplineID, ParticipationSource from DirectResponsible ' +
						'	union ' +
						'	select ProjectID, DisciplineID, ParticipationSource from GroupFallback ' +
						'), LeadDisciplines as ( ' +
						'	select distinct ' +
						'		ubd.ProjectID, ' +
						'		ubd.DisciplineID ' +
						'	from UserBaseDisciplines as ubd ' +
						'	where exists ( ' +
						'		select 1 ' +
						'		from KPO_DDM_DisciplineProjects as childDp ' +
						'		join KPO_EDPM_DisciplineEngineers as childDe on childDe.Attr_RecordID = childDp.DisciplineID ' +
						'		where childDp.ProjectID = ubd.ProjectID ' +
						'		  and childDe.Attr_LeadID = ubd.DisciplineID ' +
						'	) ' +
						'), ChildDisciplines as ( ' +
						'	select distinct ' +
						'		childDp.ProjectID, ' +
						'		childDp.DisciplineID ' +
						'	from UserBaseDisciplines as leadDisc ' +
						'	join KPO_DDM_DisciplineProjects as childDp on childDp.ProjectID = leadDisc.ProjectID ' +
						'	join KPO_EDPM_DisciplineEngineers as childDe on childDe.Attr_RecordID = childDp.DisciplineID ' +
						'	where childDe.Attr_LeadID = leadDisc.DisciplineID ' +
						'), DirectEditableWithTask as ( ' +
						'	select distinct ' +
						'		ubd.ProjectID, ' +
						'		ubd.DisciplineID ' +
						'	from UserBaseDisciplines as ubd ' +
						'	join P on P.ProjectID = ubd.ProjectID ' +
						'	where P.HasActiveTask = 1 ' +
						'), EditableDisciplines as ( ' +
						'	select DisciplineID from LeadDisciplines ' +
						'	union ' +
						'	select DisciplineID from ChildDisciplines ' +
						'	union ' +
						'	select DisciplineID from DirectEditableWithTask ' +
						') ' +
						'select distinct DisciplineID ' +
						'from EditableDisciplines ' +
						'order by DisciplineID'
		
		res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {ProjectID, UserID, hasActiveTask})
		if !res.ok
			return $KPODDM.err('Failed to get engineer editable disciplines by project. ' + res.errMsg)
		end
		
		List data = {}
		Dynamic rec
		for rec in res.value
			data = {@data, Assoc{
				'DisciplineID' : rec.DisciplineID
			}}
		end
		
		return $KPODDM.ok(data)
	end
	
	/*
	items = {
		Assoc{
		    'ProjectID' : 123,
		    'DisciplineID' : 456,
		    'PreviousUserID' : 1000,
		    'NewUserID' : 9999 // or undefined for remove
		}
	}
	*/
	function Assoc ReplaceResponsibleEngineers(Object prgCtx, List items)
		if $KPODDM.isEmpty(items)
			return $KPODDM.err('Items are required')
		end
		
		Assoc res = .ValidateReplaceResponsibleEngineersItems(items)
		if !res.ok
			return res
		end
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err('Failed to start DB transaction')
		end
		
		List processed
		Dynamic rec
		for rec in items
			res = .ReplaceResponsibleEngineer(prgCtx,
				rec.DisciplineID,
				rec.ProjectID,
				rec.PreviousUserID,
				rec.NewUserID
			)
			if !res.ok
				prgCtx.fDbConnect.EndTrans(false)
				return res
			end
			
			processed = {@processed, Assoc{
				'ProjectID' : rec.ProjectID,
				'DisciplineID' : rec.DisciplineID,
				'PreviousUserID' : rec.PreviousUserID,
				'NewUserID' : rec.NewUserID
			}}
		end
		
		prgCtx.fDbConnect.EndTrans(true)
		return $KPODDM.ok(processed)
	end
	
	function Assoc ValidateReplaceResponsibleEngineersItems(List items)
		if $KPODDM.isEmpty(items)
			return $KPODDM.err('Items are required')
		end
		
		Assoc uniqueKeys
		Dynamic rec
		for rec in items
			if $KPODDM.isEmpty(rec, 'DisciplineID') || $KPODDM.isEmpty(rec, 'ProjectID') || $KPODDM.isEmpty(rec, 'PreviousUserID')
				return $KPODDM.err('Each item must contain DisciplineID, ProjectID and PreviousUserID')
			end
			
			String key = Str.Format('%1|%2|%3', rec.ProjectID, rec.DisciplineID, rec.PreviousUserID)
			
			if Assoc.IsKey(uniqueKeys, key)
				return $KPODDM.err('Duplicate item found for ProjectID=%1, DisciplineID=%2, PreviousUserID=%3', {rec.ProjectID, rec.DisciplineID, rec.PreviousUserID})
			end
			
			uniqueKeys.(key) = true
		end
		
		return $KPODDM.ok()
	end
	
	function Void _test_GetDDMDisciplineTaskParticipants(dynamic res = undefined, object prgCtx = $SSCommon.Utils.getAdminPrgCtx())
		// 1
		res = .GetDDMDisciplineTaskParticipants(
			prgCtx,
			3,     // ProjectID
			94,    // DisciplineID: RMSH_Civil
			50506, // CurrentPerformerID: KubasS
			23,    // DDMID
			true, // includeGroupsInRecipients
			true // includeSharedMail
		)
//		EchoInfo($tst.FormatUtils.AssocToPrettyString(res.value))
		
		// 2.
		res = .GetDDMDisciplineTaskParticipants(
			prgCtx,
			50,       // ProjectID
			85,       // DisciplineID: DCC10
			11525417, // CurrentPerformerID: MorozM
			64,       // DDMID по ProjectID = 50
			true, // includeGroupsInRecipients
			true // includeSharedMail
		)
//		EchoInfo($tst.FormatUtils.AssocToPrettyString(res.value))

		// 3.
		res = .GetDDMDisciplineTaskParticipants(
			prgCtx,
			103,      // ProjectID
			162,      // DisciplineID: DDM_TEST_LEAD_DISC
			11525417, // MorozM, Lead Discipline Engineer and group member
			70,       // DDMID
			true, // includeGroupsInRecipients
			true // includeSharedMail
		)
//		EchoInfo($tst.FormatUtils.AssocToPrettyString(res.value))

		// 4.
		res = .GetDDMDisciplineTaskParticipants(
			prgCtx,
			103,      // ProjectID
			163,      // DisciplineID: DDM_TEST_RESP_DISC
			11525417, // MorozM, Lead Discipline Engineer and group member
			70,       // DDMID
			true, // includeGroupsInRecipients
			true // includeSharedMail
		)
//		EchoInfo($tst.FormatUtils.AssocToPrettyString(res.value))
		
		// 5.
		res = .GetDDMDisciplineTaskParticipants(
			prgCtx,
			103,      // ProjectID
			163,      // DisciplineID: DDM_TEST_RESP_DISC
			50506,    // KubasS, Responsible Discipline Engineer
			70,       // DDMID
			true, // includeGroupsInRecipients
			true // includeSharedMail
		)
//		EchoInfo($tst.FormatUtils.AssocToPrettyString(res.value))

		echo(res)
	end
	
	function Void _test(dynamic res = undefined, object prgCtx = $SSCommon.Utils.getAdminPrgCtx())
		EchoInfo('start test')
//		Assoc data = Assoc{
//			'Projects': {61,64},
//			'users' : {
//				Assoc{
//					'ProjectID' : 61,
//					'UserID' : 1000
//				}, Assoc{
//					'ProjectID' : 64,
//					'UserID' : 11525417
//				}
//			}
//		}
//	 	Dynamic result = .UpdateDisciplinesExtended(prgCtx,  155, data) //tested
		
//		Dynamic result = .GetDisciplinesForDDM(prgCtx,3) //tested
//	 	Dynamic result = .CreateDisciplinesExtendedProject( prgCtx, 156, 64) //tested
//		Dynamic result = .CreateDisciplinesExtendedUser( prgCtx,  156,  64,  11525417) //tested
//	 	Dynamic result = .DeleteDisciplinesExtendedUser(prgCtx, undefined, 156, 64, 100) //tested
//	 	Dynamic result = .DeleteDisciplinesExtendedProject( prgCtx,  3) //tested
//	 	Dynamic result = .DeleteDisciplinesExtendedProject( prgCtx,  undefined,  156 , 64 ) //teted
	 	
//	 	Dynamic result = .UpdateDisciplineEngineers() //TODO
//	 	Dynamic result = .GetDisciplinesIDsForDDM(prgCtx, 28)
		
		EchoInfo('end test')
	end
end
