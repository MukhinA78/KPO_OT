/****** Object:  View [dbo].[KPO_MARKETING_MemoCustPay]    Script Date: 11.01.2023 15:10:55 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER   view [dbo].[KPO_MARKETING_MemoCustPay] as
  SELECT A.ID
      ,A2.ValStr as MemoNumber
	  ,A3.ValDate as MemoDate
	  ,A4.ValStr as Subject
	  ,A5.ValStr as Sum1
	  ,A6.ValStr as Sum2
	  ,A7.ValStr as Month
	  ,A8.ValStr as Year
	  ,A9.ValDate as PaymentDueDate
	  ,A10.ValStr as ProductService
	  ,A11.ValStr as Status


  FROM LLAttrData A
  LEFT JOIN DTreeCore D on D.DataID = A.ID
  LEFT JOIN LLAttrData A2 on A.ID = A2.ID and A2.AttrID = 21
  LEFT JOIN LLAttrData A3 on A.ID = A3.ID and A3.AttrID = 3
  LEFT JOIN LLAttrData A4 on A.ID = A4.ID and A4.AttrID = 29
  LEFT JOIN LLAttrData A5 on A.ID = A5.ID and A5.AttrID = 7
  LEFT JOIN LLAttrData A6 on A.ID = A6.ID and A6.AttrID = 10
  LEFT JOIN LLAttrData A7 on A.ID = A7.ID and A7.AttrID = 19 
  LEFT JOIN LLAttrData A8 on A.ID = A8.ID and A8.AttrID = 20
  LEFT JOIN LLAttrData A9 on A.ID = A9.ID and A9.AttrID = 12
  LEFT JOIN LLAttrData A10 on A.ID = A10.ID and A10.AttrID = 53
  LEFT JOIN LLAttrData A11 on A.ID = A11.ID and A11.AttrID = 14
  
  WHERE (A.AttrID = 1) AND (A.DefID in (select Cat.DataID from DTreeCore Cat where Cat.Name = 'Memorandum for Marketing Customs Payments'))
  AND (SELECT SubType FROM DTreeCore WHERE DataID = A.ID) = 848
  AND (D.Deleted = 0)
  AND D.ParentID not in (select Q.DataID from DTreeCore Q where Q.Name = 'Marketing Processes')
  
GO


