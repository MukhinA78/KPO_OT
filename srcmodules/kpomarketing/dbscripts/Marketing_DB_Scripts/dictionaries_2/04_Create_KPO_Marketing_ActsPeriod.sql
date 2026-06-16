begin transaction;
-- Create Marketing_ActsPeriod tables
IF  EXISTS (SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[KPO_Marketing_ActsPeriod]') AND type in (N'U'))
drop table KPO_Marketing_ActsPeriod;

CREATE TABLE [dbo].[KPO_Marketing_ActsPeriod](
[Attr_RecordID] [numeric](10, 0) IDENTITY(1,1) NOT NULL,
[Attr_MonthEng] [nvarchar](50) NOT NULL,
[Attr_MonthRus] [nvarchar](50) NOT NULL,
[showInAttr] [int] NULL,
[showInSearch] [int] NULL,
CONSTRAINT [PK_KPO_Marketing_ActsPeriod] PRIMARY KEY CLUSTERED 
(
[Attr_RecordID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

ALTER TABLE [dbo].[KPO_Marketing_ActsPeriod] ADD  DEFAULT ((1)) FOR [showInAttr]

ALTER TABLE [dbo].[KPO_Marketing_ActsPeriod] ADD  DEFAULT ((1)) FOR [showInSearch]

commit transaction;
