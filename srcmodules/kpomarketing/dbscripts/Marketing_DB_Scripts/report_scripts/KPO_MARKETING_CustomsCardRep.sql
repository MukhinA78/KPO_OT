

/****** Object:  View [dbo].[KPO_MARKETING_CustomsCardRep]    Script Date: 11.01.2023 15:08:40 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER   view [dbo].[KPO_MARKETING_CustomsCardRep] as
  SELECT A.ID
      ,A2.ValStr as DocumentNumber
	  ,A3.ValDate as FromDate
	  ,A4.ValDate as ToDate
	  ,A5.ValStr as Contractor
	  ,A6.ValStr as Destination
	  ,A7.ValStr as SapNumber
	  ,A8.ValStr as Status
	  ,CONVERT(varchar(4),Year(A3.ValDate)) as Year
	  
  FROM LLAttrData A
  LEFT JOIN DTreeCore D on D.DataID = A.ID
  LEFT JOIN LLAttrData A2 on A.ID = A2.ID and A2.AttrID = 15
  LEFT JOIN LLAttrData A3 on A.ID = A3.ID and A3.AttrID = 13
  LEFT JOIN LLAttrData A4 on A.ID = A4.ID and A4.AttrID = 14
  LEFT JOIN LLAttrData A5 on A.ID = A5.ID and A5.AttrID = 9
  LEFT JOIN LLAttrData A6 on A.ID = A6.ID and A6.AttrID = 4
  LEFT JOIN LLAttrData A7 on A.ID = A7.ID and A7.AttrID = 16
  LEFT JOIN LLAttrData A8 on A.ID = A8.ID and A8.AttrID = 7
 
  WHERE (A.AttrID = 1) AND (A.DefID in (select Cat.DataID from DTreeCore Cat where Cat.Name = 'Marketing Customs Card Report'))
  AND (SELECT SubType FROM DTreeCore WHERE DataID = A.ID) = 848
  AND (D.Deleted = 0)
  AND D.ParentID not in (select Q.DataID from DTreeCore Q where Q.Name = 'Marketing Processes')
  
GO


