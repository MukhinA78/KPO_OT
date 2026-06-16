IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_PermissionsMapping') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_HR_PermissionsMapping](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[ClassificationId] [int] NOT NULL,
	[DocumentTypeId] [int] NOT NULL,
	[GroupOrRole] [nvarchar](50) NOT NULL,
	[Permission] [int] NOT NULL
) ON [PRIMARY]')
END