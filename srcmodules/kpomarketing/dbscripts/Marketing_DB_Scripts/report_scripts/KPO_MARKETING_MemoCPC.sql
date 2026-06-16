
/****** Object:  View [dbo].[KPO_MARKETING_MemoCPC]    Script Date: 11.01.2023 15:10:19 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE OR ALTER     view [dbo].[KPO_MARKETING_MemoCPC] as

SELECT A.ID
      ,A2.ValStr as MemoType
	  ,A3.ValDate as MemoDate
	  ,A4.ValStr as ProductService
	  ,A5.ValStr as Status 
	  ,A6.ValStr as MemoNumber
	  ,A7.ValStr as Receiver
	  ,A8.ValStr as Sender
	  ,A12.ValDate as PaymentDueDate
	  ,isnull(A9.ValStr,'') + ' ' + isnull(A10.ValStr ,'') as PaymentPeriod
	  ,A15.ValStr as CPCRSum
	  ,A16.ValStr as CPCKSum
	  ,A13.ValStr as Value
	  ,A14.ValStr as Destination

	  
  FROM LLAttrData A
  LEFT JOIN DTreeCore D on D.DataID = A.ID
  LEFT JOIN LLAttrData A2 on A.ID = A2.ID and A2.AttrID = 92
  LEFT JOIN LLAttrData A3 on A.ID = A3.ID and A3.AttrID = 3
  LEFT JOIN LLAttrData A4 on A.ID = A4.ID and A4.AttrID = 53
  LEFT JOIN LLAttrData A5 on A.ID = A5.ID and A5.AttrID = 14
  LEFT JOIN LLAttrData A6 on A.ID = A6.ID and A6.AttrID = 21
  LEFT JOIN LLAttrData A7 on A.ID = A7.ID and A7.AttrID = 31
  LEFT JOIN LLAttrData A8 on A.ID = A8.ID and A8.AttrID = 36
  LEFT JOIN LLAttrData A9 on A.ID = A9.ID and A9.AttrID = 105
  LEFT JOIN LLAttrData A10 on A.ID = A10.ID and A10.AttrID = 107
  LEFT JOIN LLAttrData A12 on A.ID = A12.ID and A12.AttrID = 12
  LEFT JOIN LLAttrData A13 on A.ID = A13.ID and A13.AttrID = 115
  LEFT JOIN LLAttrData A14 on A.ID = A14.ID and A14.AttrID = 121
  LEFT JOIN LLAttrData A15 on A.ID = A15.ID and A15.AttrID = 108
  LEFT JOIN LLAttrData A16 on A.ID = A16.ID and A16.AttrID = 109  

  WHERE (A.AttrID = 1) AND (A.DefID in (select Cat.DataID from DTreeCore Cat where Cat.Name = 'Memo for CPC'))
  AND (SELECT SubType FROM DTreeCore WHERE DataID = A.ID) = 848
  AND (D.Deleted = 0)
  AND A6.ValStr is not Null  

  
GO


