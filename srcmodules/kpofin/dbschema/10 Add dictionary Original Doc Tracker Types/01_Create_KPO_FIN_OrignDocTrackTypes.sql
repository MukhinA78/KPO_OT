CREATE TABLE KPO_FIN_OrignDocTrackTypes (
	[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
	[Attr_Type] [nvarchar](250) NULL,
	[showInAttr] [int] NULL DEFAULT 1,
	[showInSearch] [int] NULL DEFAULT 1,
	CONSTRAINT PK_KPO_FIN_OrignDocTrackTypes PRIMARY KEY CLUSTERED (Attr_RecordID)
)
ON [PRIMARY]
