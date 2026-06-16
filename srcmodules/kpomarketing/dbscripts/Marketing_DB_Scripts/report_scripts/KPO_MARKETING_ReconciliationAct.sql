USE [csdev214]
GO

/****** Object:  View [dbo].[KPO_MARKETING_ReconciliationAct]    Script Date: 11.01.2023 15:13:59 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER   view [dbo].[KPO_MARKETING_ReconciliationAct] as
  SELECT A.ID
      ,D.Name as DocumentName
	  ,A3.ValStr as ReconciliationPeriod
	  ,A4.ValStr as Status
	  ,A5.ValStr as BeginningBalanceSRD
	  ,A6.ValStr as ChargedSRD
	  ,A7.ValStr as ReducedSRD
	  ,A8.ValStr as PaidSRD
	  ,A9.ValStr as ReturnedSRD
	  ,A10.ValStr as ClosingBalanceSRD
	  ,A11.ValStr as BeginningBalanceKPO
	  ,A12.ValStr as ChargedKPO
	  ,A13.ValStr as ReducedKPO
	  ,A14.ValStr as PaidKPO
	  ,A15.ValStr as ReturnedKPO
	  ,A16.ValStr as ClosingBalanceKPO
	  ,A17.ValStr as Year

  FROM LLAttrData A
  LEFT JOIN DTreeCore D on D.DataID = A.ID
  LEFT JOIN LLAttrData A2 on A.ID = A2.ID and A2.AttrID = 2
  LEFT JOIN LLAttrData A3 on A.ID = A3.ID and A3.AttrID = 3
  LEFT JOIN LLAttrData A4 on A.ID = A4.ID and A4.AttrID = 11
  LEFT JOIN LLAttrData A5 on A.ID = A5.ID and A5.AttrID = 13
  LEFT JOIN LLAttrData A6 on A.ID = A6.ID and A6.AttrID = 14
  LEFT JOIN LLAttrData A7 on A.ID = A7.ID and A7.AttrID = 15
  LEFT JOIN LLAttrData A8 on A.ID = A8.ID and A8.AttrID = 16
  LEFT JOIN LLAttrData A9 on A.ID = A9.ID and A9.AttrID = 17
  LEFT JOIN LLAttrData A10 on A.ID = A10.ID and A10.AttrID = 18
  LEFT JOIN LLAttrData A11 on A.ID = A11.ID and A11.AttrID = 20
  LEFT JOIN LLAttrData A12 on A.ID = A12.ID and A12.AttrID = 21
  LEFT JOIN LLAttrData A13 on A.ID = A13.ID and A13.AttrID = 22
  LEFT JOIN LLAttrData A14 on A.ID = A14.ID and A14.AttrID = 23
  LEFT JOIN LLAttrData A15 on A.ID = A15.ID and A15.AttrID = 24
  LEFT JOIN LLAttrData A16 on A.ID = A16.ID and A16.AttrID = 25
  LEFT JOIN LLAttrData A17 on A.ID = A17.ID and A17.AttrID = 26
  WHERE (A.AttrID = 1) AND (A.DefID in (select Cat.DataID from DTreeCore Cat where Cat.Name = 'Reconciliation Act for Marketing Customs Payments'))
  AND (SELECT SubType FROM DTreeCore WHERE DataID = A.ID) = 848
  AND (D.Deleted = 0)
  AND D.ParentID not in (select Q.DataID from DTreeCore Q where Q.Name = 'Marketing Processes')

GO


