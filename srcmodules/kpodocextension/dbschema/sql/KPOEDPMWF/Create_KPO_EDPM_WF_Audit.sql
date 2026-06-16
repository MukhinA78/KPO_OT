IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_WF_Audit') AND type = 'U' )
BEGIN
	EXEC('
	CREATE TABLE [KPO_EDPM_WF_Audit](
		ID bigint IDENTITY(1,1),
		MainWFID bigint null,
		SubWFID bigint null,
		DocID bigint null,
		UserID bigint not null,
		AuditDate datetime DEFAULT GETDATE(),
		Action nvarchar(50) null,
		Comment nvarchar(max) null,
	
	CONSTRAINT [KPO_EDPM_WF_Audit_PK] PRIMARY KEY ([ID] ASC)
	)
	')
END

GO