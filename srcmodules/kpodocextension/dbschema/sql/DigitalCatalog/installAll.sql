IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_Settings' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_DDCatalog_Settings(
		ID bigint IDENTITY,
		NodeID bigint not null,
		Settings nvarchar( max ) null
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_PrCreationQueue' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_DDCatalog_PrCreationQueue(
		ID bigint IDENTITY,
		PrCompaundID bigint not null,
		PrformerID int not null,
		Status nvarchar( 20 ) null,
		cDate datetime DEFAULT GETDATE()
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_LLAttrDataExtension' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_DDCatalog_LLAttrDataExtension(
		ID bigint IDENTITY,

		NodeID bigint not null,
		CatID bigint not null,
		AttrID int null,
		AttrType int null,
		Value nvarchar(max)DEFAULT null
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_LLAttrDefExtension' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE SEQUENCE KPO_DDCatalog_LLAttrDefExtension_Attr_seq
	START WITH 500
	INCREMENT BY 1 ;
	CREATE TABLE KPO_DDCatalog_LLAttrDefExtension(
		ID bigint IDENTITY,
		CatID bigint null,
		AttrID bigint NOT NULL  DEFAULT (NEXT VALUE FOR KPO_DDCatalog_LLAttrDefExtension_Attr_seq),
		AttrName nvarchar(100) null,
		AttrType int null,
		Def nvarchar(max)DEFAULT null
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDCatalog_CompletionHistory' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_DDCatalog_CompletionHistory(
		ID bigint IDENTITY,
		NodeID bigint not null,
		StatusID int not null,
		StatusTxt nvarchar(50) not null,
		eDate datetime DEFAULT GETDATE(),
		Message nvarchar(255)DEFAULT null
	)
	ON [PRIMARY]'
	)
END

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

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_EDPM_DDMDocumentsRoles' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_EDPM_DDMDocumentsRoles(
		ID bigint IDENTITY,
		DocumentID bigint not null,
		DisciplineID int null,
		DisciplineText nvarchar(max) null,
		RoleID int null,
		RoleText nvarchar(max) null,
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID( 'KPO_DDM_WWork_Extension' ) AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_DDM_WWork_Extension(
		ID bigint IDENTITY,
		CtrlWorkID bigint not null,
		CtrlSubWorkID bigint null,
		CtrlTaskID int null,
		WorkID bigint null,
		SubWorkID bigint null,
		TaskID int null,
		StatusID int null,
		DisciplinesIDS nvarchar(max) null,
		DDMID int null,
		DisciplineID int null,
		eDate datetime DEFAULT GETDATE()
	)
	ON [PRIMARY]'
	)
END