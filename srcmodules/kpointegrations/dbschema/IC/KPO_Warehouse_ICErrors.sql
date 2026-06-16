CREATE TABLE KPO_Warehouse_ICErrors (
  ID bigint IDENTITY,
  DataID bigint NOT NULL,
  UserID bigint NOT NULL,
  IDate datetime NULL DEFAULT (getdate()),
  ErrMsg nvarchar(max) NULL,
  EmailSent bit NULL DEFAULT (0),
  CONSTRAINT PK_KPO_Warehouse_ICErrors PRIMARY KEY CLUSTERED (ID)
)
ON [PRIMARY]
GO