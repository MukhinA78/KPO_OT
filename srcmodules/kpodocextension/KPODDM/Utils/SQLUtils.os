package KPODDM::Utils

public Object SQLUtils inherits KPODDM::KPODDMRoot

	public function assoc execSQL(object prgCtx, string sqlStr, boolean transaction = false, list params = undefined)
		if isUndefined(prgCtx) or isError(prgCtx)
			return $KPODDM.err("Program session is undefined")
		end
		
		integer startTime = Date.Tick()
		object dbConnect = prgCtx.fDbConnect
		CAPIConnect connect = dbConnect.fConnection

		if transaction
			if !dbConnect.StartTrans()
				return $KPODDM.err("Failed to start DB Transaction")
			end
		end

		dynamic dbResult = $KPODDM.isEmpty(params) ? CAPI.Exec(connect, sqlStr) : CAPI.Exec(connect, sqlStr, params)

		if transaction
			dbConnect.EndTrans(isNotError(dbResult))
		end

		if isError(dbResult)
			string errMsg = Error.ErrorToString(dbResult)

			if $KPODDM.isNotEmpty(connect, "Errors") && $KPODDM.ifNULL(CAPI.NumErrs(connect.Errors), 0) > 0
				CAPIErr errors = connect.Errors
				integer i
				errMsg += " DB Error: "
				for i = 1 to CAPI.NumErrs(errors)
					errMsg += CAPI.GetDetailAt(errors, i)
				end
			end
			
			errMsg += " Query: " + sqlStr
			
			if $KPODDM.isNotEmpty(params)
				errMsg += " Params: " + Str.SQLString(params)
			end

			return $KPODDM.err(errMsg)
		end

		return $KPODDM.ok(dbResult, assoc{"time": (Date.Tick() - startTime)/1000.0})
	end
	
	public function assoc getBindClauseFromList(string field, list args, list params = {}, string join = ' and', string clauseType = 'in', string postfix = '')
		if length(args) > 1000 //.fMAX_CLAUSE_SIZE
			return $KPODDM.err('Query list argument <%1> exceed max bindable clause size',field)
		end

		if isUndefined(params)
			params = {}
		end

		string clause
		if length(args) == 1
			params = {@params, args[1]}
			clause = Str.format("%1 %2 %3 :A%4%5", join, field, (Str.Lower(Str.trim(clauseType)) == 'not in' ? '!=' : '='), length(params), postfix)
		else
			integer i
			string a
			for i = 1 to length(args)
				params = {@params, args[i]}
				a += length(a) == 0 ? '' : ', '
				a += Str.format(':A%1', length(params))
			end

			clause = Str.format('%1 %2 %3 (%4)%5', join, field, clauseType, a, postfix)
		end
		return $KPODDM.ok(assoc{'params':params, 'clause':clause})
	end
	
	public function string getPagingClause(string source, integer limit = undefined, integer page = undefined)
		limit = $KPODDM.ifNULL(limit, 1)
		limit = (limit < 1) ? 10 : limit
		page = $KPODDM.ifNULL(page, 1)
		page = (page < 1) ? 1 : page
		
		Integer startRow = ( page - 1 ) * limit
		return Str.format(" %1 OFFSET %2 ROWS FETCH NEXT %3 ROWS ONLY ", source, startRow, limit)
	end
	
	public function string getTotalClause(string source)
		return Str.format("SELECT count(*) AS cnt FROM (%1) as all_data", source)
	end
	
	public function Assoc recordsExists(Object prgCtx, String tableName, Dynamic values, String targetColName = undefined)
	    values = $KPODDM.isList(values) ? values : {values}
		values = $KPODDM.cleanList(values, /*valueType*/undefined, /*uniqueOnly*/true, /*removeEmpty*/true)
	    
		targetColName = $KPODDM.ifNULL(targetColName, "Attr_RecordID")
	    
	    String query = 'select ' + targetColName + ' as target_value from ' + tableName + ' where ' + targetColName + ' in %1'
		query = Str.Format(query, Str.SQLString(values))
		
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"SQLUtils.RecordsExists", res.errMsg})
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok(false, assoc{"missingValues": values})
		end
		list resultValues = RecArray.ColumnToList(res.value, "target_value")
	    resultValues = $KPODDM.cleanList(resultValues, /*valueType*/undefined, /*uniqueOnly*/true, /*removeEmpty*/true)
		
	    boolean allValuesAreInteger = true
	    dynamic value
	    for value in values
	    	if !$KPODDM.isInteger(value)
	    		allValuesAreInteger = false
	    		break
	    	end
	    end
	    
	    if allValuesAreInteger
		    integer i
		    for i = 1 to length(resultValues)
		    	resultValues[i] = $KPODDM.Utils.convertValueToInteger(resultValues[i], /*force*/false).value
		    end
	    end
	    
	    list missingValues = $KPODDM.exceptList(values, resultValues)
	    
		return $KPODDM.isEmpty(missingValues) ? $KPODDM.ok(true) : $KPODDM.ok(false, assoc{"missingValues": missingValues})
	end

	/** метод позволяет сформировать рекурсивный запрос
	*   Принятые соглашения:
	*   1) полученный sql-код нужно добавлять к конструкции with
	*	2) в sourceFrom можно указать таблицу и условие where для которого выбираем, но нельзя указывать order
	*	3) в полученном результате нода со значением startClause будет всегда иметь hierarchy_level = 1, т.е. это отправная точка
	*	4) ancestors: false - запрос идет вглубь, true - берем родителей
	*/
	public function string getHierarchyClause(
		string sourceFrom,
		string nodeField,
		string parentField,
		string startClause,
		boolean ancestors = false,
		string args = ' * ',
		string orderBy = undefined
		)

		string clause = Str.Format("hierarchy_source as (SELECT %2 FROM %1),", sourceFrom, args)
		clause += "hierarchy_data as ("
		clause += Str.Format("SELECT distinct %1 as node_id, %2 as parent_id, 1 as hierarchy_level " +
							"  from hierarchy_source" +
							" where %3 " +
							"UNION ALL " +
							"select t.%1, t.%2, hierarchy_data.hierarchy_level + 1 " +
							"  from hierarchy_source t " +
							"  join hierarchy_data on " +
							( ancestors ? "hierarchy_data.parent_id = t.%1" : "hierarchy_data.node_id = t.%2") +
							(isDefined(orderBy) ? Str.format(' order by %1', orderBy) : '') +
							")",
				nodeField, parentField, startClause)
		return clause
	end
	
	public function string getIsNullClause(string fieldA, string fieldB = "''", string alias = "", string prefix = " ", string postfix = " ")
		if isUndefined(fieldA) or isUndefined(fieldB)
			return ""
		end
		string clause = Str.format("(%1, %2)", fieldA, fieldB)
		string operator = "ISNULL"
		
		alias = $KPODDM.isEmpty(alias) ? alias : Str.format(" as %1", alias)
		clause = Str.format("%1%2%3%4%5", prefix, operator, clause, alias, postfix)
		return clause
	end
end
