IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('PMEDocs_CreatedCompaundDocs') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE [PMEDocs_CreatedCompaundDocs](
	[NodeID] [int] NOT NULL,
	[NodeName] [nvarchar](256) NULL,
	[IsCategoryCreated] [bit] NOT NULL CONSTRAINT [DF_PMEDocs_CreatedCompaundDocs_IsCategoryCreated]  DEFAULT ((0))
	CONSTRAINT [PK_PMEDocs_CreatedCompaundDocs] PRIMARY KEY CLUSTERED 
	(
		[NodeID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]')
END