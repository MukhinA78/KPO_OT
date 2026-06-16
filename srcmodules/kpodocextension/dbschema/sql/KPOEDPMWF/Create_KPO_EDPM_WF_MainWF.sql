
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_WF_MainWF') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_WF_MainWF](
		ID bigint IDENTITY(1,1),
		WFID bigint not null,
		StartDate datetime null,
		EndDatePlan datetime null,
		EndDate datetime null, 
		ReviewDaysCount int null,
		Status nvarchar(50) null,
		Comment nvarchar(max) null,
	
	CONSTRAINT [KPO_EDPM_WF_MainWF_PK] PRIMARY KEY ([ID] ASC)
	)
	')
END

GO