package KPODDM::Utils

public Object AuditUtils inherits KPODDM::KPODDMRoot
	
	private function Assoc BuildAuditContext(
		Object prgCtx,
		Integer ObjectType,
		Integer ObjectID,
		Integer ProjectID = undefined,
		Integer DDMID = undefined,
		Integer DocumentID = undefined,
		Integer DisciplineID = undefined
	)
		Assoc ctx = Assoc{
			'ProjectID': ProjectID,
			'DDMID': DDMID,
			'DocumentID': DocumentID,
			'DisciplineID': DisciplineID
		}
		
		String query
		Assoc res
		switch(ObjectType)
			case 1 //Matrix
				ctx.DDMID = ObjectID
		
				if isUndefined(ctx.ProjectID)
					query = 'select ProjectID from KPO_DDM_Matrix where ID = :A1'
					res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {ObjectID})
					if res.ok && $KPODDM.isNotEmpty(res.value)
						ctx.ProjectID = res.value[1].ProjectID
					end
				end
			end
			case 2 //Document
				ctx.DocumentID = ObjectID
				
				if isUndefined(ctx.DDMID) || isUndefined(ctx.ProjectID)
					query = 'select D.DDMID, M.ProjectID ' +
						'from KPO_DDM_Documents D ' +
						'left join KPO_DDM_Matrix M on D.DDMID = M.ID ' +
						'where D.ID = :A1'
					res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {ObjectID})
					if res.ok && $KPODDM.isNotEmpty(res.value)
						if isUndefined(ctx.DDMID)
							ctx.DDMID = res.value[1].DDMID
						end
						if isUndefined(ctx.ProjectID)
							ctx.ProjectID = res.value[1].ProjectID
						end
					end
				end
			end
			case 3 //Discipline
				ctx.DisciplineID = ObjectID
		
				if isUndefined(ctx.ProjectID) && isDefined(ctx.DDMID)
					query = 'select ProjectID from KPO_DDM_Matrix where ID = :A1'
					res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {ctx.DDMID})
					if res.ok && $KPODDM.isNotEmpty(res.value)
						ctx.ProjectID = res.value[1].ProjectID
					end
				end
			end
		end

		return ctx
	end
	
	public function void Audit(
		Object prgCtx,
		Integer ObjectType,
		Integer ObjectID,
		String Action,
		String Attr = undefined,
		Dynamic oldData = undefined,
		Dynamic newData = undefined,
		Integer ProjectID = undefined,
		Integer DDMID = undefined,
		Integer DocumentID = undefined,
		Integer DisciplineID = undefined
	)
		
		Assoc ctx = .BuildAuditContext(prgCtx, ObjectType, ObjectID, ProjectID, DDMID, DocumentID, DisciplineID)
		if isUndefined(ctx.DDMID) && (ObjectType == 1 || ObjectType == 2)
			$KPODDM.Logger.logWarning(
				"Audit, DDMID was not resolved. ObjectType: %OBJECTTYPE%, ObjectID: %OBJECTID%, Action: %ACTION%",
				assoc{"OBJECTTYPE": ObjectType, "OBJECTID": ObjectID, "ACTION": Action}
			)
		end
		
		Integer IsUserID = 0
		if ObjectType == 3 // Discipline
			if Attr == 'Group' || Attr == 'Responsible engineer' || Attr == 'Lead'
				IsUserID = 1
			end
		end
	
		String sqlStr = 'insert into KPO_DDM_AUDIT ' +
			'(ObjectID, ObjectType, Date, UserID, Action, AttrName, IsUserID, ProjectID, DDMID, DocumentID, DisciplineID, Value1, Value2) ' +
			'values (:A1, :A2, :A3, :A4, :A5, :A6, :A7, :A8, :A9, :A10, :A11, :A12, :A13) '
		
		Dynamic rec, res
		boolean unsupportedObjectType, unsupportedAction, checkResultAtEnd = true
		switch(ObjectType)
			case 1 // Matrix
				switch(Action)
	
					case 'Create'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							undefined,
							Web.ToJSON(newData)
						)
					end
	
					case 'Delete'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							Web.ToJSON(oldData),
							undefined
						)
					end
	
					case 'Change attribute'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							oldData,
							newData
						)
					end
					
					default
						unsupportedAction = true
					end
					
				end
			end
	
			case 2 // Document
				switch(Action)
	
					case 'Create'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							undefined,
							Web.ToJSON(newData)
						)
					end
	
					case 'Delete'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							Web.ToJSON(oldData),
							undefined
						)
					end
	
					case 'Change role'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							Web.ToJSON(oldData),
							Web.ToJSON(newData)
						)
					end
	
					case 'Delete attribute'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							oldData,
							undefined
						)
					end
	
					case 'Add attribute'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							undefined,
							newData
						)
					end
	
					case 'Change attribute'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							oldData,
							newData
						)
					end
					
					default
						unsupportedAction = true
					end
					
				end
			end
	
			case 3 // Discipline
				switch(Action)
	
					case 'Add engineer'
						if !$KPODDM.isList(newData) || $KPODDM.isEmpty(newData)
							$KPODDM.Logger.logError(
								"Audit, incorrect newData for audit action. ObjectType: %OBJECTTYPE%, ObjectID: %OBJECTID%, Action: %ACTION%, NewData: %NEWDATA%",
								assoc{"OBJECTTYPE": ObjectType, "OBJECTID": ObjectID, "ACTION": Action, "NEWDATA": newData}
							)
							return
						end
						
						for rec in newData
							res = CAPI.Exec(
								prgCtx.fDBConnect.fConnection,
								sqlStr,
								ObjectID,
								ObjectType,
								Date.Now(),
								prgCtx.fUserID,
								Action,
								Attr,
								IsUserID,
								ctx.ProjectID,
								ctx.DDMID,
								ctx.DocumentID,
								ctx.DisciplineID,
								undefined,
								rec
							)
							
							res = prgCtx.fDBConnect.CheckError(res)
							if !res.ok
								$KPODDM.Logger.logError("Audit, ErrorList: %ERRORLIST%", assoc{"ERRORLIST": res.ErrorList})
							end
						end
						
						checkResultAtEnd = false
					end
	
					case 'Delete engineer'
						if !$KPODDM.isList(oldData) || $KPODDM.isEmpty(oldData)
							$KPODDM.Logger.logError(
								"Audit, incorrect oldData for audit action. ObjectType: %OBJECTTYPE%, ObjectID: %OBJECTID%, Action: %ACTION%, oldData: %OLDDATA%",
								assoc{"OBJECTTYPE": ObjectType, "OBJECTID": ObjectID, "ACTION": Action, "OLDDATA": oldData}
							)
							return
						end
						
						for rec in oldData
							res = CAPI.Exec(
								prgCtx.fDBConnect.fConnection,
								sqlStr,
								ObjectID,
								ObjectType,
								Date.Now(),
								prgCtx.fUserID,
								Action,
								Attr,
								IsUserID,
								ctx.ProjectID,
								ctx.DDMID,
								ctx.DocumentID,
								ctx.DisciplineID,
								rec,
								undefined
							)
							
							res = prgCtx.fDBConnect.CheckError(res)
							if !res.ok
								$KPODDM.Logger.logError("Audit, ErrorList: %ERRORLIST%", assoc{"ERRORLIST": res.ErrorList})
							end
						end
						
						checkResultAtEnd = false
					end
	
					case 'Delete attribute'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							oldData,
							undefined
						)
					end
	
					case 'Add attribute'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							undefined,
							newData
						)
					end
	
					case 'Change attribute'
						res = CAPI.Exec(
							prgCtx.fDBConnect.fConnection,
							sqlStr,
							ObjectID,
							ObjectType,
							Date.Now(),
							prgCtx.fUserID,
							Action,
							Attr,
							IsUserID,
							ctx.ProjectID,
							ctx.DDMID,
							ctx.DocumentID,
							ctx.DisciplineID,
							oldData,
							newData
						)
					end
					
					default
						unsupportedAction = true
					end
					
				end
			end
			
			default
				unsupportedObjectType = true
			end
			
		end
		
		if unsupportedAction || unsupportedObjectType 
			$KPODDM.Logger.logError(
				"Audit, unsupported audit action. ObjectType: %OBJECTTYPE%, ObjectID: %OBJECTID%, Action: %ACTION%",
				assoc{"OBJECTTYPE": ObjectType, "OBJECTID": ObjectID, "ACTION": Action}
			)
			return
		end
		
		if checkResultAtEnd && isDefined(res)
			res = prgCtx.fDBConnect.CheckError(res)
			if !res.ok
				$KPODDM.Logger.logError("Audit, ErrorList: %ERRORLIST%", assoc{"ERRORLIST": res.ErrorList})
			end
		end
	end
	
	public function Assoc GetAuditList(Object prgCtx, Assoc pagination = undefined, Assoc filters = undefined, List order = undefined)
		string mainQuery = 'Select ' +
			'	A.ID as AuditID, ' +
			'	A.ObjectID, ' +
			'	A.ObjectType, ' +
			'	case A.ObjectType ' +
			'		when 1 then ''Matrix'' ' +
			'		when 2 then ''Document'' ' +
			'		when 3 then ''Discipline'' ' +
			'		else ''Unknown'' ' +
			'	end as ObjectTypeName, ' +
		
			'	A.DDMID, ' +
			'	A.ProjectID, ' +
			'	ProjectNames.Attr_Code as ProjectCode, ' +
			'	ProjectNames.Attr_Description as ProjectName, ' +
		
			'	M.ContractorID, ' +
			'	ContractorNames.Attr_Code as ContractorCode, ' +
			'	ContractorNames.Attr_Description as ContractorName, ' +
		
			'	M.ContractID, ' +
			'	Contracts.Attr_Code as ContractCode, ' +
			'	Contracts.Attr_Description as ContractName, ' +
		
			'	A.DocumentID, ' +
			'	Doc.DocumentNumber, ' +
			'	Doc.KPODocumentNumber, ' +
			'	Doc.Title as DocumentTitle, ' +
		
			'	A.DisciplineID, ' +
			'	Dis.Attr_Discipline as DisciplineName, ' +
			'	Dis.Attr_GroupID as GroupID, ' +
		
			'	A.UserID, ' +
			'	KU.Name as UserLogin, ' +
			'	isnull(KU.FirstName, '''') + '' '' + isnull(KU.LastName, '''') as UserName, ' +
		
			'	A.Action, ' +
			'	A.AttrName, ' +
			'	A.Date, ' +
			'	A.IsUserID, ' +
			'	A.Value1 as OldValueRaw, ' +
			'	A.Value2 as NewValueRaw ' +
		
		'from KPO_DDM_AUDIT A ' +
		
		'left join KPO_DDM_Matrix M ' +
			'	on A.DDMID = M.ID ' +
		
		'left join KPO_DDM_Documents Doc ' +
			'	on A.DocumentID = Doc.ID ' +
		
		'left join KPO_EDPM_DisciplineEngineers Dis ' +
			'	on A.DisciplineID = Dis.Attr_RecordID ' +
		
		'left join KPO_EDPM_ProjectNames ProjectNames ' +
			'	on A.ProjectID = ProjectNames.Attr_RecordID ' +
		
		'left join KPO_EDPM_SupplierNames ContractorNames ' +
			'	on M.ContractorID = ContractorNames.Attr_RecordID ' +
		
		'left join KPO_EDPM_PurchaseOrders Contracts ' +
			'	on M.ContractID = Contracts.Attr_RecordID ' +
		
		'left join KUAF KU ' +
			'	on A.UserID = KU.ID ' +
		
		'where 1=1 '
	
		List params
		if $KPODDM.isNotEmpty(filters)
		
			if $KPODDM.isNotEmpty(filters, 'AuditID')
				mainQuery += Str.Format(' and A.ID = :A%1 ', Length(params) + 1)
				params = {@params, filters.AuditID}
			end
		
			if $KPODDM.isNotEmpty(filters, 'ObjectType')
				mainQuery += Str.Format(' and A.ObjectType = :A%1 ', Length(params) + 1)
				params = {@params, filters.ObjectType}
			end
		
			if $KPODDM.isNotEmpty(filters, 'ObjectID')
				mainQuery += Str.Format(' and A.ObjectID = :A%1 ', Length(params) + 1)
				params = {@params, filters.ObjectID}
			end
		
			if $KPODDM.isNotEmpty(filters, 'DDMID')
				mainQuery += Str.Format(' and A.DDMID = :A%1 ', Length(params) + 1)
				params = {@params, filters.DDMID}
			end
			
			if $KPODDM.isNotEmpty(filters, 'ProjectID')
				mainQuery += Str.Format(' and coalesce(A.ProjectID, M.ProjectID) = :A%1 ', Length(params) + 1)
				params = {@params, filters.ProjectID}
			end
			
			if $KPODDM.isNotEmpty(filters, 'ContractorID')
				mainQuery += Str.Format(' and M.ContractorID = :A%1 ', Length(params) + 1)
				params = {@params, filters.ContractorID}
			end
			
			if $KPODDM.isNotEmpty(filters, 'ContractID')
				mainQuery += Str.Format(' and M.ContractID = :A%1 ', Length(params) + 1)
				params = {@params, filters.ContractID}
			end
			
			if $KPODDM.isNotEmpty(filters, 'DocumentID')
				mainQuery += Str.Format(' and A.DocumentID = :A%1 ', Length(params) + 1)
				params = {@params, filters.DocumentID}
			end
			
			if $KPODDM.isNotEmpty(filters, 'DisciplineID')
				mainQuery += Str.Format(' and A.DisciplineID = :A%1 ', Length(params) + 1)
				params = {@params, filters.DisciplineID}
			end
		
			if $KPODDM.isNotEmpty(filters, 'UserID')
				mainQuery += Str.Format(' and A.UserID = :A%1 ', Length(params) + 1)
				params = {@params, filters.UserID}
			end
		
			if $KPODDM.isNotEmpty(filters, 'Action')
				mainQuery += Str.Format(' and A.Action = :A%1 ', Length(params) + 1)
				params = {@params, filters.Action}
			end
		
			if $KPODDM.isNotEmpty(filters, 'AttrName')
				mainQuery += Str.Format(' and A.AttrName = :A%1 ', Length(params) + 1)
				params = {@params, filters.AttrName}
			end
		
			if $KPODDM.isNotEmpty(filters, 'Date')
				if $KPODDM.isAssoc(filters.('Date'))
		
					if $KPODDM.isNotEmpty(filters.('Date'), 'from')
						mainQuery += Str.Format(' and A.Date >= :A%1 ', Length(params) + 1)
						params = {@params, filters.('Date').from}
					end
		
					if $KPODDM.isNotEmpty(filters.('Date'), 'to')
						mainQuery += Str.Format(' and A.Date <= :A%1 ', Length(params) + 1)
						params = {@params, filters.('Date').('to')}
					end
		
				elseif $KPODDM.isNotEmpty(filters.('Date'))
					mainQuery += Str.Format(' and A.Date = :A%1 ', Length(params) + 1)
					params = {@params, filters.('Date')}
				end
			end
		
		end
		
		string query = mainQuery
		
		if $KPODDM.isNotEmpty(order)
			Assoc orderSqlFields = Assoc{
				'AuditID': 'A.ID',
				'ObjectID': 'A.ObjectID',
				'ObjectType': 'A.ObjectType',
				'ObjectTypeName': 'A.ObjectType',
			
				'DDMID': 'A.DDMID',
			
				'ProjectID': 'A.ProjectID',
				'ProjectCode': 'ProjectNames.Attr_Code',
				'ProjectName': 'ProjectNames.Attr_Description',
			
				'ContractorID': 'M.ContractorID',
				'ContractorCode': 'ContractorNames.Attr_Code',
				'ContractorName': 'ContractorNames.Attr_Description',
			
				'ContractID': 'M.ContractID',
				'ContractCode': 'Contracts.Attr_Code',
				'ContractName': 'Contracts.Attr_Description',
			
				'DocumentID': 'A.DocumentID',
				'DocumentNumber': 'Doc.DocumentNumber',
				'KPODocumentNumber': 'Doc.KPODocumentNumber',
				'DocumentTitle': 'Doc.Title',
			
				'DisciplineID': 'A.DisciplineID',
				'DisciplineName': 'Dis.Attr_Discipline',
			
				'UserID': 'A.UserID',
				'UserLogin': 'KU.Name',
				'UserName': 'isnull(KU.FirstName, '''') + '' '' + isnull(KU.LastName, '''')',
			
				'Action': 'A.Action',
				'AttrName': 'A.AttrName',
				'Date': 'A.Date'
			}
			
			List orderParts
			Dynamic orderItem
		
			for orderItem in order
				continueif !$KPODDM.isAssoc(orderItem) || $KPODDM.isEmpty(orderItem, 'field') || $KPODDM.isEmpty(orderItem, 'direction')
		
				String orderField = orderItem.field
				continueif isUndefined(orderSqlFields.(orderField))
		
				String orderDirection = Str.Upper(orderItem.direction)
				continueif !(orderDirection == 'ASC' || orderDirection == 'DESC')
		
				orderParts = {@orderParts, orderSqlFields.(orderField) + ' ' + orderDirection}
			end
		
			if Length(orderParts) > 0
				query += ' Order by ' + Str.Join(orderParts, ', ')
			else
				query += ' Order by A.ID asc '
			end
		else
			query += ' Order by A.ID asc '
		end
		
		Boolean usePaging
		if $KPODDM.isNotEmpty(pagination)
			usePaging = true
			query = $KPODDM.SQLUtils.getPagingClause(query, pagination.pageSize, pagination.pageNumber)
		end
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"AuditUtils.GetAuditList", res.errMsg})
		end
		recarray auditData = res.value
		RecArray.AddField(auditData, {"OldValue", "NewValue"})
		
		Assoc kuafCache = Assoc{}
		record r
		for r in auditData
			r.OldValue = .BuildAuditValueForResponse(prgCtx, r.OldValueRaw, r.IsUserID, kuafCache)
			r.NewValue = .BuildAuditValueForResponse(prgCtx, r.NewValueRaw, r.IsUserID, kuafCache)
	
		end
	
		assoc retVal = $KPODDM.ok(assoc{'data': auditData})
	
		if usePaging
			String totalQuery = $KPODDM.SQLUtils.getTotalClause(mainQuery)
			res = $KPODDM.SQLUtils.execSQL(prgCtx, totalQuery, false, params)
			if !res.ok
				return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"AuditUtils.GetAuditList", res.errMsg})
			end
	
			retVal.value.totalCount = res.value[1].cnt
			retVal.value.pageNumber = pagination.pageNumber
			retVal.value.pageSize = pagination.pageSize
		else
			retVal.value.totalCount = Length(retVal.value.data)
		end
	
		return retVal
	end
	
	private function Dynamic BuildAuditValueForResponse(Object prgCtx, Dynamic value, Integer isUserID, Assoc kuafCache)
		if isUndefined(value)
			return value
		end

		if isUserID == 1 // Простое значение, которое целиком является KUAF ID
			return .GetAuditKuafValueForResponse(prgCtx, value, kuafCache)
		end

		if $KPODDM.isString(value) // Потенциально комплексное значение, сохранённое как JSON-строка
			dynamic jsonValue = $KPODDM.fromJSON(value)

			if $KPODDM.isNotEmpty(jsonValue)
				Dynamic preparedValue = .BuildAuditComplexValueForResponse(prgCtx, jsonValue, kuafCache)
				return Web.ToJSON(preparedValue)
			end
		end

		// Fallback
		if $KPODDM.isAssoc(value) || $KPODDM.isList(value)
			Dynamic preparedValue = .BuildAuditComplexValueForResponse(prgCtx, value, kuafCache)
			return Web.ToJSON(preparedValue)
		end

		return value
	end

	private function Dynamic BuildAuditComplexValueForResponse(Object prgCtx, Dynamic value, Assoc kuafCache)
		Dynamic key, item

		if $KPODDM.isAssoc(value)
			Assoc result = Assoc{}

			for key in Assoc.Keys(value)
				result.(key) = value.(key)

				if .IsAuditKuafField(key)
					if $KPODDM.isNotEmpty(value.(key))
						// result.(key + 'Display') = .GetAuditKuafValueForResponse(prgCtx, value.(key), kuafCache)
						result.(key) = .GetAuditKuafValueForResponse(prgCtx, value.(key), kuafCache)
					end
				elseif $KPODDM.isAssoc(value.(key)) || $KPODDM.isList(value.(key))
					result.(key) = .BuildAuditComplexValueForResponse(prgCtx, value.(key), kuafCache)
				end
			end

			return result
		end

		if $KPODDM.isList(value)
			List resultList = {}

			for item in value
				resultList = {@resultList, .BuildAuditComplexValueForResponse(prgCtx, item, kuafCache)}
			end

			return resultList
		end

		return value
	end

	private function Boolean IsAuditKuafField(String fieldName)
		if isUndefined(fieldName)
			return false
		end

		String normalizedFieldName = Str.Upper(fieldName)

		List kuafFields = {
			'USERID',
			'AUTHORID',
			'LEADID',
			'GROUPID',
			'LEADERID',
			'INITKUAFID',
			'LEAD',
			'GROUP',
			'RESPONSIBLE ENGINEER'
		}

		return normalizedFieldName in kuafFields > 0
	end

	private function Dynamic GetAuditKuafValueForResponse(Object prgCtx, Dynamic value, Assoc kuafCache)
		Integer kuafId

		if isUndefined(value)
			return value
		end

		if !$KPODDM.isInteger(value)
			Assoc intRes = $KPODDM.Utils.convertValueToInteger(value)
			if !intRes.ok
				return value
			end

			kuafId = intRes.value
		else
			kuafId = value
		end

		String cacheKey = Str.ValueToString(kuafId)

		if isDefined(kuafCache.(cacheKey))
			return kuafCache.(cacheKey)
		end

		Assoc kuafRes = $KPODDM.Utils.getKuafRecordDefinition(prgCtx, kuafId, false)
		if kuafRes.ok && isDefined(kuafRes.value.name_formatted)
			kuafCache.(cacheKey) = kuafRes.value.name_formatted
			return kuafCache.(cacheKey)
		end

		kuafCache.(cacheKey) = value
		return value
	end
	
	private function void _test(Object prgCtx = $sscommon.Utils.getAdminPrgCtx(), dynamic res = undefined)
		Assoc pagination = Assoc{'pageSize': 5, 'pageNumber': 1}
		Assoc filters = Assoc{'ObjectType': 2, 'Action': 'Change attribute'}
		res = .GetAuditList(prgCtx, pagination, filters)
		echo(res)
	end
end
