CREATE TABLE KPO_EDPM_Transmittal_Audit (
	[ID] numeric(10) IDENTITY,
	[NodeID] bigint NULL,
	[NodeName] nvarchar(254) NULL,
	[To] nvarchar(254) NULL,
	[From] nvarchar(254) NULL,
	[Performer] nvarchar(254) NULL,
	[Status] nvarchar(254) NULL,
	[Date] datetime default getDate(),
	[Discipline] nvarchar(254) NULL,
	CONSTRAINT PK_KPO_EDPM_Transmittal_Audit PRIMARY KEY CLUSTERED ([ID])
)
ON [PRIMARY]
GO