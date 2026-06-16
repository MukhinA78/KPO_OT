CREATE TABLE KPO_FIN_Memo_MenagersRoles (
	Attr_RecordID numeric(10) IDENTITY,
	Attr_Abriviature nvarchar(4) NOT NULL,
	Attr_ECMFinishFolder bigint NULL DEFAULT NULL,
	showInAttr int NULL DEFAULT (1),
	showInSearch int NULL DEFAULT (1),
	CONSTRAINT PK_KPO_FIN_Memo_MenagersRoles PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]

GO
INSERT KPO_FIN_Memo_MenagersRoles( Attr_Abriviature, showInAttr, showInSearch) VALUES ( N'AP', 1, 1)
INSERT KPO_FIN_Memo_MenagersRoles( Attr_Abriviature, showInAttr, showInSearch) VALUES ( N'FA', 1, 1)
INSERT KPO_FIN_Memo_MenagersRoles( Attr_Abriviature, showInAttr, showInSearch) VALUES ( N'Tr', 1, 1)
GO