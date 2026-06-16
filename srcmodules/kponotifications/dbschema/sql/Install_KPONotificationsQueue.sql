IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPONotificationsQueue') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [KPONotificationsQueue](
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[NodeID] [bigint] NOT NULL,
	[RuleID] [int] NOT NULL,
	[WriteTime] [datetime] NOT NULL,
	[eMail] [nvarchar](100) NOT NULL,
	[cc] [nvarchar](max) NULL,
	[Recipient] [nvarchar](200) NULL,
	[SingleSend] [int] NULL,
	[NextTime] datetime null,
	[ExtendedStrData] nvarchar(max) null,
	[ExtendedIntData] bigint null
)')
END