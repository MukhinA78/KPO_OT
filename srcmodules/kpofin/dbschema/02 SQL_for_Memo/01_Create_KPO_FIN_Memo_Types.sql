CREATE TABLE KPO_FIN_Memo_Types (
	Attr_RecordID numeric(10) IDENTITY,
	Attr_MemoType nvarchar(100) NOT NULL,
	showInAttr int NULL DEFAULT (1),
	showInSearch int NULL DEFAULT (1),
	CONSTRAINT PK_KPO_FIN_Memo_Types PRIMARY KEY CLUSTERED (Attr_RecordID),
	CONSTRAINT KEY_FIN_Memo_Type UNIQUE (Attr_MemoType)
)
ON [PRIMARY]

GO
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'Quality Bank', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'KTO&CPC', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'DISTRIBUTION', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'Refunding', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'Payment to Contractors', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'Corporate Card', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'Balance corrections', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'Tax payment', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'Enviroment, Land, fines', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'HR memorandums', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'Employee payments', 1, 1)
INSERT KPO_FIN_Memo_Types( Attr_MemoType, showInAttr, showInSearch) VALUES ( N'PSA', 1, 1)
GO