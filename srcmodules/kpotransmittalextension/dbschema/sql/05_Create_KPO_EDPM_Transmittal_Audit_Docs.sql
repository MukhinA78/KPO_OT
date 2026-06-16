
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_Transmittal_Audit_Docs') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [dbo].[KPO_EDPM_Transmittal_Audit_Docs](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditID] [bigint] NOT NULL,
	[DocID] [bigint] NOT NULL,
	[RevisionID] [bigint] NOT NULL,
CONSTRAINT [PK_KPO_EDPM_Transmittal_Audit_Docs] PRIMARY KEY CLUSTERED ([ID] ASC)	
)
')
END