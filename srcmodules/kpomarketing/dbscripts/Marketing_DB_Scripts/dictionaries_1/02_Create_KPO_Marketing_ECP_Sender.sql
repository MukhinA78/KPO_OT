begin transaction;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_ECP_Sender]') AND type in (N'U'))
drop table KPO_Marketing_ECP_Sender;

CREATE TABLE [dbo].[KPO_Marketing_ECP_Sender](
    [Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,    
    [Attr_FirstNameEng] [nvarchar](200) NULL,
    [Attr_FirstNameRus] [nvarchar](200) NULL,
	[Attr_FromFirstName] [nvarchar](200) NULL,
	[Attr_SecondNameEng] [nvarchar](200) NULL,
	[Attr_SecondNameRus] [nvarchar](200) NULL,
	[Attr_FromSecondName] [nvarchar](200) NULL,
	[Attr_PositionEng] [nvarchar](200) NULL,
	[Attr_PositionRus] [nvarchar](200) NULL,
    [showInAttr] [int] NULL DEFAULT (1),
    [showInSearch] [int] NULL DEFAULT (1),
    CONSTRAINT [PK_Marketing_ECP_Sender] PRIMARY KEY CLUSTERED(Attr_RecordID)  
)
ON [PRIMARY]
GO
SET IDENTITY_INSERT KPO_Marketing_ECP_Sender ON
GO
INSERT KPO_Marketing_ECP_Sender(Attr_RecordID, Attr_FirstNameEng, Attr_FirstNameRus, Attr_FromFirstName, Attr_SecondNameEng, Attr_SecondNameRus, Attr_FromSecondName,  Attr_PositionEng, Attr_PositionRus, showInAttr, showInSearch) 
VALUES (1, N'Yelena', N'Елена',  N'Елены',  N'Stepanenko',  N'Степаненко', N'Степаненко', N'Marketing Business Support Manager', N'Начальника отдела по поддержке бизнес процессов маркетинга', 1, 1);
INSERT KPO_Marketing_ECP_Sender(Attr_RecordID, Attr_FirstNameEng, Attr_FirstNameRus, Attr_FromFirstName, Attr_SecondNameEng, Attr_SecondNameRus, Attr_FromSecondName,  Attr_PositionEng, Attr_PositionRus, showInAttr, showInSearch) 
VALUES (2, N'Almasbek', N'Алмасбек',  N'Алмасбека',  N'Mukhashov',  N'Мухашов', N'Мухашова', N'Marketing Director', N'Директора по маркетингу', 1, 1);
GO
SET IDENTITY_INSERT KPO_Marketing_ECP_Sender OFF
GO
commit transaction;


