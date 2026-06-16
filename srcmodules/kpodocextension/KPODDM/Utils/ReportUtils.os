package KPODDM::Utils

public Object ReportUtils inherits KPODDM::KPODDMRoot

	String GetCurrentDDMsQuery = `
		select
		    p.Attr_Description as ProjectName,
		    s.Attr_Description as Contractor,
		    m.Date as DDMStartDate,
		    max(t.DueDate) as PlannedCompletionDate,
		    case
		        when max(t.DueDate) is null then null
		        else datediff(day, cast(getdate() as date), max(t.DueDate))
		    end as DaysRemainingOrOverdue,
		    ms.Attr_Code as CurrentStatus,
		    case
		        when count(t.TaskID) = 0 then cast(0 as decimal(5,2))
		        else cast(
		            100.0 * sum(case when t.TaskStatus = N'completed' then 1 else 0 end) / count(t.TaskID)
		            as decimal(5,2)
		        )
		    end as CompletionByDisciplinePercent
		from KPO_DDM_Matrix m
		left join KPO_EDPM_ProjectNames p
		    on p.Attr_RecordID = m.ProjectID
		left join KPO_EDPM_SupplierNames s
		    on s.Attr_RecordID = m.ContractorID
		left join KPO_DDM_MatrixStatuses ms
		    on ms.Attr_RecordID = m.Status
		left join KPO_DDM_WF_Tasks t
		    on t.DDMID = m.ID
		where ms.Attr_Code in (N'In Progress', N'Awaiting Approval')
		group by
		    m.ID,
		    p.Attr_Description,
		    s.Attr_Description,
		    m.Date,
		    ms.Attr_Code
	`
	
	function assoc GetCurrentDDMs(Object prgCtx, Assoc pagination = undefined)
		string mainQuery = .GetCurrentDDMsQuery
		string query = mainQuery + ' order by m.ID desc'
		
		if $KPODDM.isNotEmpty(pagination)
			pagination.totalQuery = $KPODDM.SQLUtils.getTotalClause(mainQuery)
		end
		return .getReportData(prgCtx, query, {}, pagination)
	end
	
	String GetDisciplineCompletionChartQuery = `
		select
		    de.Attr_RecordID as DisciplineID,
		    de.Attr_Discipline as DisciplineName,
		    case
		        when count(t.TaskID) = 0 then cast(0 as decimal(5,2))
		        else cast(
		            100.0 * sum(case when t.TaskStatus = N'completed' then 1 else 0 end) / count(t.TaskID)
		            as decimal(5,2)
		        )
		    end as CompletionPercent,
		    case
		        when count(t.TaskID) = 0 then 1
		        when sum(case when t.TaskStatus = N'completed' then 1 else 0 end) = 0 then 1
		        else 0
		    end as IsZeroCompletion,
		    case
		        when sum(case when t.TaskStatus = N'overdue' then 1 else 0 end) > 0 then 1
		        else 0
		    end as HasOverdue
		from KPO_DDM_DisciplineProjects dp
		inner join KPO_EDPM_DisciplineEngineers de
		    on de.Attr_RecordID = dp.DisciplineID
		left join KPO_DDM_WF_Tasks t
		    on t.DisciplineID = dp.DisciplineID
		where 1=1
			%1
		group by
		    de.Attr_RecordID,
		    de.Attr_Discipline
	`
	
	function assoc GetDisciplineCompletionChart(Object prgCtx, Assoc pagination = undefined, Assoc filters = undefined)
		List params = {}
		string mainQuery = .GetDisciplineCompletionChartQuery
		
		if $KPODDM.isNotEmpty(filters)
			if ( isFeature(filters, 'DDMID') && isDefined(filters.DDMID) )
				mainQuery = Str.Format(mainQuery, ' and t.DDMID = :A1 ')
				params = {@params, filters.DDMID}
			end
		else
			mainQuery = Str.Format(mainQuery, '')
		end
		
		string query = mainQuery + ' order by de.Attr_Discipline'
		
		if $KPODDM.isNotEmpty(pagination)
			pagination.totalQuery = $KPODDM.SQLUtils.getTotalClause(mainQuery)
		end
		
		return .getReportData(prgCtx, query, params, pagination)
	end
	
	String GetDDMsDueSoonQuery = `
		with CandidateTasks as (
		    select
		        m.ID as DDMID,
		        p.Attr_Description as ProjectName,
		        t.TaskID,
		        t.DueDate,
		        datediff(day, cast(getdate() as date), t.DueDate) as DaysRemainingOverdue,
		        t.TaskLink,
		        row_number() over (
		            partition by m.ID
		            order by
		                case
		                    when datediff(day, cast(getdate() as date), t.DueDate) < 0 then 0
		                    else 1
		                end,
		                t.DueDate asc,
		                t.TaskID asc
		        ) as rn
		    from KPO_DDM_Matrix m
		    inner join KPO_EDPM_ProjectNames p
		        on p.Attr_RecordID = m.ProjectID
		    inner join KPO_DDM_MatrixStatuses ms
		        on ms.Attr_RecordID = m.Status
		    inner join KPO_DDM_WF_Tasks t
		        on t.DDMID = m.ID
		    where
		        ms.Attr_Code in (N'In Progress', N'Awaiting Approval')
		        and t.TaskLink is not null
		        and datediff(day, cast(getdate() as date), t.DueDate) <= :A1 
		)
		%1
		from CandidateTasks
		where rn = 1
	`
	
	function assoc GetDDMsDueSoon(Object prgCtx, Assoc filters, Assoc pagination = undefined)
		string mainQuery = .GetDDMsDueSoonQuery
		list params = {filters.ndays}
		
		string query = Str.Format(mainQuery, 'select DDMID, ProjectName, DueDate, DaysRemainingOverdue, TaskLink')
		query += ' order by DaysRemainingOverdue, DueDate asc, DDMID asc'
		
		if $KPODDM.isNotEmpty(pagination)
			pagination.totalQuery = Str.Format(mainQuery, 'select count(*) AS cnt')
		end
		return .getReportData(prgCtx, query, params, pagination)
	end
	
	String GetCurrentWorkloadByDisciplineQuery = `
		select
		    de.Attr_RecordID as DisciplineID,
		    de.Attr_Discipline as DisciplineName,
		    sum(case when t.TaskStatus = N'not_assigned' then 1 else 0 end) as UnassignedTasks,
			sum(case when t.TaskStatus in (N'assigned') then 1 else 0 end) as AssignedNotCompletedTasks,
		    sum(case when t.TaskStatus = N'completed' then 1 else 0 end) as CompletedTasks,
			sum(case when t.TaskStatus = N'overdue' then 1 else 0 end) as OverdueTasks,
		    count(t.TaskID) as TotalTasks
		from KPO_DDM_Matrix m
		inner join KPO_DDM_WF_Tasks t
		    on t.DDMID = m.ID
		inner join KPO_EDPM_DisciplineEngineers de
		    on de.Attr_RecordID = t.DisciplineID
		inner join KPO_DDM_DisciplineProjects dp
		    on dp.DisciplineID = de.Attr_RecordID
		   and dp.ProjectID = m.ProjectID
		where 1 = 1
	`
	
	function assoc GetCurrentWorkloadByDiscipline(Object prgCtx, Assoc filters = undefined, Assoc pagination = undefined)
		string mainQuery = .GetCurrentWorkloadByDisciplineQuery
		
		list params = {}
		if $KPODDM.isNotEmpty(filters)
			if $KPODDM.isNotEmpty(filters, 'ProjectID')
				mainQuery += Str.Format(' and m.ProjectID = :A%1 ', Length(params) + 1)
				params = {@params, filters.ProjectID}
			end
			
			if $KPODDM.isNotEmpty(filters, 'ContractorID')
				mainQuery += Str.Format(' and m.ContractorID = :A%1 ', Length(params) + 1)
				params = {@params, filters.ContractorID}
			end
			
			if $KPODDM.isNotEmpty(filters, 'ContractID')
				mainQuery += Str.Format(' and m.ContractID = :A%1 ', Length(params) + 1)
				params = {@params, filters.ContractID}
			end
			
			if $KPODDM.isNotEmpty(filters, 'DisciplineID')
				mainQuery += Str.Format(' and de.Attr_RecordID = :A%1 ', Length(params) + 1)
				params = {@params, filters.DisciplineID}
			end
			
			if $KPODDM.isNotEmpty(filters, 'DDMID')
				mainQuery += Str.Format(' and m.ID = :A%1 ', Length(params) + 1)
				params = {@params, filters.DDMID}
			end
			
			if $KPODDM.isNotEmpty(filters, 'TaskStatus')
				mainQuery += Str.Format(' and t.TaskStatus = :A%1 ', Length(params) + 1)
				params = {@params, filters.TaskStatus}
			end
			
			if $KPODDM.isNotEmpty(filters, 'Date') // Creation date
				if $KPODDM.isNotEmpty(filters.Date, 'from')
					mainQuery += Str.Format(' and m.Date > :A%1 ', Length(params) + 1)
					params = {@params, filters.Date.from}
				end
				
				if $KPODDM.isNotEmpty(filters.Date, 'to')
					mainQuery += Str.Format(' and m.Date < :A%1 ', Length(params) + 1)
					params = {@params, filters.Date.('to')}
				end
			end
		end
		
		mainQuery += ' group by de.Attr_RecordID, de.Attr_Discipline'
		
		String query = mainQuery + ' order by de.Attr_Discipline'
		
		if $KPODDM.isNotEmpty(pagination)
			pagination.totalQuery = $KPODDM.SQLUtils.getTotalClause(mainQuery)
		end
		
		return .getReportData(prgCtx, query, params, pagination)
	end
	
	function assoc getReportData(Object prgCtx, String query, list params = {}, Assoc pagination = undefined)
		if $KPODDM.isNotEmpty(pagination)
			query = $KPODDM.SQLUtils.getPagingClause(query, pagination.pageSize, pagination.pageNumber)
		end

		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"ReportUtils.GetReportData", res.errMsg})
		end
		assoc retVal = $KPODDM.ok(assoc{'data': $KPODDM.Utils.unifyRECArray(res.value)})
		
		if $KPODDM.isNotEmpty(pagination)
			res = $KPODDM.SQLUtils.execSQL(prgCtx, pagination.totalQuery, false, params)
			if !res.ok
				return $KPODDM.err([KPODDM_ERROR.SqlExecutionFailed], {"ReportUtils.GetReportData", res.errMsg})
			end
			retVal.value.totalCount = res.value[1].cnt
			retVal.value.pageNumber = pagination.pageNumber
			retVal.value.pageSize = pagination.pageSize
		else
			retVal.value.totalCount = Length(retVal.value.data)
		end
		
		return retVal
	end
	
	Assoc headerStyleProps = Assoc{
		'border': Assoc{
			'around': 1,
			'color': 'BLACK'
		},
		'align': 'center',
		'valign': 'center',
		'wrap': true,
		'font': Assoc{
			'bold': true,
			'size': 10,
			'font-family': 'Arial'
		}
	}
	
	Assoc dataStyleProps = Assoc{
		'border': Assoc{
			'around': 1,
			'color': 'BLACK'
		},
		'wrap': false,
		'font': Assoc{
			'size': 10,
			'font-family': 'Arial'
		}
	}
	
	public function Assoc generateExcelReportFile(String path, RecArray data, String sheetName = undefined)
		sheetName = $KPODDM.ifNULL(sheetName, 'Report')
		if Length(sheetName) > 31
			sheetName = sheetName[1:31]
		end
	
		Object ExcelWorkbook = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelWorkbook)
	
		Assoc res = ExcelWorkbook.createWorkbook()
		if !res.ok
			return .finalizeResult(res, ExcelWorkbook)
		end
	
		res = ExcelWorkbook.createSheet(sheetName)
		if !res.ok
			return .finalizeResult(res, ExcelWorkbook)
		end
	
		List dataColumns = RecArray.FieldNames(data)
		if Length(dataColumns) == 0 // Create empty file w/o columns if columns length is zero
			res = ExcelWorkbook.saveWorkbookToFile(path)
			return .finalizeResult(res, ExcelWorkbook)
		end
	
		// Title style
		res = ExcelWorkbook.createCellStyle(.headerStyleProps)
		if !res.ok
			return .finalizeResult(res, ExcelWorkbook)
		end
		Dynamic headerStyle = res.style
	
		// Data style
		res = ExcelWorkbook.createCellStyle(.dataStyleProps)
		if !res.ok
			return .finalizeResult(res, ExcelWorkbook)
		end
		Dynamic dataStyle = res.style
		
		// Add title
		Integer col
		for col = 1 to Length(dataColumns)
			res = ExcelWorkbook.setCellValue(0, 0, col - 1, .normalizeExcelValue(dataColumns[col]))
			if !res.ok
				return .finalizeResult(res, ExcelWorkbook)
			end
	
			res = ExcelWorkbook.setCellStyle(0, 0, col - 1, headerStyle)
			if !res.ok
				return .finalizeResult(res, ExcelWorkbook)
			end
		end
		
		res = ExcelWorkbook.setRowHeight(0, 1, 500)
		if !res.ok
			return .finalizeResult(res, ExcelWorkbook)
		end
		
		// Add data
		Integer row
		for row = 1 to Length(data)
			for col = 1 to Length(dataColumns)
				res = ExcelWorkbook.setCellValue(0, row, col - 1, .normalizeExcelValue(data[row][col]))
				if !res.ok
					return .finalizeResult(res, ExcelWorkbook)
				end
				
				res = ExcelWorkbook.setCellStyle(0, row, col - 1, dataStyle)
				if !res.ok
					return .finalizeResult(res, ExcelWorkbook)
				end
			end
		end
		
		// Autowidth
		for col = 1 to Length(dataColumns)
			res = ExcelWorkbook.autoSizeColumn(0, col - 1)
			if !res.ok
				return .finalizeResult(res, ExcelWorkbook)
			end
		end
		
		// Pin first row
		res = ExcelWorkbook.freezePane(0, 0, 1)
		if !res.ok
			return .finalizeResult(res, ExcelWorkbook)
		end
		
		return .finalizeResult(ExcelWorkbook.saveWorkbookToFile(path), ExcelWorkbook)
	end
	
	function finalizeResult(Assoc res, Object obj = Undefined)
		if $KPODDM.isNotEmpty(obj)
			OS.Delete(obj)
		end
		if !res.ok
			res.errMsg = $KPODDM.err([KPODDM_ERROR.FileGenerationFailed], {"ReportUtils.generateExcelReportFile", res.errMsg})
		end
		return res
	end
	
	private function Dynamic normalizeExcelValue(Dynamic value)
		if $KPODDM.isEmpty(value)
			return ''
		end
		if $KPODDM.isString(value)
			return (Str.Trim(value) == 'null') ? '' : value
		end
		if $KPODDM.isDate(value)
			return Date.TimeInteger(value) == 0 ? Date.DateToString(value, '%d/%m/%Y') : Date.DateToString(value, '%d/%m/%Y %H:%M:%S')
		end
		if $KPODDM.isReal(value) || $KPODDM.isAssoc(value) || $KPODDM.isList(value) || IsObject(value)
			return Str.String(value)
		end
		return value
	end
	
	function void generateExcelReportFile_test(dynamic res = undefined, object prgCtx = $SSCommon.Utils.getAdminPrgCtx())
		String tempFolderPath = $Kernel.FileUtils.GetTempDirWithName('kpoddm')
		String path = Str.Format('%1%2.xlsx', tempFolderPath, GUID.ToString(GUID.CreateRandom()))
	
		res = $KPODDM.SQLUtils.execSQL(prgCtx, "select * from mock.KPO_DDM_Matrix")
		if !res.ok
			echo(res)
			return
		end
		RecArray data = res.value
	
		res = .generateExcelReportFile(path, data, 'Dynamic report')
		echo(res)
		echo(path)
	end
end