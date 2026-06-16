IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_WF_SubWF') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_WF_SubWF](
		ID bigint IDENTITY(1,1),
		MainWFID bigint not null,
		SubWFID bigint not null,
		Discipline_ID int not null,
		Discipline_Name nvarchar(255) null,
		Role_ID int null,
		Role_Name nvarchar(50) null,
		StartDate datetime null,
		EndDate datetime null, 
		Iteration int null,
		Status nvarchar(50) null,
		Comment nvarchar(max) null,
	
	CONSTRAINT [KPO_EDPM_WF_SubWF_PK] PRIMARY KEY ([ID] ASC)
	)
	')
END

GO