IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ScoresMap') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_ScoresMap (
		ID bigint IDENTITY,
		ItemID int,
		SectionName nvarchar(255),
		SectionName_Ru nvarchar(255),
		ScoreType nvarchar(50)
	)
	ON [PRIMARY]'
	)
END

insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 1, N'Quality of Goods / Service (USER)', N'Качество товаров/услуг (ОТДЕЛ-ПОЛЬЗОВАТЕЛЬ)', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 2, N'Quality of Goods / Service (EXPEDITOR)', N'Качество товаров/услуг (ЭКСПЕДИТОР)', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 3, N'Commercial Management', N'Коммерческое управление', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 4, N'Local Content performance', N'Показатели по местному содержанию', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 5, N'Organisation and Facilities', N'Организация и производственные сооружения', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 6, N'Interfaces with KPO', N'Взаимодействие с КПО', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 7, N'Planning and Delivery (USER)', N'Планирование и поставка (ОТДЕЛ-ПОЛЬЗОВАТЕЛЬ)', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 8, N'Planning and Delivery (EXPEDITOR)', N'Планирование и поставка (ЭКСПЕДИТОР)', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 9, N'Managing Subcontractors', N'Управление субподрядчиками', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 10, N'Competency and Training of Contractors personnel', N'Квалификация и обучение персонала подрядчиков', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 11, N'Ethics and Compliance', N'Этические нормы и нормативно-правовое соответствие', N'score' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 12, N'HSE ISSUES', N'ОТ, ТБ и ООС', N'booleanScore' )
insert into KPO_PPA_ScoresMap ( ItemID, SectionName, SectionName_Ru, ScoreType )
	values( 13, N'MIVQ Monitor', N'Монитор', N'MIVQScore' )

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ScoresData') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_ScoresData (
		ID bigint IDENTITY,
		NodeID bigint not null,
		ItemID int,
		Value int,
		AttachID bigint,
		Comments nvarchar( max ),
		Actions nvarchar( max )
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ScoresHistory') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_ScoresHistory (
		ID bigint IDENTITY,
		UserID bigint not null,
		NodeID bigint not null,
		ItemID int,
		Value int,
		AttachID bigint,
		AttachName nvarchar( 255 ),
		Comments nvarchar( max ),
		Actions nvarchar( max ),
		EditDate datetime DEFAULT( getdate() )
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_ReportsHistory') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_ReportsHistory(
		ID bigint IDENTITY,
		UserID bigint not null,
		NodeID bigint not null,
		VersionNum int not null,
		FPAL nvarchar( 50 ),
		FPAL_Description nvarchar( 255 ),
		CreateDate datetime DEFAULT( getdate() )
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_WFHistory') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_WFHistory(
		ID bigint IDENTITY,
		NodeID bigint not null,
		WorkID bigint not null
		ContractNumber nvarchar( 50 ) default null,
		InitiatorID bigint not null,
		InitionDate datetime DEFAULT( getdate() ),
		ComletionDate datetime DEFAULT null
	)
	ON [PRIMARY]'
	)
END

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_PPA_UMDelegates') AND type = 'U')
BEGIN
	EXEC(
	'CREATE TABLE KPO_PPA_UMDelegates(
		ID bigint IDENTITY,
		FBNodeID bigint not null,
		UMID bigint not null,
		DeputyID bigint not null,
		DelegateFrom datetime DEFAULT null,
		DelegateTo datetime DEFAULT null
	)
	ON [PRIMARY]'
	)
END