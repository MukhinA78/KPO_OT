IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_WF_SubWF_Performers') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_WF_SubWF_Performers](
		ID bigint IDENTITY(1,1),
		SubWFID bigint not null,
		UserID bigint not null,
		StartDate datetime null,
		Status nvarchar(50) null,
		Comment nvarchar(max) null,
	
	CONSTRAINT [KPO_EDPM_WF_SubWF_Performers_PK] PRIMARY KEY ([ID] ASC)
	)
	')
END

GO