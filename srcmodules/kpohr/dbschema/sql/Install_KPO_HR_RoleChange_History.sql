IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_RoleChange_History') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPO_HR_RoleChange_History](
	[Id] [int] IDENTITY(1,1) NOT NULL,
	[UserAcc] [nvarchar](250) NULL,
	[UserID] [int] NOT NULL,
	[Type] [nvarchar](250) NULL,
	[Description] [nvarchar](max) NULL,
	[Processed] [bit] DEFAULT 0,
	[EventDate] [datetime] DEFAULT GETDATE()
) ON [PRIMARY]')
END