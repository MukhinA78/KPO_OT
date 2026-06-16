
GO

/****** Object:  Index [IDX_FinanceDTreeInvoice_DataID]    Script Date: 5/23/2026 5:20:02 PM ******/
DROP INDEX [IDX_FinanceDTreeInvoice_DataID] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_AssignedTo]    Script Date: 5/23/2026 5:20:47 PM ******/
DROP INDEX [kpo_fin_dtreecore_AssignedTo] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_Deleted]    Script Date: 5/23/2026 5:21:51 PM ******/
DROP INDEX [kpo_fin_dtreecore_Deleted] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_Guid]    Script Date: 5/23/2026 5:22:13 PM ******/
DROP INDEX [kpo_fin_dtreecore_Guid] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_Index1]    Script Date: 5/23/2026 5:22:41 PM ******/
DROP INDEX [kpo_fin_dtreecore_Index1] ON [dbo].[KPO_FIN_DTreeCore] WITH ( ONLINE = OFF )
GO

/****** Object:  Index [kpo_fin_dtreecore_Index1]    Script Date: 5/23/2026 5:22:41 PM ******/
DROP INDEX [kpo_fin_dtreecore_Index2] ON [dbo].[KPO_FIN_DTreeCore] WITH ( ONLINE = OFF )
GO

/****** Object:  Index [kpo_fin_dtreecore_Index1]    Script Date: 5/23/2026 5:22:41 PM ******/
DROP INDEX [kpo_fin_dtreecore_Index3] ON [dbo].[KPO_FIN_DTreeCore] WITH ( ONLINE = OFF )
GO

/****** Object:  Index [kpo_fin_dtreecore_Index1]    Script Date: 5/23/2026 5:22:41 PM ******/
DROP INDEX [kpo_fin_dtreecore_Index1] ON [dbo].[KPO_FIN_DTreeCore] WITH ( ONLINE = OFF )
GO

/****** Object:  Index [kpo_fin_dtreecore_ModifiedBy]    Script Date: 5/23/2026 5:23:47 PM ******/
DROP INDEX [kpo_fin_dtreecore_ModifiedBy] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_ModifyDate]    Script Date: 5/23/2026 5:24:19 PM ******/
DROP INDEX [kpo_fin_dtreecore_ModifyDate] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_OpinionSummary]    Script Date: 5/23/2026 5:24:50 PM ******/
DROP INDEX [kpo_fin_dtreecore_OpinionSummary] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_ParentID]    Script Date: 5/23/2026 5:25:31 PM ******/
DROP INDEX [kpo_fin_dtreecore_ParentID] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_Primary]    Script Date: 5/23/2026 5:25:49 PM ******/
DROP INDEX [kpo_fin_dtreecore_Primary] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_Primary2]    Script Date: 5/23/2026 5:26:29 PM ******/
DROP INDEX [kpo_fin_dtreecore_Primary2] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_Reserved]    Script Date: 5/23/2026 5:26:49 PM ******/
DROP INDEX [kpo_fin_dtreecore_Reserved] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_SubType]    Script Date: 5/23/2026 5:27:11 PM ******/
DROP INDEX [kpo_fin_dtreecore_SubType] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_Types]    Script Date: 5/23/2026 5:27:30 PM ******/
DROP INDEX [kpo_fin_dtreecore_Types] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [kpo_fin_dtreecore_VersionNum]    Script Date: 5/23/2026 5:27:57 PM ******/
DROP INDEX [kpo_fin_dtreecore_VersionNum] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [Recd_kpo_fin_dtreecore_Index1]    Script Date: 5/23/2026 5:28:24 PM ******/
DROP INDEX [Recd_kpo_fin_dtreecore_Index1] ON [dbo].[KPO_FIN_DTreeCore]
GO

/****** Object:  Index [IDX_FinanceInvoice_DataID]    Script Date: 5/23/2026 5:28:50 PM ******/
DROP INDEX [IDX_FinanceInvoice_DataID] ON [dbo].[KPO_FIN_LLAttrData]
GO

/****** Object:  Index [IDX_FinanceInvoice_FI]    Script Date: 5/23/2026 5:29:14 PM ******/
DROP INDEX [IDX_FinanceInvoice_FI] ON [dbo].[KPO_FIN_LLAttrData]
GO

/****** Object:  Index [IDX_PostingYear_DisplayValue]    Script Date: 5/23/2026 5:29:31 PM ******/
DROP INDEX [IDX_PostingYear_DisplayValue] ON [dbo].[KPO_FIN_LLAttrData]
GO

/****** Object:  Index [KPO_FIN_LLAttrData_Index1]    Script Date: 5/23/2026 5:29:57 PM ******/
DROP INDEX [KPO_FIN_LLAttrData_Index1] ON [dbo].[KPO_FIN_LLAttrData]
GO

/****** Object:  Index [KPO_FIN_LLAttrData_Index2]    Script Date: 5/23/2026 5:30:15 PM ******/
DROP INDEX [KPO_FIN_LLAttrData_Index2] ON [dbo].[KPO_FIN_LLAttrData]
GO

/****** Object:  Index [[KPO_InitiateWF_Index1]    Script Date: 5/23/2026 5:31:15 PM ******/
DROP INDEX [[KPO_InitiateWF_Index1] ON [dbo].[KPO_InitiateWF_Data]
GO

/****** Object:  Index [KPO_InitiateWF_Index2]    Script Date: 5/23/2026 5:31:34 PM ******/
DROP INDEX [KPO_InitiateWF_Index2] ON [dbo].[KPO_InitiateWF_Data]
GO

/****** Object:  Index [KPO_InitiateWF_Index3]    Script Date: 5/23/2026 5:31:52 PM ******/
DROP INDEX [KPO_InitiateWF_Index3] ON [dbo].[KPO_InitiateWF_Data]
GO

/****** Object:  Index [KPO_InitiateWF_Index4]    Script Date: 5/23/2026 5:32:06 PM ******/
DROP INDEX [KPO_InitiateWF_Index4] ON [dbo].[KPO_InitiateWF_Data]
GO

/****** Object:  Index [KPO_InitiateWF_Index5]    Script Date: 5/23/2026 5:32:23 PM ******/
DROP INDEX [KPO_InitiateWF_Index5] ON [dbo].[KPO_InitiateWF_Data]
GO