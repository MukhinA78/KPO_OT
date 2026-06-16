CREATE TABLE KPO_FIN_MappingAccountants (
  Attr_RecordID numeric(10) IDENTITY,
  Attr_Acc bigint NULL DEFAULT (NULL),
  Attr_SA bigint NULL DEFAULT (NULL),
  Attr_SH bigint NULL DEFAULT (NULL),
  showInAttr int NULL DEFAULT (1),
  showInSearch int NULL DEFAULT (1),
  CONSTRAINT PK_KPO_FIN_MappingAccountants PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
GO