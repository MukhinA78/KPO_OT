CREATE TABLE KPO_FIN_TRDocTypes (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_DocType nvarchar(100) NOT NULL,
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_FIN_TRDocTypes PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO