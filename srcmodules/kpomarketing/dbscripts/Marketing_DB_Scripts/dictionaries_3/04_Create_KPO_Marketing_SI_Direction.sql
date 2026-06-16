begin transaction;

IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_SI_Direction]') AND type in (N'U'))
drop table KPO_Marketing_SI_Direction;

CREATE TABLE [dbo].[KPO_Marketing_SI_Direction](
    [Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,    
    [Attr_DirectionName] [nvarchar](100) NULL,
    [showInAttr] [int] NULL DEFAULT (1),
    [showInSearch] [int] NULL DEFAULT (1),
    CONSTRAINT [PK_KPO_Marketing_SI_Direction] PRIMARY KEY CLUSTERED(Attr_RecordID)  
)
ON [PRIMARY]
GO
SET IDENTITY_INSERT KPO_Marketing_SI_Direction ON
GO
INSERT KPO_Marketing_SI_Direction(Attr_RecordID, Attr_DirectionName, showInAttr, showInSearch) VALUES (1, N'CPC', 1, 1);
INSERT KPO_Marketing_SI_Direction(Attr_RecordID, Attr_DirectionName, showInAttr, showInSearch) VALUES (2, N'AS', 1, 1);
GO
SET IDENTITY_INSERT KPO_Marketing_SI_Direction OFF
GO

commit transaction;