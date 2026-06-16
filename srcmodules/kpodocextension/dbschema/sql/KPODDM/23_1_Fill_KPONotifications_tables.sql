set xact_abort on;

begin try
	begin transaction;

	-- !!! Node ID of DDM workflow must be inserted after success release transport deploy
	declare @WFMapID bigint;

	declare @StepID int = 2; -- Fixed value

	print N'Cheking WFMapID ...';

	if @WFMapID is null
	begin
		raiserror(N'WFMapID was not resolved.', 16, 1);
	end;

	print concat(N'WFMapID = ', @WFMapID);

	/*
	 * 1. KPONotificationsAttrsMap
	 */

	print N'Upserting KPONotificationsAttrsMap...';

	declare @Attrs table (
		NickName nvarchar(100) not null,
		AttrType int null,
		AliaceType nvarchar(100) not null,
		ServiceID int not null
	);

	insert into @Attrs (NickName, AttrType, AliaceType, ServiceID)
	values
		(N'KPODDM_TaskTitle', NULL, N'service', 21004),
		(N'KPODDM_TaskLink', NULL, N'service', 21006),
		(N'KPODDM_ProjectName', NULL, N'service', 21003),
		(N'KPODDM_DueDate', NULL, N'service', 21002),
		(N'KPODDM_DDMId', NULL, N'service', 21001),
		(N'KPODDM_DLENameFormatted', NULL, N'service', 21008),
		(N'KPODDM_AssigneeNameFormatted', NULL, N'service', 21007),
		(N'KPODDM_EISNameFormatted', NULL, N'service', 21009),
		(N'KPODDM_OtcsUrl', NULL, N'service', 21005);

	insert into dbo.KPONotificationsAttrsMap (
		NickName,
		CatID,
		AttrID,
		AttrType,
		AliaceType,
		ServiceID,
		MapID
	)
	select
		a.NickName,
		NULL,
		NULL,
		a.AttrType,
		a.AliaceType,
		a.ServiceID,
		NULL
	from @Attrs a
	where not exists (
		select 1
		from dbo.KPONotificationsAttrsMap m
		where m.NickName = a.NickName
	);

	update m
	set
		m.CatID = NULL,
		m.AttrID = NULL,
		m.AttrType = a.AttrType,
		m.AliaceType = a.AliaceType,
		m.ServiceID = a.ServiceID,
		m.MapID = NULL
	from dbo.KPONotificationsAttrsMap m
	join @Attrs a
		on a.NickName = m.NickName;

	/*
	 * 2. Resolve actual alias IDs on target environment
	 */

	declare
		@Alias_TaskTitle bigint,
		@Alias_TaskLink bigint,
		@Alias_ProjectName bigint,
		@Alias_DueDate bigint,
		@Alias_DDMId bigint,
		@Alias_DLENameFormatted bigint,
		@Alias_AssigneeNameFormatted bigint,
		@Alias_EISNameFormatted bigint,
		@Alias_OtcsUrl bigint;

	select @Alias_TaskTitle = ID
	from dbo.KPONotificationsAttrsMap
	where NickName = N'KPODDM_TaskTitle';

	select @Alias_TaskLink = ID
	from dbo.KPONotificationsAttrsMap
	where NickName = N'KPODDM_TaskLink';

	select @Alias_ProjectName = ID
	from dbo.KPONotificationsAttrsMap
	where NickName = N'KPODDM_ProjectName';

	select @Alias_DueDate = ID
	from dbo.KPONotificationsAttrsMap
	where NickName = N'KPODDM_DueDate';

	select @Alias_DDMId = ID
	from dbo.KPONotificationsAttrsMap
	where NickName = N'KPODDM_DDMId';

	select @Alias_DLENameFormatted = ID
	from dbo.KPONotificationsAttrsMap
	where NickName = N'KPODDM_DLENameFormatted';

	select @Alias_AssigneeNameFormatted = ID
	from dbo.KPONotificationsAttrsMap
	where NickName = N'KPODDM_AssigneeNameFormatted';

	select @Alias_EISNameFormatted = ID
	from dbo.KPONotificationsAttrsMap
	where NickName = N'KPODDM_EISNameFormatted';

	select @Alias_OtcsUrl = ID
	from dbo.KPONotificationsAttrsMap
	where NickName = N'KPODDM_OtcsUrl';

	if @Alias_TaskTitle is null
		or @Alias_TaskLink is null
		or @Alias_ProjectName is null
		or @Alias_DueDate is null
		or @Alias_DDMId is null
		or @Alias_DLENameFormatted is null
		or @Alias_AssigneeNameFormatted is null
		or @Alias_EISNameFormatted is null
		or @Alias_OtcsUrl is null
	begin
		raiserror(N'One or more KPODDM aliases were not resolved.', 16, 1);
	end;

	/*
	 * 3. KPONotificationsMap
	 */

	print N'Upserting KPONotificationsMap...';

	declare @Rules table (
		Name nvarchar(100) not null,
		Description nvarchar(max) not null,
		SingleSend bit null,
		MessageTemplateID nvarchar(100) null,
		Aliaces nvarchar(max) null,
		Actions nvarchar(max) null,
		[From] nvarchar(300) not null,
		IsActive bit null,
		IsUnsubscribe bit null,
		UsubscribeTemplateID nvarchar(100) null,
		IsRecipientsNull nvarchar(100) null,
		EnableSend bit null,
		RepeatInterval int null,
		RuleType int not null,
		DayMask int not null,
		HourMask int null,
		MinuteMask int null
	);

	insert into @Rules (
		Name,
		Description,
		SingleSend,
		MessageTemplateID,
		Aliaces,
		Actions,
		[From],
		IsActive,
		IsUnsubscribe,
		UsubscribeTemplateID,
		IsRecipientsNull,
		EnableSend,
		RepeatInterval,
		RuleType,
		DayMask,
		HourMask,
		MinuteMask
	)
	values
		(
			N'DDMTaskDueDate',
			N'DDM: "DDM Task Due Date Reminder"',
			1,
			N'DDMTaskDueDate',
			concat(N'[', @Alias_DDMId, N',', @Alias_DueDate, N',', @Alias_ProjectName, N',', @Alias_TaskTitle, N',', @Alias_OtcsUrl, N',', @Alias_TaskLink, N']'),
			NULL,
			N'',
			1,
			0,
			N'',
			N'',
			1,
			1,
			2,
			127,
			16777215,
			1
		),
		(
			N'DDMTaskDueDateApproachin',
			N'DDM: "DDM Task Due Date Approaching"',
			1,
			N'DDMTaskDueDateApproachin',
			concat(N'[', @Alias_DDMId, N',', @Alias_AssigneeNameFormatted, N',', @Alias_ProjectName, N',', @Alias_DueDate, N']'),
			NULL,
			N'',
			1,
			0,
			N'',
			N'',
			1,
			1,
			2,
			127,
			16777215,
			1
		),
		(
			N'DDMTaskDueToday',
			N'DDM: "DDM Task Due Today"',
			1,
			N'DDMTaskDueToday',
			concat(N'[', @Alias_DDMId, N',', @Alias_ProjectName, N',', @Alias_AssigneeNameFormatted, N',', @Alias_DueDate, N',', @Alias_DLENameFormatted, N',', @Alias_EISNameFormatted, N']'),
			NULL,
			N'',
			1,
			0,
			N'',
			N'',
			1,
			1,
			2,
			127,
			16777215,
			1
		),
		(
			N'OverdueDDMTask',
			N'DDM: "Overdue DDM Task"',
			1,
			N'OverdueDDMTask',
			concat(N'[', @Alias_AssigneeNameFormatted, N',', @Alias_ProjectName, N',', @Alias_DDMId, N',', @Alias_DueDate, N',', @Alias_TaskTitle, N',', @Alias_OtcsUrl, N',', @Alias_TaskLink, N']'),
			NULL,
			N'',
			1,
			0,
			N'',
			N'',
			1,
			1,
			2,
			127,
			16777215,
			1
		);

	insert into dbo.KPONotificationsMap (
		Name,
		Description,
		SingleSend,
		MessageTemplateID,
		Aliaces,
		Actions,
		[From],
		IsActive,
		IsUnsubscribe,
		UsubscribeTemplateID,
		IsRecipientsNull,
		EnableSend,
		RepeatInterval,
		RuleType,
		WFMapID,
		DayMask,
		HourMask,
		MinuteMask
	)
	select
		r.Name,
		r.Description,
		r.SingleSend,
		r.MessageTemplateID,
		r.Aliaces,
		r.Actions,
		r.[From],
		r.IsActive,
		r.IsUnsubscribe,
		r.UsubscribeTemplateID,
		r.IsRecipientsNull,
		r.EnableSend,
		r.RepeatInterval,
		r.RuleType,
		@WFMapID,
		r.DayMask,
		r.HourMask,
		r.MinuteMask
	from @Rules r
	where not exists (
		select 1
		from dbo.KPONotificationsMap m
		where m.Name = r.Name
	);

	update m
	set
		m.Description = r.Description,
		m.SingleSend = r.SingleSend,
		m.MessageTemplateID = r.MessageTemplateID,
		m.Aliaces = r.Aliaces,
		m.Actions = r.Actions,
		m.[From] = r.[From],
		m.IsActive = r.IsActive,
		m.IsUnsubscribe = r.IsUnsubscribe,
		m.UsubscribeTemplateID = r.UsubscribeTemplateID,
		m.IsRecipientsNull = r.IsRecipientsNull,
		m.EnableSend = r.EnableSend,
		m.RepeatInterval = r.RepeatInterval,
		m.RuleType = r.RuleType,
		m.WFMapID = @WFMapID,
		m.DayMask = r.DayMask,
		m.HourMask = r.HourMask,
		m.MinuteMask = r.MinuteMask
	from dbo.KPONotificationsMap m
	join @Rules r
		on r.Name = m.Name;

	/*
	 * 4. Resolve actual Rule IDs
	 */

	declare
		@Rule_DDMTaskDueDate bigint,
		@Rule_DDMTaskDueDateApproachin bigint,
		@Rule_DDMTaskDueToday bigint,
		@Rule_OverdueDDMTask bigint;

	select @Rule_DDMTaskDueDate = ID
	from dbo.KPONotificationsMap
	where Name = N'DDMTaskDueDate';

	select @Rule_DDMTaskDueDateApproachin = ID
	from dbo.KPONotificationsMap
	where Name = N'DDMTaskDueDateApproachin';

	select @Rule_DDMTaskDueToday = ID
	from dbo.KPONotificationsMap
	where Name = N'DDMTaskDueToday';

	select @Rule_OverdueDDMTask = ID
	from dbo.KPONotificationsMap
	where Name = N'OverdueDDMTask';

	if @Rule_DDMTaskDueDate is null
		or @Rule_DDMTaskDueDateApproachin is null
		or @Rule_DDMTaskDueToday is null
		or @Rule_OverdueDDMTask is null
	begin
		raiserror(N'One or more DDM notification rules were not resolved.', 16, 1);
	end;

	/*
	 * 5. KPONotificationsWFConditions
	 *
	 * Fixed values:
	 * AttrID = 13
	 * AttrType = -7
	 */

	print N'Upserting KPONotificationsWFConditions...';

	declare @Conditions table (
		RuleID bigint not null,
		IsGroup bit null,
		GroupID bigint null,
		ConditionType nvarchar(50) not null,
		StepID bigint null,
		AttrID int null,
		AttrType int null,
		DictID int null,
		DictField int null,
		[Condition] nvarchar(50) null,
		Operand nvarchar(50) null,
		GroupOperand nvarchar(50) null,
		OrderNum int null,
		GroupOrderNum int null,
		CheckValue nvarchar(max) null,
		fromSQL nvarchar(max) null
	);

	insert into @Conditions (
		RuleID,
		IsGroup,
		GroupID,
		ConditionType,
		StepID,
		AttrID,
		AttrType,
		DictID,
		DictField,
		[Condition],
		Operand,
		GroupOperand,
		OrderNum,
		GroupOrderNum,
		CheckValue,
		fromSQL
	)
	values
		(@Rule_DDMTaskDueDate, NULL, NULL, N'attribute', @StepID, 13, -7, NULL, NULL, N'equal', N'', N'', 1, NULL, N'{D:Now:+2D}', N''),
		(@Rule_DDMTaskDueDateApproachin, NULL, NULL, N'attribute', @StepID, 13, -7, NULL, NULL, N'equal', N'', N'', 1, NULL, N'{D:Now:+1D}', N''),
		(@Rule_DDMTaskDueToday, NULL, NULL, N'attribute', @StepID, 13, -7, NULL, NULL, N'equal', N'', N'', 1, NULL, N'{D:Now}', N''),
		(@Rule_OverdueDDMTask, NULL, NULL, N'attribute', @StepID, 13, -7, NULL, NULL, N'equal', N'', N'', 1, NULL, N'{D:Now:-1D}', N'');

	insert into dbo.KPONotificationsWFConditions (
		RuleID,
		IsGroup,
		GroupID,
		ConditionType,
		StepID,
		AttrID,
		AttrType,
		DictID,
		DictField,
		[Condition],
		Operand,
		GroupOperand,
		OrderNum,
		GroupOrderNum,
		CheckValue,
		fromSQL
	)
	select
		c.RuleID,
		c.IsGroup,
		c.GroupID,
		c.ConditionType,
		c.StepID,
		c.AttrID,
		c.AttrType,
		c.DictID,
		c.DictField,
		c.[Condition],
		c.Operand,
		c.GroupOperand,
		c.OrderNum,
		c.GroupOrderNum,
		c.CheckValue,
		c.fromSQL
	from @Conditions c
	where not exists (
		select 1
		from dbo.KPONotificationsWFConditions x
		where x.RuleID = c.RuleID
			and x.ConditionType = c.ConditionType
			and x.StepID = c.StepID
			and x.AttrID = c.AttrID
			and x.AttrType = c.AttrType
			and x.[Condition] = c.[Condition]
			and x.CheckValue = c.CheckValue
	);

	update x
	set
		x.IsGroup = c.IsGroup,
		x.GroupID = c.GroupID,
		x.DictID = c.DictID,
		x.DictField = c.DictField,
		x.Operand = c.Operand,
		x.GroupOperand = c.GroupOperand,
		x.OrderNum = c.OrderNum,
		x.GroupOrderNum = c.GroupOrderNum,
		x.fromSQL = c.fromSQL
	from dbo.KPONotificationsWFConditions x
	join @Conditions c
		on x.RuleID = c.RuleID
		and x.ConditionType = c.ConditionType
		and x.StepID = c.StepID
		and x.AttrID = c.AttrID
		and x.AttrType = c.AttrType
		and x.[Condition] = c.[Condition]
		and x.CheckValue = c.CheckValue;

	/*
	 * 6. KPONotificationsRecipientsMap
	 */

	print N'Upserting KPONotificationsRecipientsMap...';

	declare @Recipients table (
		RuleID bigint not null,
		[Type] nvarchar(30) not null,
		CatID bigint null,
		AttrID int null,
		AttrSource nvarchar(30) null,
		UserID bigint null,
		GroupID bigint null,
		UGName nvarchar(300) null,
		eMail nvarchar(100) null,
		ServiceID int null,
		MapID bigint null,
		StepID int null
	);

	insert into @Recipients (
		RuleID,
		[Type],
		CatID,
		AttrID,
		AttrSource,
		UserID,
		GroupID,
		UGName,
		eMail,
		ServiceID,
		MapID,
		StepID
	)
	values
		(@Rule_DDMTaskDueDate, N'service', NULL, NULL, N'0', NULL, NULL, N'', N'', 90, @WFMapID, @StepID),
		(@Rule_DDMTaskDueDateApproachin, N'service', NULL, NULL, N'0', NULL, NULL, N'', N'', 91, @WFMapID, @StepID),
		(@Rule_DDMTaskDueDateApproachin, N'service', NULL, NULL, N'0', NULL, NULL, N'', N'', 90, @WFMapID, @StepID),
		(@Rule_DDMTaskDueToday, N'service', NULL, NULL, N'0', NULL, NULL, N'', N'', 92, @WFMapID, @StepID),
		(@Rule_DDMTaskDueToday, N'service', NULL, NULL, N'0', NULL, NULL, N'', N'', 90, @WFMapID, @StepID),
		(@Rule_DDMTaskDueToday, N'service', NULL, NULL, N'0', NULL, NULL, N'', N'', 91, @WFMapID, @StepID),
		(@Rule_OverdueDDMTask, N'service', NULL, NULL, N'0', NULL, NULL, N'', N'', 92, @WFMapID, @StepID);

	insert into dbo.KPONotificationsRecipientsMap (
		RuleID,
		[Type],
		CatID,
		AttrID,
		AttrSource,
		UserID,
		GroupID,
		UGName,
		eMail,
		ServiceID,
		MapID,
		StepID
	)
	select
		r.RuleID,
		r.[Type],
		r.CatID,
		r.AttrID,
		r.AttrSource,
		r.UserID,
		r.GroupID,
		r.UGName,
		r.eMail,
		r.ServiceID,
		r.MapID,
		r.StepID
	from @Recipients r
	where not exists (
		select 1
		from dbo.KPONotificationsRecipientsMap x
		where x.RuleID = r.RuleID
			and x.[Type] = r.[Type]
			and isnull(x.ServiceID, -1) = isnull(r.ServiceID, -1)
			and isnull(x.MapID, -1) = isnull(r.MapID, -1)
			and isnull(x.StepID, -1) = isnull(r.StepID, -1)
	);

	update x
	set
		x.CatID = r.CatID,
		x.AttrID = r.AttrID,
		x.AttrSource = r.AttrSource,
		x.UserID = r.UserID,
		x.GroupID = r.GroupID,
		x.UGName = r.UGName,
		x.eMail = r.eMail
	from dbo.KPONotificationsRecipientsMap x
	join @Recipients r
		on x.RuleID = r.RuleID
		and x.[Type] = r.[Type]
		and isnull(x.ServiceID, -1) = isnull(r.ServiceID, -1)
		and isnull(x.MapID, -1) = isnull(r.MapID, -1)
		and isnull(x.StepID, -1) = isnull(r.StepID, -1);

	/*
	 * 7. Verification output
	 */

	print N'Verification output...';

	select *
	from dbo.KPONotificationsAttrsMap
	where NickName like N'KPODDM%'
	order by ID;

	select *
	from dbo.KPONotificationsMap
	where Name in (
		N'DDMTaskDueDate',
		N'DDMTaskDueDateApproachin',
		N'DDMTaskDueToday',
		N'OverdueDDMTask'
	)
	order by ID;

	select c.*
	from dbo.KPONotificationsWFConditions c
	join dbo.KPONotificationsMap m
		on m.ID = c.RuleID
	where m.Name in (
		N'DDMTaskDueDate',
		N'DDMTaskDueDateApproachin',
		N'DDMTaskDueToday',
		N'OverdueDDMTask'
	)
	order by c.RuleID, c.ID;

	select r.*
	from dbo.KPONotificationsRecipientsMap r
	join dbo.KPONotificationsMap m
		on m.ID = r.RuleID
	where m.Name in (
		N'DDMTaskDueDate',
		N'DDMTaskDueDateApproachin',
		N'DDMTaskDueToday',
		N'OverdueDDMTask'
	)
	order by r.RuleID, r.ServiceID, r.ID;

	commit transaction;

	print N'DDM notifications release data script completed successfully.';
end try
begin catch
	if @@trancount > 0
		rollback transaction;

	declare @ErrorMessage nvarchar(4000) = error_message();
	declare @ErrorSeverity int = error_severity();
	declare @ErrorState int = error_state();

	print N'DDM notifications release data script failed.';
	raiserror(@ErrorMessage, @ErrorSeverity, @ErrorState);
end catch;