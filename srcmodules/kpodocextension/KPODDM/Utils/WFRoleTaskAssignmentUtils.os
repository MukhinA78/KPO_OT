package KPODDM::Utils

/*
 * Утилиты для хранения и сопровождения связей задач заполнения ролей DDM.
 *
 * Зачем нужна таблица связей:
 * - при старте маршрута DDM исполнители задачи вычисляются по дисциплинам;
 * - одна задача маршрута обработки ролей DDM может покрывать несколько дисциплин;
 * - для последующей логики нужно знать, какие дисциплины соответствуют каждому исполнителю задачи;
 * - при переназначениях нужно сохранять исходного исполнителя и актуального исполнителя;
 * - при автозавершении связанных задач нужно определять задачи по исходной дисциплине;
 * - при уведомлениях о просрочке нужно понимать, к какой дисциплине относится исполнитель.
 *
 * Основная таблица KPO_DDM_WF_RoleTaskAssignments хранит актуальное состояние.
 * Таблица KPO_DDM_WF_RoleTaskAssignmentHistory хранит историю событий.
 */
public Object WFRoleTaskAssignmentUtils inherits KPODDM::KPODDMRoot
	
	/*
	 * Вычисление исполнителей для задачи "Заполнение ролей".
	 *
	 * На вход принимает DDMID и ProjectID.
	 * По DDMID получает список дисциплин DDM.
	 * Для каждой исходной дисциплины вычисляет исполнителей задачи.
	 *
	 * Если хотя бы по одной дисциплине невозможно определить исполнителей,
	 * возвращает ошибку. В этом случае маршрут запускать нельзя.
	 *
	 * Возвращает:
	 * Assoc{
	 * 	'Assignments': {	// Группировка исполнителей по исходной дисциплине
	 * 		Assoc{
	 * 			'ProjectID',
	 * 			'SourceDisciplineID',		// Какая исходная дисциплина использовалась для вычисления
	 * 			'SourceDisciplineName',
	 * 			'SourceLeadDisciplineID',
	 * 			'TargetDisciplineID',		// По какой целевой дисциплине было рассчитано назначение
	 * 			'TargetDisciplineName',
	 * 			'TargetGroupID',
	 * 			'IsLeadDisciplineUsed',
	 * 			'AssignmentSource',			// 'responsible' — из KPO_DDM_DisciplineProjectUsers, 'group' — из KUAF-группы Attr_GroupID
	 * 			'PerformerIDs'				// Итоговый набор исполнителей по дисциплине
	 * 		}
	 * 	},
	 * 	'PerformerAssignments': {	// Плоская связь "исполнитель задачи - дисциплина"
	 * 		Assoc{
	 * 			'PerformerID',
	 * 			'ProjectID',
	 * 			'SourceDisciplineID',
	 * 			'SourceDisciplineName',
	 * 			'SourceLeadDisciplineID',
	 * 			'TargetDisciplineID',
	 * 			'TargetDisciplineName',
	 * 			'TargetGroupID',
	 * 			'IsLeadDisciplineUsed',
	 * 			'AssignmentSource'
	 * 		}
	 * 	},
	 * 	'AllPersonalTaskPerformers'	// Kuaf id всех исполнителей по всем дисциплинам
	 * }
	 */
	public function Assoc ResolveDDMRoleFillingTaskPerformersByDDMID(Object prgCtx, Integer DDMID, Integer ProjectID)
		if $KPODDM.isEmpty(DDMID) || $KPODDM.isEmpty(ProjectID)
			return $KPODDM.err('DDMID and ProjectID are required')
		end
	
		Assoc res = $KPODDM.DisciplinesExtendedUtils.GetDisciplinesForDDM(prgCtx, DDMID, /*sortColumns*/true)
		if !res.ok
			return res
		end
		
		List disciplines = res.value
		if $KPODDM.isEmpty(disciplines)
			return $KPODDM.err('No disciplines found for DDM %1', {DDMID})
		end
		
		List assignments = {}
		List performerAssignments = {}
		List allPersonalTaskPerformers = {}
		
		Dynamic discipline
		for discipline in disciplines
			res = .ResolveDDMRoleFillingTaskPerformersForDiscipline(prgCtx, ProjectID, discipline.DisciplineID)
			if !res.ok
				return res
			end
			
			Assoc assignment = res.value
			assignments = {@assignments, assignment}
			allPersonalTaskPerformers = List.SetUnion(allPersonalTaskPerformers, assignment.PerformerIDs)
			
			Integer performerID
			for performerID in assignment.PerformerIDs
				performerAssignments = {@performerAssignments, Assoc{
					'PerformerID' : performerID,
					'ProjectID' : assignment.ProjectID,
					'SourceDisciplineID' : assignment.SourceDisciplineID,
					'SourceDisciplineName' : assignment.SourceDisciplineName,
					'SourceLeadDisciplineID' : assignment.SourceLeadDisciplineID,
					'TargetDisciplineID' : assignment.TargetDisciplineID,
					'TargetDisciplineName' : assignment.TargetDisciplineName,
					'TargetGroupID' : assignment.TargetGroupID,
					'IsLeadDisciplineUsed' : assignment.IsLeadDisciplineUsed,
					'AssignmentSource' : assignment.AssignmentSource
				}}
			end
		end
		
		allPersonalTaskPerformers = $KPODDM.cleanList(allPersonalTaskPerformers, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		return $KPODDM.ok(Assoc{
			'Assignments' : assignments,
			'PerformerAssignments' : performerAssignments,
			'AllPersonalTaskPerformers' : allPersonalTaskPerformers
		})
	end
	
	/*
	 * Определяет исполнителей задачи заполнения ролей DDM для одной исходной дисциплины.
	 *
	 * Логика назначения:
	 * - если у исходной дисциплины есть Attr_LeadID, целевой дисциплиной считается lead-дисциплина;
	 * - если Attr_LeadID пустой, целевой дисциплиной считается сама исходная дисциплина;
	 * - по целевой дисциплине сначала ищем Responsible Engineers в рамках проекта;
	 * - если Responsible Engineers нет, используем пользователей группы целевой дисциплины;
	 * - если группы нет или группа пустая, возвращаем ошибку.
	 */
	private function Assoc ResolveDDMRoleFillingTaskPerformersForDiscipline(Object prgCtx, Integer ProjectID, Integer SourceDisciplineID)
		if $KPODDM.isEmpty(ProjectID) || $KPODDM.isEmpty(SourceDisciplineID)
			return $KPODDM.err('ProjectID and SourceDisciplineID are required')
		end
		
		String query = 	'select top 1 ' +
						'	cast(src.Attr_RecordID as int) as SourceDisciplineID, ' +
						'	src.Attr_Discipline as SourceDisciplineName, ' +
						'	cast(src.Attr_LeadID as int) as SourceLeadDisciplineID, ' +
						'	cast(isnull(src.Attr_LeadID, src.Attr_RecordID) as int) as TargetDisciplineID, ' +
						'	tgt.Attr_Discipline as TargetDisciplineName, ' +
						'	cast(tgt.Attr_GroupID as int) as TargetGroupID ' +
						'from KPO_EDPM_DisciplineEngineers as src ' +
						'join KPO_EDPM_DisciplineEngineers as tgt on tgt.Attr_RecordID = isnull(src.Attr_LeadID, src.Attr_RecordID) ' +
						'where src.Attr_RecordID = :A1'
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {SourceDisciplineID})
		if !res.ok
			return $KPODDM.err('Failed to get source and target discipline data. ' + res.errMsg)
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err('Source discipline %1 not found', {SourceDisciplineID})
		end
		Assoc disciplineData = Assoc.FromRecord(res.value[1])
		
		Integer targetDisciplineID = disciplineData.TargetDisciplineID
		Integer targetGroupID = disciplineData.TargetGroupID
		Boolean isLeadDisciplineUsed = $KPODDM.isNotEmpty(disciplineData.SourceLeadDisciplineID)
		
		// Дополнительно проверяем, что целевая дисциплина привязана к тому же проекту.
		query = 'select top 1 ID ' +
				'from KPO_DDM_DisciplineProjects ' +
				'where ProjectID = :A1 ' +
				'  and DisciplineID = :A2'
		res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {ProjectID, targetDisciplineID})
		if !res.ok
			return $KPODDM.err('Failed to check target discipline project relation. ' + res.errMsg)
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err('Cannot resolve DDM role filling task performers. Target discipline %1 (%2) is not assigned to project %3.', {targetDisciplineID, disciplineData.TargetDisciplineName, ProjectID})
		end
		
		// 1. Приоритет: Responsible Engineers целевой дисциплины в рамках проекта.
		res = $KPODDM.DisciplinesExtendedUtils.GetDisciplineUsersForProject(prgCtx, targetDisciplineID, ProjectID, /*DDMID*/undefined, /*includeGroup*/false)
		if !res.ok
			return res
		end
		List performerIDs = res.value
		performerIDs = $KPODDM.cleanList(performerIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		if $KPODDM.isNotEmpty(performerIDs)
			return $KPODDM.ok(Assoc{
				'ProjectID' : ProjectID,
				'SourceDisciplineID' : disciplineData.SourceDisciplineID,
				'SourceDisciplineName' : disciplineData.SourceDisciplineName,
				'SourceLeadDisciplineID' : disciplineData.SourceLeadDisciplineID,
				'TargetDisciplineID' : targetDisciplineID,
				'TargetDisciplineName' : disciplineData.TargetDisciplineName,
				'TargetGroupID' : targetGroupID,
				'IsLeadDisciplineUsed' : isLeadDisciplineUsed,
				'AssignmentSource' : 'responsible',
				'PerformerIDs' : performerIDs
			})
		end
		
		// 2. Responsible нет: проверяем Attr_GroupID.
		if $KPODDM.isEmpty(targetGroupID)
			return $KPODDM.err('Cannot resolve DDM role filling task performers. Target discipline %1 (%2) has no responsible engineers and no group.', {targetDisciplineID, disciplineData.TargetDisciplineName})
		end
		
		// 3. Группа указана: раскрываем пользователей группы.
		res = $KPODDM.DisciplinesExtendedUtils.GetDisciplineGroupUsers(prgCtx, targetDisciplineID)
		if !res.ok
			return res
		end
		performerIDs = res.value
		performerIDs = $KPODDM.cleanList(performerIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		if $KPODDM.isEmpty(performerIDs)
			return $KPODDM.err(
				'Cannot resolve DDM role filling task performers. Target discipline %1 (%2) has no responsible engineers and group %3 is empty.',
				{targetDisciplineID, disciplineData.TargetDisciplineName, targetGroupID}
			)
		end
		
		return $KPODDM.ok(Assoc{
			'ProjectID' : ProjectID,
			'SourceDisciplineID' : disciplineData.SourceDisciplineID,
			'SourceDisciplineName' : disciplineData.SourceDisciplineName,
			'SourceLeadDisciplineID' : disciplineData.SourceLeadDisciplineID,
			'TargetDisciplineID' : targetDisciplineID,
			'TargetDisciplineName' : disciplineData.TargetDisciplineName,
			'TargetGroupID' : targetGroupID,
			'IsLeadDisciplineUsed' : isLeadDisciplineUsed,
			'AssignmentSource' : 'group',
			'PerformerIDs' : performerIDs
		})
	end
	
	/*
	 * Сохраняет начальные связи исполнителей задачи заполнения ролей DDM с дисциплинами.
	 *
	 * На вход передаётся список PerformerAssignments, где каждая запись отражает связь:
	 * исполнитель -> исходная дисциплина -> целевая дисциплина назначения.
	 *
	 * Ключевое:
	 * - В OTCS одна задача создаётся на одного исполнителя и может покрывать несколько дисциплин.
	 * - Поэтому один PerformerID может иметь несколько строк в таблице KPO_DDM_WF_RoleTaskAssignments.
	 * - OriginalPerformerID и CurrentPerformerID при первичной записи равны PerformerID.
	 * - Для каждой сохранённой связи дополнительно пишется запись истории с EventType = 'created'.
	 */
	public function Assoc SaveRoleTaskAssignments(
		Object prgCtx,
		Integer DDMID,
		Integer WFID,
		String StepTypeName,
		List PerformerAssignments,
		Integer EventUserID = undefined,
		Boolean reinitializeExistingActive = true
	)
		if $KPODDM.isEmpty(DDMID) || $KPODDM.isEmpty(WFID) || $KPODDM.isEmpty(StepTypeName)
			return $KPODDM.err('DDMID, WFID and StepTypeName are required')
		end
		
		if $KPODDM.isEmpty(PerformerAssignments)
			return $KPODDM.err('PerformerAssignments are required')
		end
		
		Assoc res
		Dynamic rec
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err('Failed to start DB transaction')
		end
		
		if reinitializeExistingActive
			res = .CloseActiveRoleTaskAssignmentsForStep(
				prgCtx,
				DDMID,
				WFID,
				StepTypeName,
				'reinitialized',
				EventUserID,
				'Role filling task assignments reinitialized for new round'
			)
			if !res.ok
				prgCtx.fDbConnect.EndTrans(false)
				return res
			end
		end
		
		for rec in PerformerAssignments
			if $KPODDM.isEmpty(rec, 'PerformerID') || $KPODDM.isEmpty(rec, 'ProjectID') || $KPODDM.isEmpty(rec, 'SourceDisciplineID') || $KPODDM.isEmpty(rec, 'TargetDisciplineID')
				prgCtx.fDbConnect.EndTrans(false)
				return $KPODDM.err('Invalid performer assignment data')
			end
			
			res = .SaveRoleTaskAssignment(
				prgCtx,
				DDMID,
				WFID,
				StepTypeName,
				rec,
				EventUserID
			)
			if !res.ok
				prgCtx.fDbConnect.EndTrans(false)
				return res
			end
		end
		
		prgCtx.fDbConnect.EndTrans(true)
		return $KPODDM.ok()
	end
	
	/*
	 * Сохраняет одну начальную связь исполнителя задачи заполнения ролей DDM с дисциплиной.
	 *
	 * Метод создаёт запись в KPO_DDM_WF_RoleTaskAssignments, если активная связь
	 * для DDMID + WFID + StepTypeName + CurrentPerformerID + SourceDisciplineID + TargetDisciplineID
	 * ещё не существует.
	 *
	 * Сохраняемые данные:
	 * - DDMID, WFID, StepTypeName;
	 * - SourceDisciplineID — исходная дисциплина DDM, по которой создаётся задача;
	 * - TargetDisciplineID — целевая дисциплина, по которой рассчитан исполнитель;
	 * - OriginalPerformerID — первоначальный исполнитель;
	 * - CurrentPerformerID — текущий исполнитель;
	 * - AssignmentSource — источник назначения: responsible или group;
	 * - IsLeadDisciplineUsed — признак, что назначение рассчитано через lead-дисциплину.
	 *
	 * После вставки основной записи метод добавляет запись в историю с EventType = 'created'.
	 */
	private function Assoc SaveRoleTaskAssignment(
		Object prgCtx,
		Integer DDMID,
		Integer WFID,
		String StepTypeName,
		Assoc assignment,
		Integer EventUserID = undefined
	)
		String query = 	'merge KPO_DDM_WF_RoleTaskAssignments as T ' +
						'using (select ' +
						'	:A1 as DDMID, ' +
						'	:A2 as WFID, ' +
						'	:A3 as StepTypeName, ' +
						'	:A4 as PerformerID, ' +
						'	:A5 as SourceDisciplineID, ' +
						'	:A6 as TargetDisciplineID, ' +
						'	:A7 as SourceDisciplineName, ' +
						'	:A8 as SourceLeadDisciplineID, ' +
						'	:A9 as TargetDisciplineName, ' +
						'	:A10 as TargetGroupID, ' +
						'	:A11 as IsLeadDisciplineUsed, ' +
						'	:A12 as AssignmentSource ' +
						') as S ' +
						'on T.DDMID = S.DDMID ' +
						'	and T.WFID = S.WFID ' +
						'	and T.StepTypeName = S.StepTypeName ' +
						'	and T.CurrentPerformerID = S.PerformerID ' +
						'	and T.SourceDisciplineID = S.SourceDisciplineID ' +
						'	and T.TargetDisciplineID = S.TargetDisciplineID ' +
						'	and T.IsActive = 1 ' +
						'when matched then ' +
						'	update set ' +
						'		T.SourceDisciplineName = S.SourceDisciplineName, ' +
						'		T.SourceLeadDisciplineID = S.SourceLeadDisciplineID, ' +
						'		T.TargetDisciplineName = S.TargetDisciplineName, ' +
						'		T.TargetGroupID = S.TargetGroupID, ' +
						'		T.IsLeadDisciplineUsed = S.IsLeadDisciplineUsed, ' +
						'		T.AssignmentSource = S.AssignmentSource, ' +
						'		T.Status = ''active'', ' +
						'		T.UpdatedAt = getdate() ' +
						'when not matched then ' +
						'	insert ( ' +
						'		DDMID, WFID, StepTypeName, ' +
						'		SourceDisciplineID, SourceDisciplineName, SourceLeadDisciplineID, ' +
						'		TargetDisciplineID, TargetDisciplineName, TargetGroupID, ' +
						'		IsLeadDisciplineUsed, AssignmentSource, ' +
						'		OriginalPerformerID, CurrentPerformerID, ' +
						'		Status, IsActive, CreatedAt, UpdatedAt ' +
						'	) values ( ' +
						'		S.DDMID, S.WFID, S.StepTypeName, ' +
						'		S.SourceDisciplineID, S.SourceDisciplineName, S.SourceLeadDisciplineID, ' +
						'		S.TargetDisciplineID, S.TargetDisciplineName, S.TargetGroupID, ' +
						'		S.IsLeadDisciplineUsed, S.AssignmentSource, ' +
						'		S.PerformerID, S.PerformerID, ' +
						'		''active'', 1, getdate(), getdate() ' +
						'	);'
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
			DDMID,
			WFID,
			StepTypeName,
			assignment.PerformerID,
			assignment.SourceDisciplineID,
			assignment.TargetDisciplineID,
			assignment.SourceDisciplineName,
			assignment.SourceLeadDisciplineID,
			assignment.TargetDisciplineName,
			assignment.TargetGroupID,
			assignment.IsLeadDisciplineUsed ? 1 : 0,
			assignment.AssignmentSource
		})
		if !res.ok
			return $KPODDM.err('Failed to save initial role task assignment. ' + res.errMsg)
		end
		
		res = .GetActiveRoleTaskAssignmentID(
			prgCtx,
			DDMID,
			WFID,
			StepTypeName,
			assignment.PerformerID,
			assignment.SourceDisciplineID,
			assignment.TargetDisciplineID
		)
		if !res.ok
			return res
		end
		
		Integer assignmentID = res.value
		
		return .AddRoleTaskAssignmentHistory(
			prgCtx,
			assignmentID,
			DDMID,
			WFID,
			StepTypeName,
			assignment.SourceDisciplineID,
			assignment.TargetDisciplineID,
			undefined,
			assignment.PerformerID,
			'created',
			EventUserID,
			'Role filling task assignment'
		)
	end
	
	private function Assoc GetActiveRoleTaskAssignmentID(
		Object prgCtx,
		Integer DDMID,
		Integer WFID,
		String StepTypeName,
		Integer PerformerID,
		Integer SourceDisciplineID,
		Integer TargetDisciplineID
	)
		String query = 	'select top 1 ID ' +
						'from KPO_DDM_WF_RoleTaskAssignments ' +
						'where DDMID = :A1 ' +
						'  and WFID = :A2 ' +
						'  and StepTypeName = :A3 ' +
						'  and CurrentPerformerID = :A4 ' +
						'  and SourceDisciplineID = :A5 ' +
						'  and TargetDisciplineID = :A6 ' +
						'  and IsActive = 1 ' +
						'order by ID desc'
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
			DDMID,
			WFID,
			StepTypeName,
			PerformerID,
			SourceDisciplineID,
			TargetDisciplineID
		})
		if !res.ok
			return $KPODDM.err('Failed to get role task assignment ID. ' + res.errMsg)
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err('Active role task assignment not found')
		end
		
		return $KPODDM.ok(res.value[1].ID)
	end
	
	/*
	 * Добавляет запись в историю изменений связей исполнителей задачи заполнения ролей DDM.
	 *
	 * История используется для восстановления цепочки событий по исполнителю:
	 * - первичное создание связи;
	 * - переназначение задачи с одного исполнителя на другого.
	 *
	 * Для переназначений фиксируются FromPerformerID и ToPerformerID.
	 * Для первичного создания FromPerformerID может быть undefined, а ToPerformerID содержит
	 * первоначального исполнителя.
	 *
	 * EventType задаёт тип события, например:
	 * - 'created';
	 * - 'reassigned';
	 * - 'reassigned_merged';
	 * - 'completed';
	 * - 'auto_completed';
	 * - 'reinitialized'.
	 */
	private function Assoc AddRoleTaskAssignmentHistory(
		Object prgCtx,
		Integer AssignmentID,
		Integer DDMID,
		Integer WFID,
		String StepTypeName,
		Integer SourceDisciplineID,
		Integer TargetDisciplineID,
		Integer FromPerformerID,
		Integer ToPerformerID,
		String EventType,
		Integer EventUserID = undefined,
		String EventComment = ''
	)
		String query = 	'insert into KPO_DDM_WF_RoleTaskAssignmentHistory ( ' +
						'	AssignmentID, DDMID, WFID, StepTypeName, ' +
						'	SourceDisciplineID, TargetDisciplineID, ' +
						'	FromPerformerID, ToPerformerID, ' +
						'	EventType, EventDate, EventUserID, EventComment ' +
						') values ( ' +
						'	:A1, :A2, :A3, :A4, ' +
						'	:A5, :A6, ' +
						'	:A7, :A8, ' +
						'	:A9, getdate(), :A10, :A11 ' +
						')'
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
			AssignmentID,
			DDMID,
			WFID,
			StepTypeName,
			SourceDisciplineID,
			TargetDisciplineID,
			FromPerformerID,
			ToPerformerID,
			EventType,
			EventUserID,
			EventComment
		})
		if !res.ok
			return $KPODDM.err('Failed to add role task assignment history. ' + res.errMsg)
		end
		
		return $KPODDM.ok()
	end
	
	/*
	 * Переносит все активные связи задачи заполнения ролей DDM со старого исполнителя на нового.
	 *
	 * Ключевое:
	 * - В OTCS одна задача создаётся на одного исполнителя и может покрывать несколько дисциплин.
	 * - Поэтому при переназначении FromPerformerID -> ToPerformerID переносим все активные строки
	 *   по DDMID + WFID + StepTypeName + CurrentPerformerID.
	 * - OriginalPerformerID не меняется, чтобы всегда можно было восстановить самого первого исполнителя.
	 * - CurrentPerformerID обновляется на нового исполнителя.
	 * - Если у нового исполнителя уже есть активная связь по той же SourceDisciplineID + TargetDisciplineID,
	 *   старая связь закрывается со статусом 'reassigned_merged', чтобы не плодить дубли.
	 * - История пишется отдельно по каждой SourceDisciplineID.
	 */
	public function Assoc ReassignRoleTaskAssignments(
		Object prgCtx,
		Integer DDMID,
		Integer WFID,
		String StepTypeName,
		Integer FromPerformerID,
		Integer ToPerformerID,
		Integer EventUserID = undefined
	)
		if $KPODDM.isEmpty(DDMID) || $KPODDM.isEmpty(WFID) || $KPODDM.isEmpty(StepTypeName) || $KPODDM.isEmpty(FromPerformerID) || $KPODDM.isEmpty(ToPerformerID)
			return $KPODDM.err('DDMID, WFID, StepTypeName, FromPerformerID and ToPerformerID are required')
		end
		
		if FromPerformerID == ToPerformerID
			return $KPODDM.ok()
		end
		
		String query = 	'select ' +
						'	ID, SourceDisciplineID, TargetDisciplineID ' +
						'from KPO_DDM_WF_RoleTaskAssignments ' +
						'where DDMID = :A1 ' +
						'  and WFID = :A2 ' +
						'  and StepTypeName = :A3 ' +
						'  and CurrentPerformerID = :A4 ' +
						'  and IsActive = 1'
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
			DDMID,
			WFID,
			StepTypeName,
			FromPerformerID
		})
		if !res.ok
			return $KPODDM.err('Failed to get active role task assignments for reassignment. ' + res.errMsg)
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok()
		end
		recarray rows = res.value
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err('Failed to start DB transaction')
		end
		
		Dynamic row
		for row in rows
			// Проверяем, есть ли у нового исполнителя уже такая же активная связь
			query = 	'select top 1 ID ' +
					'from KPO_DDM_WF_RoleTaskAssignments ' +
					'where DDMID = :A1 ' +
					'  and WFID = :A2 ' +
					'  and StepTypeName = :A3 ' +
					'  and CurrentPerformerID = :A4 ' +
					'  and SourceDisciplineID = :A5 ' +
					'  and TargetDisciplineID = :A6 ' +
					'  and IsActive = 1'
			
			res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
				DDMID,
				WFID,
				StepTypeName,
				ToPerformerID,
				row.SourceDisciplineID,
				row.TargetDisciplineID
			})
			if !res.ok
				prgCtx.fDbConnect.EndTrans(false)
				return $KPODDM.err('Failed to check target performer active role task assignment. ' + res.errMsg)
			end
			
			Boolean targetAssignmentExists = $KPODDM.isNotEmpty(res.value)
			
			if targetAssignmentExists
				// У нового исполнителя уже есть такая связь: закрываем старую строку как merged
				query = 	'update KPO_DDM_WF_RoleTaskAssignments ' +
						'set Status = :A1, ' +
						'	IsActive = 0, ' +
						'	CompletedAt = getdate(), ' +
						'	CompletedBy = :A2, ' +
						'	CompletedReason = :A3, ' +
						'	UpdatedAt = getdate() ' +
						'where ID = :A4'
				
				res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
					'reassigned_merged',
					EventUserID,
					'Role filling task assignment merged during reassignment',
					row.ID
				})
				if !res.ok
					prgCtx.fDbConnect.EndTrans(false)
					return $KPODDM.err('Failed to merge role task assignment during reassignment. ' + res.errMsg)
				end
				
				res = .AddRoleTaskAssignmentHistory(
					prgCtx,
					row.ID,
					DDMID,
					WFID,
					StepTypeName,
					row.SourceDisciplineID,
					row.TargetDisciplineID,
					FromPerformerID,
					ToPerformerID,
					'reassigned_merged',
					EventUserID,
					'Role filling task assignment merged during reassignment'
				)
				if !res.ok
					prgCtx.fDbConnect.EndTrans(false)
					return res
				end
			else
				// У нового исполнителя такой связи ещё нет: переносим строку
				query = 	'update KPO_DDM_WF_RoleTaskAssignments ' +
						'set CurrentPerformerID = :A1, ' +
						'	UpdatedAt = getdate() ' +
						'where ID = :A2'
				
				res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
					ToPerformerID,
					row.ID
				})
				if !res.ok
					prgCtx.fDbConnect.EndTrans(false)
					return $KPODDM.err('Failed to update role task assignment performer. ' + res.errMsg)
				end
				
				res = .AddRoleTaskAssignmentHistory(
					prgCtx,
					row.ID,
					DDMID,
					WFID,
					StepTypeName,
					row.SourceDisciplineID,
					row.TargetDisciplineID,
					FromPerformerID,
					ToPerformerID,
					'reassigned',
					EventUserID,
					'Role filling task reassigned'
				)
				if !res.ok
					prgCtx.fDbConnect.EndTrans(false)
					return res
				end
			end
		end
		
		prgCtx.fDbConnect.EndTrans(true)
		return $KPODDM.ok()
	end
	
	/*
	 * Автоматически завершает связанные задачи заполнения ролей DDM по SourceDisciplineID.
	 *
	 * Метод вызывается после ручного завершения задачи одним исполнителем.
	 *
	 * Логика:
	 * - находит активные связи завершившего исполнителя по DDMID + WorkID + StepTypeName + CurrentPerformerID;
	 * - берёт SourceDisciplineID из этих связей;
	 * - помечает связи завершившего исполнителя как completed;
	 * - ищет других исполнителей, связанных с теми же SourceDisciplineID;
	 * - получает других активных участников текущей групповой задачи по WorkID + SubWorkID + TaskID;
	 * - автозавершает только тех исполнителей, которые одновременно:
	 *   1) связаны с той же SourceDisciplineID;
	 *   2) имеют активную задачу в этом же подмаршруте групповой задачи.
	 *
	 * Ключевое:
	 * - Схлопывание выполняется по SourceDisciplineID, то есть по исходной дисциплине DDM.
	 * - Одна задача исполнителя может покрывать несколько дисциплин.
	 * - Если задача исполнителя автозавершается, в таблице закрываются все его активные связи в рамках DDMID + WorkID + StepTypeName.
	 * - OriginalPerformerID не меняется.
	 * - CurrentPerformerID используется с учётом всех предыдущих переназначений.
	 */
	public function Assoc AutoCompleteRelatedRoleFillingTasksBySourceDiscipline(
		Object prgCtx,
		Integer DDMID,
		Integer WorkID,
		Integer SubWorkID,
		Integer TaskID,
		String StepTypeName,
		Integer CompletedPerformerID,
		Integer EventUserID = undefined,
		String disposition = undefined
	)
		if $KPODDM.isEmpty(DDMID) || $KPODDM.isEmpty(StepTypeName) || $KPODDM.isEmpty(CompletedPerformerID)
			return $KPODDM.err('DDMID, StepTypeName and CompletedPerformerID are required')
		end
		
		if $KPODDM.isEmpty(WorkID) || $KPODDM.isEmpty(SubWorkID) || $KPODDM.isEmpty(TaskID)
			return $KPODDM.err('WorkID, SubWorkID and TaskID are required')
		end
		
		Assoc res
		
		// 1. Получаем активные связи исполнителя, который завершил задачу вручную
		res = .GetActiveRoleTaskAssignmentsForPerformer(
			prgCtx,
			DDMID,
			WorkID,
			StepTypeName,
			CompletedPerformerID
		)
		if !res.ok
			return res
		end
		recarray completedPerformerRows = res.value
		
		if $KPODDM.isEmpty(completedPerformerRows)
			return $KPODDM.ok(Assoc{
				'CompletedPerformerID' : CompletedPerformerID,
				'SourceDisciplineIDs' : {},
				'AutoCompletedPerformers' : {},
				'Message' : 'No active role task assignments found for completed performer'
			})
		end
		
		List sourceDisciplineIDs = {}
		Dynamic row
		for row in completedPerformerRows
			sourceDisciplineIDs = List.SetAdd(sourceDisciplineIDs, row.SourceDisciplineID)
		end
		
		sourceDisciplineIDs = $KPODDM.cleanList(sourceDisciplineIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		if $KPODDM.isEmpty(sourceDisciplineIDs)
			return $KPODDM.ok(Assoc{
				'CompletedPerformerID' : CompletedPerformerID,
				'SourceDisciplineIDs' : {},
				'AutoCompletedPerformers' : {},
				'Message' : 'No source disciplines found for completed performer'
			})
		end
		
		// 2. Получаем других активных участников именно этой групповой задачи
		res = $KPODDM.WorkUtils.GetOtherActiveGroupTaskParticipants(
			prgCtx,
			WorkID,
			SubWorkID,
			TaskID
		)
		if !res.ok
			return res
		end
		Assoc groupParticipantsData = res.value
		List otherActiveParticipants = groupParticipantsData.OtherActiveParticipants
		
		if $KPODDM.isEmpty(otherActiveParticipants)
			// Других активных задач нет, но текущего исполнителя всё равно надо отметить
			if !prgCtx.fDbConnect.StartTrans()
				return $KPODDM.err('Failed to start DB transaction')
			end
			
			res = .CompleteRoleTaskAssignmentsForPerformer(
				prgCtx,
				DDMID,
				WorkID,
				StepTypeName,
				CompletedPerformerID,
				'completed',
				EventUserID,
				'Role filling task completed by performer'
			)
			if !res.ok
				return $KPODDM.endTransReturnRes(prgCtx, res)
			end
			
			res = $KPODDM.ok(Assoc{
				'CompletedPerformerID' : CompletedPerformerID,
				'SourceDisciplineIDs' : sourceDisciplineIDs,
				'AutoCompletedPerformers' : {},
				'Message' : 'No other active group task participants found'
			})
			return $KPODDM.endTransReturnRes(prgCtx, res, /*commit*/true)
		end
		
		List activeGroupPerformerIDs = {}
		Dynamic participant
		for participant in otherActiveParticipants
			activeGroupPerformerIDs = List.SetAdd(activeGroupPerformerIDs, participant.PerformerID)
		end
		
		activeGroupPerformerIDs = $KPODDM.cleanList(activeGroupPerformerIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		// 3. Ищем других исполнителей, у которых есть пересечение по SourceDisciplineID.
		res = .GetRelatedRoleTaskPerformersBySourceDisciplines(
			prgCtx,
			DDMID,
			WorkID,
			StepTypeName,
			CompletedPerformerID,
			sourceDisciplineIDs
		)
		if !res.ok
			return res
		end
		List relatedPerformerIDs = res.value
		relatedPerformerIDs = $KPODDM.cleanList(relatedPerformerIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		// 4. Автозавершать можно только тех, кто одновременно найден в таблице связей и реально имеет активную задачу
		List performersToAutoComplete = $KPODDM.crossLists(relatedPerformerIDs, activeGroupPerformerIDs)
		performersToAutoComplete = $KPODDM.cleanList(performersToAutoComplete, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		if !prgCtx.fDbConnect.StartTrans()
			return $KPODDM.err('Failed to start DB transaction')
		end
		
		// 5. Помечаем связи завершившего исполнителя как completed.
		res = .CompleteRoleTaskAssignmentsForPerformer(
			prgCtx,
			DDMID,
			WorkID,
			StepTypeName,
			CompletedPerformerID,
			'completed',
			EventUserID,
			'Role filling task completed by performer'
		)
		if !res.ok
			return $KPODDM.endTransReturnRes(prgCtx, res)
		end
		
		if $KPODDM.isEmpty(performersToAutoComplete)
			res = $KPODDM.ok(Assoc{
				'CompletedPerformerID' : CompletedPerformerID,
				'SourceDisciplineIDs' : sourceDisciplineIDs,
				'RelatedPerformers' : relatedPerformerIDs,
				'ActiveGroupPerformers' : activeGroupPerformerIDs,
				'AutoCompletedPerformers' : {},
				'Message' : 'No performers matched both role assignments and active group tasks'
			})
			return $KPODDM.endTransReturnRes(prgCtx, res, /*commit*/true)
		end
		
		List autoCompletedPerformers = {}
		Integer performerID
		
		for performerID in performersToAutoComplete
			// 6. Завершаем задачу исполнителя в текущем подмаршруте групповой задачи
			res = .AutoCompleteRoleFillingTaskForPerformer(
				prgCtx,
				WorkID,
				SubWorkID,
				performerID,
				disposition
			)
			if !res.ok
				return $KPODDM.endTransReturnRes(prgCtx, res)
			end
			
			// 7. Закрываем все активные связи этого исполнителя
			res = .CompleteRoleTaskAssignmentsForPerformer(
				prgCtx,
				DDMID,
				WorkID,
				StepTypeName,
				performerID,
				'auto_completed',
				EventUserID,
				'Role filling task auto-completed by source discipline match'
			)
			if !res.ok
				return $KPODDM.endTransReturnRes(prgCtx, res)
			end
			
			autoCompletedPerformers = List.SetAdd(autoCompletedPerformers, performerID)
		end
		
		autoCompletedPerformers = $KPODDM.cleanList(autoCompletedPerformers, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		res = $KPODDM.ok(Assoc{
			'CompletedPerformerID' : CompletedPerformerID,
			'SourceDisciplineIDs' : sourceDisciplineIDs,
			'RelatedPerformers' : relatedPerformerIDs,
			'ActiveGroupPerformers' : activeGroupPerformerIDs,
			'AutoCompletedPerformers' : autoCompletedPerformers
		})
		return $KPODDM.endTransReturnRes(prgCtx, res, /*commit*/true)
	end
	
	private function Assoc GetActiveRoleTaskAssignmentsForPerformer(
		Object prgCtx,
		Integer DDMID,
		Integer WFID,
		String StepTypeName,
		Integer PerformerID
	)
		if $KPODDM.isEmpty(DDMID) || $KPODDM.isEmpty(WFID) || $KPODDM.isEmpty(StepTypeName) || $KPODDM.isEmpty(PerformerID)
			return $KPODDM.err('DDMID, WFID, StepTypeName and PerformerID are required')
		end
		
		String query = 	'select ' +
						'	ID, ' +
						'	DDMID, ' +
						'	WFID, ' +
						'	StepTypeName, ' +
						'	SourceDisciplineID, ' +
						'	TargetDisciplineID, ' +
						'	OriginalPerformerID, ' +
						'	CurrentPerformerID, ' +
						'	Status, ' +
						'	IsActive ' +
						'from KPO_DDM_WF_RoleTaskAssignments ' +
						'where DDMID = :A1 ' +
						'  and WFID = :A2 ' +
						'  and StepTypeName = :A3 ' +
						'  and CurrentPerformerID = :A4 ' +
						'  and IsActive = 1'
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
			DDMID,
			WFID,
			StepTypeName,
			PerformerID
		})
		if !res.ok
			return $KPODDM.err('Failed to get active role task assignments for performer. ' + res.errMsg)
		end
		
		return $KPODDM.ok(res.value)
	end
	
	private function Assoc GetRelatedRoleTaskPerformersBySourceDisciplines(
		Object prgCtx,
		Integer DDMID,
		Integer WFID,
		String StepTypeName,
		Integer ExcludePerformerID,
		List SourceDisciplineIDs
	)
		if $KPODDM.isEmpty(DDMID) || $KPODDM.isEmpty(WFID) || $KPODDM.isEmpty(StepTypeName)
			return $KPODDM.err('DDMID, WFID and StepTypeName are required')
		end
		
		SourceDisciplineIDs = $KPODDM.cleanList(SourceDisciplineIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		if $KPODDM.isEmpty(SourceDisciplineIDs)
			return $KPODDM.ok({})
		end
		
		String query = 	'select distinct CurrentPerformerID as PerformerID ' +
						'from KPO_DDM_WF_RoleTaskAssignments ' +
						'where DDMID = :A1 ' +
						'  and WFID = :A2 ' +
						'  and StepTypeName = :A3 ' +
						'  and IsActive = 1 ' +
						'  and SourceDisciplineID in %1 '
		
		query = Str.Format(query, Str.SQLString(SourceDisciplineIDs))
		
		List params = {DDMID, WFID, StepTypeName}
		
		if $KPODDM.isNotEmpty(ExcludePerformerID)
			query = query + ' and CurrentPerformerID != :A4 '
			params = {@params, ExcludePerformerID}
		end
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return $KPODDM.err('Failed to get related role task performers. ' + res.errMsg)
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok({})
		end
		
		List performerIDs = RecArray.ColumnToList(res.value, 'PerformerID')
		performerIDs = $KPODDM.cleanList(performerIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		return $KPODDM.ok(performerIDs)
	end
	
	public function Assoc CompleteRoleTaskAssignmentsForPerformer(
		Object prgCtx,
		Integer DDMID,
		Integer WFID,
		String StepTypeName,
		Integer PerformerID,
		String Status,
		Integer EventUserID = undefined,
		String EventComment = '',
		boolean useTrans = false
	)
		if $KPODDM.isEmpty(DDMID) || $KPODDM.isEmpty(WFID) || $KPODDM.isEmpty(StepTypeName) || $KPODDM.isEmpty(PerformerID) || $KPODDM.isEmpty(Status)
			return $KPODDM.err('DDMID, WFID, StepTypeName, PerformerID and Status are required')
		end
		
		Assoc res = .GetActiveRoleTaskAssignmentsForPerformer(
			prgCtx,
			DDMID,
			WFID,
			StepTypeName,
			PerformerID
		)
		if !res.ok
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok()
		end
		recarray rows = res.value
		
		if useTrans
			if !prgCtx.fDbConnect.StartTrans()
				return $KPODDM.err('Failed to start DB transaction')
			end
		end
		
		Dynamic row
		for row in rows
			String query = 	'update KPO_DDM_WF_RoleTaskAssignments ' +
							'set Status = :A1, ' +
							'	IsActive = 0, ' +
							'	CompletedAt = getdate(), ' +
							'	CompletedBy = :A2, ' +
							'	CompletedReason = :A3, ' +
							'	UpdatedAt = getdate() ' +
							'where ID = :A4'
			
			res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
				Status,
				EventUserID,
				EventComment,
				row.ID
			})
			if !res.ok
				res = $KPODDM.err('Failed to complete role task assignment. ' + res.errMsg)
				return useTrans ? $KPODDM.endTransReturnRes(prgCtx, res) : res
			end
			
			res = .AddRoleTaskAssignmentHistory(
				prgCtx,
				row.ID,
				DDMID,
				WFID,
				StepTypeName,
				row.SourceDisciplineID,
				row.TargetDisciplineID,
				row.CurrentPerformerID,
				row.CurrentPerformerID,
				Status,
				EventUserID,
				EventComment
			)
			if !res.ok
				return useTrans ? $KPODDM.endTransReturnRes(prgCtx, res) : res
			end
		end
		
		return useTrans ? $KPODDM.endTransReturnRes(prgCtx, $KPODDM.ok(), /*commit*/true) : res
	end
	
	private function Assoc AutoCompleteRoleFillingTaskForPerformer(
		Object prgCtx,
		Integer WorkID,
		Integer SubWorkID,
		Integer PerformerID,
		String disposition = undefined
	)
		if $KPODDM.isEmpty(WorkID) || $KPODDM.isEmpty(SubWorkID) || $KPODDM.isEmpty(PerformerID)
			return $KPODDM.err('WorkID, SubWorkID and PerformerID are required')
		end
		
		String query = 	'select top 1 ' +
						'	SubWorkTask_WorkID as WorkID, ' +
						'	SubWorkTask_SubWorkID as SubWorkID, ' +
						'	SubWorkTask_TaskID as TaskID, ' +
						'	SubWorkTask_PerformerID as PerformerID, ' +
						'	SubWorkTask_Status as TaskStatus ' +
						'from WSubWorkTask ' +
						'where SubWorkTask_WorkID = :A1 ' +
						'  and SubWorkTask_SubWorkID = :A2 ' +
						'  and SubWorkTask_PerformerID = :A3 ' +
						'  and SubWorkTask_Status in (:A4, :A5, :A6, :A7) ' +
						'order by SubWorkTask_TaskID'
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
			WorkID,
			SubWorkID,
			PerformerID,
			WAPI.SUBWORKTASK_STATUS_WAITING,
			WAPI.SUBWORKTASK_STATUS_READY,
			WAPI.SUBWORKTASK_STATUS_STARTED,
			WAPI.SUBWORKTASK_STATUS_EXECUTING
		})
		if !res.ok
			return $KPODDM.err('Failed to find active role filling task for performer. ' + res.errMsg)
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok(Assoc{
				'PerformerID' : PerformerID,
				'Message' : 'No active OTCS task found for performer'
			})
		end
		Assoc taskData = Assoc.FromRecord(res.value[1])
		
		Object adminPrgCtx = $SSCommon.Utils.getAdminPrgCtx()
		adminPrgCtx.SetProperty("isAutoCompleteRoleFillingTaskActive", true)
		
		res = $KPODDM.WorkUtils.finishUserTaskByDisposition(
			adminPrgCtx,
			taskData.WorkID,
			taskData.SubWorkID,
			taskData.TaskID,
			disposition,
			'Task was auto-completed by source discipline match', // comment
			false, // stopBranch
			true // forceCleanWLock
		)
		
		adminPrgCtx.SetProperty("isAutoCompleteRoleFillingTaskActive", false)
		
		return res
	end
	
	/*
	 * Возвращает активные связи задач заполнения ролей DDM для списка текущих исполнителей.
	 */
	public function Assoc GetActiveRoleTaskAssignmentsForPerformers(
		Object prgCtx,
		Integer DDMID,
		Integer WFID,
		String StepTypeName,
		List PerformerIDs
	)
		if $KPODDM.isEmpty(DDMID) || $KPODDM.isEmpty(WFID) || $KPODDM.isEmpty(StepTypeName)
			return $KPODDM.err('DDMID, WFID and StepTypeName are required')
		end
		
		PerformerIDs = $KPODDM.cleanList(PerformerIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		if $KPODDM.isEmpty(PerformerIDs)
			return $KPODDM.err('PerformerIDs are required')
		end
		
		String query = 	'select ' +
						'	ID, ' +
						'	DDMID, ' +
						'	WFID, ' +
						'	StepTypeName, ' +
						'	SourceDisciplineID, ' +
						'	SourceDisciplineName, ' +
						'	SourceLeadDisciplineID, ' +
						'	TargetDisciplineID, ' +
						'	TargetDisciplineName, ' +
						'	TargetGroupID, ' +
						'	IsLeadDisciplineUsed, ' +
						'	AssignmentSource, ' +
						'	OriginalPerformerID, ' +
						'	CurrentPerformerID, ' +
						'	Status, ' +
						'	IsActive ' +
						'from KPO_DDM_WF_RoleTaskAssignments ' +
						'where DDMID = :A1 ' +
						'  and WFID = :A2 ' +
						'  and StepTypeName = :A3 ' +
						'  and IsActive = 1 ' +
						'  and CurrentPerformerID in %1'
		
		query = Str.Format(query, Str.SQLString(PerformerIDs))
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {
			DDMID,
			WFID,
			StepTypeName
		})
		if !res.ok
			return $KPODDM.err('Failed to get active role task assignments for performers. ' + res.errMsg)
		end
		
		return $KPODDM.ok(res.value)
	end
	
	/*
	 * Возвращает KUAF ID DLE/lead-level получателей для текущей задачи заполнения ролей DDM.
	 * Дисциплины определяются по сохранённым связям KPO_DDM_WF_RoleTaskAssignments.
	 *
	 * Логика:
	 * - получаем текущих исполнителей задачи;
	 * - по DDMID + WFID + StepTypeName + CurrentPerformerID ищем активные assignment-строки;
	 * - берём TargetDisciplineID;
	 * - по target-дисциплине получаем ResponsibleEngineers;
	 * - если ResponsibleEngineers нет, используем GroupUsers target-дисциплины;
	 * - исключаем текущих исполнителей задачи, чтобы не дублировать их как DLE.
	 */
	public function Assoc GetDLEUserIDsByTaskInfo(
		Object prgCtx,
		Assoc DDMData,
		Dynamic taskInfo,
		String StepTypeName
	)
		if $KPODDM.isEmpty(DDMData, "DDMID") || $KPODDM.isEmpty(DDMData, "ProjectID")
			return $KPODDM.ok({})
		end
		if $KPODDM.isEmpty(taskInfo) || !($KPODDM.isRecArray(taskInfo) || $KPODDM.isRecord(taskInfo))
			return $KPODDM.ok({})
		end
		
		Assoc res
		List performerIDs
		if $KPODDM.WorkUtils.isOrchestraStep(taskInfo)
			res = $KPODDM.WorkUtils.getOrchestraStepPerformersByTaskInfo(prgCtx, taskInfo)
			if !res.ok
				return res
			end
			performerIDs = res.value
		else
			res = $KPODDM.WorkUtils.getPerformerId(taskInfo)
			if !res.ok
				return res
			end
			
			if $KPODDM.isNotEmpty(res.value)
				performerIDs = {res.value}
			end
		end
		
		performerIDs = $KPODDM.cleanList(performerIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		if $KPODDM.isEmpty(performerIDs)
			return $KPODDM.ok({})
		end
		
		Assoc taskInfoData = $KPODDM.isRecArray(taskInfo) ? Assoc.FromRecord(taskInfo[1]) : Assoc.FromRecord(taskInfo)
		res = $KPODDM.WFRoleTaskAssignmentUtils.GetActiveRoleTaskAssignmentsForPerformers(
			prgCtx,
			DDMData.DDMID,
			taskInfoData.SubWorkTask_WorkID,
			StepTypeName,
			performerIDs
		)
		if !res.ok
			return res
		end
		
		if $KPODDM.isEmpty(res.value)
			$KPODDM.Logger.logWarning(
				"No active role task assignments found. DDMID '%DDMID%', WFID '%WFID%', performers '%PERFORMERS%'",
				assoc{
					"DDMID": DDMData.DDMID,
					"WFID": taskInfoData.SubWorkTask_WorkID,
					"PERFORMERS": performerIDs
				}
			)
			return $KPODDM.ok({})
		end
		
		List targetDisciplineIDs = {}
		Dynamic assignment
		for assignment in res.value
			targetDisciplineIDs = List.SetAdd(targetDisciplineIDs, assignment.TargetDisciplineID)
		end
		
		targetDisciplineIDs = $KPODDM.cleanList(targetDisciplineIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		if $KPODDM.isEmpty(targetDisciplineIDs)
			return $KPODDM.ok({})
		end
		
		List dleUserIDs
		Integer targetDisciplineID
		for targetDisciplineID in targetDisciplineIDs
			res = $KPODDM.DisciplinesExtendedUtils.GetDDMDisciplineTaskParticipants(
				prgCtx,
				DDMData.ProjectID,
				targetDisciplineID,
				undefined, //CurrentPerformerID
				DDMData.DDMID,
				true, // includeGroupsInRecipients
				false // includeSharedMail
			)
			if !res.ok
				return res
			end
			Assoc participants = res.value
			
			if $KPODDM.isNotEmpty(participants.ResponsibleEngineers)
				dleUserIDs = List.SetUnion(dleUserIDs, participants.ResponsibleEngineers)
			else
				dleUserIDs = List.SetUnion(dleUserIDs, participants.GroupUsers)
			end
		end
		
		dleUserIDs = $KPODDM.cleanList(dleUserIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		
		// Текущий исполнитель получает письмо как assignee, поэтому из DLE-тега его исключаем
		List filteredDLEUserIDs = {}
		Integer dleUserID
		for dleUserID in dleUserIDs
			continueif dleUserID in performerIDs > 0
			filteredDLEUserIDs = List.SetAdd(filteredDLEUserIDs, dleUserID)
		end
		
		filteredDLEUserIDs = $KPODDM.cleanList(filteredDLEUserIDs, IntegerType, /*uniqueOnly*/true, /*removeEmpty*/true)
		return $KPODDM.ok(filteredDLEUserIDs)
	end
	
	/*
	 * Закрывает все активные связи задачи заполнения ролей DDM для указанного шага
	 */
	function Assoc CloseActiveRoleTaskAssignmentsForStep(
		Object prgCtx,
		Integer DDMID,
		Integer WFID,
		String StepTypeName,
		String Status = 'reinitialized',
		Integer EventUserID = undefined,
		String EventComment = 'Role filling task assignments reinitialized for new round'
	)
		if $KPODDM.isEmpty(DDMID) || $KPODDM.isEmpty(WFID) || $KPODDM.isEmpty(StepTypeName) || $KPODDM.isEmpty(Status)
			return $KPODDM.err('DDMID, WFID, StepTypeName and Status are required')
		end
		
		String query = 	'select ' +
						'	ID, ' +
						'	SourceDisciplineID, ' +
						'	TargetDisciplineID, ' +
						'	CurrentPerformerID ' +
						'from KPO_DDM_WF_RoleTaskAssignments ' +
						'where DDMID = :A1 ' +
						'  and WFID = :A2 ' +
						'  and StepTypeName = :A3 ' +
						'  and IsActive = 1'
		
		Assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {DDMID, WFID, StepTypeName})
		if !res.ok
			return $KPODDM.err('Failed to get active role task assignments for step. ' + res.errMsg)
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.ok()
		end
		
		Dynamic row
		for row in res.value
			Assoc rec = Assoc.FromRecord(row)
			
			query = 'update KPO_DDM_WF_RoleTaskAssignments ' +
					'set Status = :A1, ' +
					'	IsActive = 0, ' +
					'	CompletedAt = getdate(), ' +
					'	CompletedBy = :A2, ' +
					'	CompletedReason = :A3, ' +
					'	UpdatedAt = getdate() ' +
					'where ID = :A4'
			
			res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {Status, EventUserID, EventComment, rec.ID})
			if !res.ok
				return $KPODDM.err('Failed to close active role task assignment. ' + res.errMsg)
			end
			
			res = .AddRoleTaskAssignmentHistory(
				prgCtx,
				rec.ID,
				DDMID,
				WFID,
				StepTypeName,
				rec.SourceDisciplineID,
				rec.TargetDisciplineID,
				rec.CurrentPerformerID,
				rec.CurrentPerformerID,
				Status,
				EventUserID,
				EventComment
			)
			if !res.ok
				return res
			end
		end
		
		return $KPODDM.ok()
	end
	
	private function void _test(dynamic res = undefined, object prgCtx = $SSCommon.Utils.getAdminPrgCtx())
		EchoInfo('start test')
		
		/*
			ResolveDDMRoleFillingTaskPerformersByDDMID
		*/
		// OK: AssignmentSource = 'responsible'
//		res = .ResolveDDMRoleFillingTaskPerformersByDDMID(prgCtx, 70, 103)
		
		// OK: AssignmentSource = 'group'
//		res = .ResolveDDMRoleFillingTaskPerformersByDDMID(prgCtx, 32, 72)
		
		// ERR: Cannot resolve DDM role filling task performers. Target discipline 121 (PED_Lead Civil) has no responsible engineers and group 2002 is empty.
//		res = .ResolveDDMRoleFillingTaskPerformersByDDMID(prgCtx, 18, 3)

		// ERR: Cannot resolve DDM role filling task performers. Target discipline 135 (Central Maintenance Team) has no responsible engineers and no group.
//		res = .ResolveDDMRoleFillingTaskPerformersByDDMID(prgCtx, 20, 31)
		
//		EchoInfo(res.errMsg)
//		EchoInfo($tst.FormatUtils.AssocToPrettyString(res.value))

		EchoInfo('end test')
	end
end