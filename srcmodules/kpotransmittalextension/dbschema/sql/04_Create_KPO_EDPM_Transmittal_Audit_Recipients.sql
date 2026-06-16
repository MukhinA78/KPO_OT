
IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_EDPM_Transmittal_Audit_Recipients') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [dbo].[KPO_EDPM_Transmittal_Audit_Recipients](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[AuditID] [bigint] NOT NULL,
	[DisciplineID] [bigint] NOT NULL,
	[UserID] [bigint] NOT NULL,
CONSTRAINT [PK_KPO_EDPM_Transmittal_Audit_Recipients] PRIMARY KEY CLUSTERED ([ID] ASC)	
)
')
END