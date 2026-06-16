begin transaction;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_ECP_Receiver]') AND type in (N'U'))
drop table KPO_Marketing_ECP_Receiver;

CREATE TABLE [dbo].[KPO_Marketing_ECP_Receiver](
    [Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,    
    [Attr_FirstNameEng] [nvarchar](200) NULL,
    [Attr_FirstNameRus] [nvarchar](200) NULL,
	[Attr_ToFirstName] [nvarchar](200) NULL,
	[Attr_SecondNameEng] [nvarchar](200) NULL,
	[Attr_SecondNameRus] [nvarchar](200) NULL,
	[Attr_ToSecondName] [nvarchar](200) NULL,
	[Attr_PositionEng] [nvarchar](200) NULL,
	[Attr_PositionRus] [nvarchar](200) NULL,
    [showInAttr] [int] NULL DEFAULT (1),
    [showInSearch] [int] NULL DEFAULT (1),
    CONSTRAINT [PK_Marketing_ECP_Receiver] PRIMARY KEY CLUSTERED(Attr_RecordID)  
)
ON [PRIMARY]
GO
SET IDENTITY_INSERT KPO_Marketing_ECP_Receiver ON
GO
INSERT KPO_Marketing_ECP_Receiver(Attr_RecordID, Attr_FirstNameEng, Attr_FirstNameRus, Attr_ToFirstName, Attr_SecondNameEng, Attr_SecondNameRus, Attr_ToSecondName,  Attr_PositionEng, Attr_PositionRus, showInAttr, showInSearch) 
VALUES (1, N'Simone', N'Симоне',  N'Симону',  N'Zilocchi',  N'Цилокки', N'Цилокки',  N'Financial Controller', N'Финансовому Контролёру', 1, 1);
INSERT KPO_Marketing_ECP_Receiver(Attr_RecordID, Attr_FirstNameEng, Attr_FirstNameRus, Attr_ToFirstName, Attr_SecondNameEng, Attr_SecondNameRus, Attr_ToSecondName,  Attr_PositionEng, Attr_PositionRus, showInAttr, showInSearch) 
VALUES (2, N'Askhat', N'Асхат',  N'Асхату',  N'Abeldinov',  N'Абельдинов', N'Абельдинову',  N'Financial Accounting and Reporting Manager', N'Начальнику отдела по финансовому учету и отчетности', 1, 1);
GO
SET IDENTITY_INSERT KPO_Marketing_ECP_Receiver OFF
GO
commit transaction;

