IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_WF_DocList') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_WF_DocList](
		ID bigint IDENTITY(1,1),
		WFMainID bigint not null,
		Compound_ID bigint not null,
		Release_ID bigint not null,
		DocTitleEng nvarchar(255) null,
		DocTitleRu nvarchar(255) null,
		DocKPONumber nvarchar(64) null,
		DocSupNumber nvarchar(64) null,
		Revision nvarchar(10) null,
		ReturnCode_ID int null,
		ReturnCode_Name nvarchar(255) null,
	
	CONSTRAINT [KPO_EDPM_WF_DocList_PK] PRIMARY KEY ([ID] ASC)
	)
	')
END

GO