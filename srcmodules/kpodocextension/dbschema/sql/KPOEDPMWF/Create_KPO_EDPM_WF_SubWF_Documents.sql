IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_WF_SubWF_Documents') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_WF_SubWF_Documents](
		ID bigint IDENTITY(1,1),
		SubWFID bigint not null,
		Compound_ID bigint not null,
		Release_ID bigint not null,
		Status nvarchar(50) null,
		Comment nvarchar(max) null,
	
	CONSTRAINT [KPO_EDPM_WF_SubWF_Documents_PK] PRIMARY KEY ([ID] ASC)
	)
	')
END

GO