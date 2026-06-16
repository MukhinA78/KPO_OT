use [OTCS_PROD];

WITH cte AS (
    SELECT 
        DataID,
        ROW_NUMBER() OVER (
            PARTITION BY 
                DataID
            ORDER BY 
                DataID
        ) row_num
     FROM 
        KPO_FIN_DTreeCore
)
DELETE FROM cte
WHERE row_num > 1;

WITH cte AS (
    SELECT 
        DataID,
        ROW_NUMBER() OVER (
            PARTITION BY 
                DataID
            ORDER BY 
                DataID
        ) row_num
     FROM 
        KPO_FIN_LLAttrData
)
DELETE FROM cte
WHERE row_num > 1;

/****** Object:  Index [DTree_Index1]    Script Date: 5/23/2026 4:12:05 PM ******/
CREATE UNIQUE CLUSTERED INDEX [kpo_fin_dtreecore_Index1] ON [dbo].[KPO_FIN_DTreeCore]
(
	[OwnerID] ASC,
	[DataID] ASC,
	[Deleted] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

/****** Object:  Index [DTree_Guid]    Script Date: 5/23/2026 4:10:54 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [kpo_fin_dtreecore_Guid] ON [dbo].[KPO_FIN_DTreeCore]
(
	[GUID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

/****** Object:  Index [DTree_Primary]    Script Date: 5/23/2026 4:19:57 PM ******/
CREATE UNIQUE NONCLUSTERED INDEX [kpo_fin_dtreecore_Primary] ON [dbo].[KPO_FIN_DTreeCore]
(
	[ParentID] ASC,
	[OwnerID] ASC,
	[Name] ASC,
	[Deleted] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX index2
ON [dbo].[KPONotificationsSent] ([NodeID],[RuleID],[Date])
INCLUDE ([SingleSend])
GO

DROP INDEX KPO_FIN_LLAttrData.IDX_FinanceInvoice_DataID;

CREATE UNIQUE NONCLUSTERED INDEX [IDX_FinanceInvoice_DataID] 
ON [KPO_FIN_LLAttrData] ([DataID]);
GO