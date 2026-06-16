IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('SSEmailTemplates') AND type = 'U')
BEGIN
	EXEC(
		'CREATE TABLE [SSEmailTemplates](
			[ID] [int] IDENTITY(1,1) NOT NULL,
			[TemplateID] [varchar](24) NOT NULL,
			[Name] [nvarchar](50) NULL,
			[Subject] [nvarchar](max) NULL,
			[Message] [nvarchar](max) NULL
		) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
		
		CREATE UNIQUE CLUSTERED INDEX [CIX_TemplateID] ON [SSEmailTemplates]
		(
			[TemplateID] ASC
		)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]'
	)
END 