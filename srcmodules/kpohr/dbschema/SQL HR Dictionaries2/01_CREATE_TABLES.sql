IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_E_Jobs') AND type = 'U' )
BEGIN
	EXEC('
		CREATE TABLE KPO_HR_E_Jobs (
		  Attr_RecordID numeric(10) IDENTITY,
		  Attr_SapKey nvarchar(10) NOT NULL,
		  Attr_Name nvarchar(256) NOT NULL,
		  Attr_Shortname nvarchar(50) NULL,
		  Attr_Description nvarchar(256) NULL,
		  showInAttr int NULL DEFAULT (1),
		  showInSearch int NULL DEFAULT (1),
		  CONSTRAINT PK_HR_E_Jobs PRIMARY KEY CLUSTERED (Attr_RecordID),
		  CONSTRAINT UK_HR_E_Jobs UNIQUE (Attr_SapKey)
		)
	')
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_E_Departments') AND type = 'U' )
BEGIN
	EXEC('
		CREATE TABLE KPO_HR_E_Departments (
		  Attr_RecordID numeric(10) IDENTITY,
		  Attr_SapKey nvarchar(10) NOT NULL,
		  Attr_Name nvarchar(256) NOT NULL,
		  Attr_Shortname nvarchar(50) NULL,
		  Attr_Description nvarchar(256) NULL,
		  showInAttr int NULL DEFAULT (1),
		  showInSearch int NULL DEFAULT (1),
		  CONSTRAINT PK_HR_E_Departments PRIMARY KEY CLUSTERED (Attr_RecordID),
		  CONSTRAINT UK_HR_E_Departments UNIQUE (Attr_SapKey)
		)
	')
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_E_Divisions') AND type = 'U' )
BEGIN
	EXEC('
		CREATE TABLE KPO_HR_E_Divisions (
		  Attr_RecordID numeric(10) IDENTITY,
		  Attr_SapKey nvarchar(10) NOT NULL,
		  Attr_Name nvarchar(256) NOT NULL,
		  Attr_Shortname nvarchar(50) NULL,
		  Attr_Description nvarchar(256) NULL,
		  showInAttr int NULL DEFAULT (1),
		  showInSearch int NULL DEFAULT (1),
		  CONSTRAINT PK_HR_E_Divisions PRIMARY KEY CLUSTERED (Attr_RecordID),
		  CONSTRAINT UK_HR_E_Divisions UNIQUE (Attr_SapKey)
		)
	')
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_E_ContractTypes') AND type = 'U' )
BEGIN
	EXEC('
		CREATE TABLE KPO_HR_E_ContractTypes (
		  Attr_RecordID numeric(10) IDENTITY,
		  Attr_SapKey nvarchar(10) NOT NULL,
		  Attr_Name nvarchar(256) NOT NULL,
		  showInAttr int NULL DEFAULT (1),
		  showInSearch int NULL DEFAULT (1),
		  CONSTRAINT PK_HR_E_ContractTypes PRIMARY KEY CLUSTERED (Attr_RecordID),
		  CONSTRAINT UK_HR_E_ContractTypes UNIQUE (Attr_SapKey)
		)
	')
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_E_Companies') AND type = 'U' )
BEGIN
	EXEC('
		CREATE TABLE KPO_HR_E_Companies (
		  Attr_RecordID numeric(10) IDENTITY,
		  Attr_SapKey nvarchar(10) NOT NULL,
		  Attr_Name nvarchar(256) NOT NULL,
		  showInAttr int NULL DEFAULT (1),
		  showInSearch int NULL DEFAULT (1),
		  CONSTRAINT PK_HR_E_Companies PRIMARY KEY CLUSTERED (Attr_RecordID),
		  CONSTRAINT UK_HR_E_Companies UNIQUE (Attr_SapKey)
		)
	')
END
GO

IF NOT EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID('KPO_HR_WSUpdateLog') AND type = 'U' )
BEGIN
	EXEC('
		CREATE TABLE KPO_HR_WSUpdateLog (
		  ID int IDENTITY,
		  nodeID int NOT NULL,
		  timestamp datetime NULL DEFAULT (getdate()),
		  status bit NULL,
		  message varchar(250) NULL
		)
	')
END
GO
