IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_EDPM_DDMList' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_EDPM_DDMList(
		ID bigint IDENTITY,
		ContractorID int not null,
		ContractorName nvarchar(200) not null,
		ContractID int not null,
		ContractName nvarchar(200) not null,
		ProjectDependency nvarchar(100) null,
		ProjectID int not null,
		ProjectName nvarchar(max) not null,
		CreateDate datetime DEFAULT GETDATE(),
		ModifyDate datetime DEFAULT GETDATE(),
		CONSTRAINT KPO_EDPM__UniqueKeyDDMList UNIQUE( ProjectID )
	)
	ON [PRIMARY]'
	)
END