begin transaction;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_ECP_Period]') AND type in (N'U'))
drop table KPO_Marketing_ECP_Period;

CREATE TABLE [dbo].[KPO_Marketing_ECP_Period](
    [Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,    
    [Attr_MonthEng] [nvarchar](100) NULL,
    [Attr_MonthRus] [nvarchar](100) NULL,
	[Attr_MonthRusB] [nvarchar](100) NULL,
    [showInAttr] [int] NULL DEFAULT (1),
    [showInSearch] [int] NULL DEFAULT (1),
    CONSTRAINT [PK_Marketing_ECP_Period] PRIMARY KEY CLUSTERED(Attr_RecordID)  
)
ON [PRIMARY]
GO
SET IDENTITY_INSERT KPO_Marketing_ECP_Period ON
GO
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (1, N'January', N'январе', N'январь', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (2, N'February', N'феврале', N'февраль', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (3, N'March', N'марте', N'март', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (4, N'April', N'апреле', N'апрель', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (5, N'May', N'мае', N'май', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (6, N'June', N'июне', N'июнь', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (7, N'July', N'июле', N'июль', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (8, N'August', N'августе', N'август', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (9, N'September', N'сентябре', N'сентябрь', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (10, N'October', N'октябре', N'октябрь', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (11, N'November', N'ноябре', N'ноябрь', 1, 1);
INSERT KPO_Marketing_ECP_Period(Attr_RecordID, Attr_MonthEng, Attr_MonthRus, Attr_MonthRusB, showInAttr, showInSearch) VALUES (12, N'December', N'декабре', N'декабрь', 1, 1);
GO
SET IDENTITY_INSERT KPO_Marketing_ECP_Period OFF
GO
commit transaction;
