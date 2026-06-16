IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_EDPM_DDMDocumentsList' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_EDPM_DDMDocumentsList(
		ID bigint IDENTITY,
		DDMID bigint not null,
		ContractorDocNum nvarchar(200) not null,
		KPODocNum nvarchar(200) null,
		DocumentName nvarchar(max) not null,
		CompaundID bigint null,
		Discipline nvarchar(max) null,
		StatusInt int null,
		StatusText nvarchar(100) null,
		Locked bit default 0,
		CreateDate datetime DEFAULT GETDATE(),
		ModifyDate datetime DEFAULT GETDATE(),
		LeadsData nvarchar(max) not null,
		CONSTRAINT KPO_EDPM__UniqueKeyDDMDocumentsList UNIQUE( DDMID, ContractorDocNum )
	)
	ON [PRIMARY]'
	)
END