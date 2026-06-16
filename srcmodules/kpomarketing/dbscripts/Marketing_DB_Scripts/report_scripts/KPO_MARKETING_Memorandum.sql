/****** Object:  View [dbo].[KPO_MARKETING_Memorandum]    Script Date: 11.01.2023 15:12:41 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER   view [dbo].[KPO_MARKETING_Memorandum] as
  SELECT A.ID
      ,A2.ValStr as MemoType
	  ,A3.ValDate as MemoDate
	  ,A4.ValStr as ProductService
	  ,A5.ValStr as Status 
	  ,A6.ValStr as MemoNumber
	  ,A7.ValStr as Receiver
	  ,A8.ValStr as Sender
	  ,A9.ValLong as MemoSubject
	  ,A10.ValStr as Destination
	  
	  
	  
  FROM LLAttrData A
  LEFT JOIN DTreeCore D on D.DataID = A.ID
  LEFT JOIN LLAttrData A2 on A.ID = A2.ID and A2.AttrID = 92
  LEFT JOIN LLAttrData A3 on A.ID = A3.ID and A3.AttrID = 3
  LEFT JOIN LLAttrData A4 on A.ID = A4.ID and A4.AttrID = 53
  LEFT JOIN LLAttrData A5 on A.ID = A5.ID and A5.AttrID = 14
  LEFT JOIN LLAttrData A6 on A.ID = A6.ID and A6.AttrID = 21
  LEFT JOIN LLAttrData A7 on A.ID = A7.ID and A7.AttrID = 31
  LEFT JOIN LLAttrData A8 on A.ID = A8.ID and A8.AttrID = 36
  LEFT JOIN LLAttrData A9 on A.ID = A9.ID and A9.AttrID = 125
  LEFT JOIN LLAttrData A10 on A.ID = A10.ID and A10.AttrID = 134
  
 
  WHERE (A.AttrID = 1) AND (A.DefID in (select Cat.DataID from DTreeCore Cat where Cat.Name = 'Memorandum'))
  AND (SELECT SubType FROM DTreeCore WHERE DataID = A.ID) = 848
  AND (D.Deleted = 0)
  AND A6.ValStr is not Null
  
GO


