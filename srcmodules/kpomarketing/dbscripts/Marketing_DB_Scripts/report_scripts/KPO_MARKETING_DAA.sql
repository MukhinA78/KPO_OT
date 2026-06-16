
/****** Object:  View [dbo].[KPO_MARKETING_DAA]    Script Date: 11.01.2023 15:09:39 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE OR ALTER     view [dbo].[KPO_MARKETING_DAA] as
  
SELECT A.ID
      ,A2.ValInt as Number
	  ,A3.ValStr as Contractor
	  ,A4.ValStr as Product
	  ,A5.ValStr as Contract
	  ,DateName(Month, A6.ValDate) as Month
	  ,A7.ValStr as VolumeNet
	  ,(ISNULL(A8.ValStr,'0') + '.' + ISNULL(A9.ValStr,'00')) as Amount
	  ,A10.ValStr as Status
	  ,A11.ValDate as SignDate
	  ,A12.ValStr as MonthD
	  ,A13.ValStr as YearD
	  
  FROM LLAttrData A
  LEFT JOIN DTreeCore D on D.DataID = A.ID
  LEFT JOIN LLAttrData A2 on A.ID = A2.ID and A2.AttrID = 67
  LEFT JOIN LLAttrData A3 on A.ID = A3.ID and A3.AttrID = 43
  LEFT JOIN LLAttrData A4 on A.ID = A4.ID and A4.AttrID = 61
  LEFT JOIN LLAttrData A5 on A.ID = A5.ID and A5.AttrID = 35
  LEFT JOIN LLAttrData A6 on A.ID = A6.ID and A6.AttrID = 63
  LEFT JOIN LLAttrData A7 on A.ID = A7.ID and A7.AttrID = 20
  LEFT JOIN LLAttrData A8 on A.ID = A8.ID and A8.AttrID = 19
  LEFT JOIN LLAttrData A9 on A.ID = A9.ID and A9.AttrID = 60
  LEFT JOIN LLAttrData A10 on A.ID = A10.ID and A10.AttrID = 13
  LEFT JOIN LLAttrData A11 on A.ID = A11.ID and A11.AttrID = 3
  LEFT JOIN LLAttrData A12 on A.ID = A12.ID and A12.AttrID = 69
  LEFT JOIN LLAttrData A13 on A.ID = A13.ID and A13.AttrID = 71
 
  WHERE (A.AttrID = 1) AND (A.DefID in (select Cat.DataID from DTreeCore Cat where Cat.Name = 'Raw gas DAA'))
  AND (SELECT SubType FROM DTreeCore WHERE DataID = A.ID) = 848
  AND (D.Deleted = 0)
  AND A2.ValInt is not Null

  UNION ALL

  SELECT A.ID
      ,A2.ValInt as Number
	  ,A3.ValStr as Contractor
	  ,A4.ValStr as Product
	  ,A5.ValStr as Contract
	  ,DateName(Month, A6.ValDate) as Month
	  ,A7.ValStr as VolumeNet
	  ,(ISNULL(A8.ValStr,'0') + '.' + ISNULL(A9.ValStr,'00')) as Amount
	  ,A10.ValStr as Status
	  ,A11.ValDate as SignDate
	  ,A12.ValStr as MonthD
	  ,A13.ValStr as YearD
	  
  FROM LLAttrData A
  LEFT JOIN DTreeCore D on D.DataID = A.ID
  LEFT JOIN LLAttrData A2 on A.ID = A2.ID and A2.AttrID = 76
  LEFT JOIN LLAttrData A3 on A.ID = A3.ID and A3.AttrID = 43
  LEFT JOIN LLAttrData A4 on A.ID = A4.ID and A4.AttrID = 67
  LEFT JOIN LLAttrData A5 on A.ID = A5.ID and A5.AttrID = 35
  LEFT JOIN LLAttrData A6 on A.ID = A6.ID and A6.AttrID = 69
  LEFT JOIN LLAttrData A7 on A.ID = A7.ID and A7.AttrID = 20
  LEFT JOIN LLAttrData A8 on A.ID = A8.ID and A8.AttrID = 61
  LEFT JOIN LLAttrData A9 on A.ID = A9.ID and A9.AttrID = 62
  LEFT JOIN LLAttrData A10 on A.ID = A10.ID and A10.AttrID = 13
  LEFT JOIN LLAttrData A11 on A.ID = A11.ID and A11.AttrID = 3
  LEFT JOIN LLAttrData A12 on A.ID = A12.ID and A12.AttrID = 72
  LEFT JOIN LLAttrData A13 on A.ID = A13.ID and A13.AttrID = 75
 
  WHERE (A.AttrID = 1) AND (A.DefID in (select Cat.DataID from DTreeCore Cat where Cat.Name = 'DAA UGC'))
  AND (SELECT SubType FROM DTreeCore WHERE DataID = A.ID) = 848
  AND (D.Deleted = 0)
  AND A2.ValInt is not Null

  UNION ALL

  SELECT A.ID
      ,A2.ValInt as Number
	  ,A3.ValStr as Contractor
	  ,A4.ValStr as Product
	  ,A5.ValStr as Contract
	  ,DateName(Month, A6.ValDate) as Month
	  ,A7.ValStr as VolumeNet
	  ,(ISNULL(A8.ValStr,'0') + '.' + ISNULL(A9.ValStr,'00')) as Amount
	  ,A10.ValStr as Status
	  ,A11.ValDate as SignDate
	  ,A12.ValStr as MonthD
	  ,A13.ValStr as YearD
	  
  FROM LLAttrData A
  LEFT JOIN DTreeCore D on D.DataID = A.ID
  LEFT JOIN LLAttrData A2 on A.ID = A2.ID and A2.AttrID = 57
  LEFT JOIN LLAttrData A3 on A.ID = A3.ID and A3.AttrID = 43
  LEFT JOIN LLAttrData A4 on A.ID = A4.ID and A4.AttrID = 53
  LEFT JOIN LLAttrData A5 on A.ID = A5.ID and A5.AttrID = 35
  LEFT JOIN LLAttrData A6 on A.ID = A6.ID and A6.AttrID = 55
  LEFT JOIN LLAttrData A7 on A.ID = A7.ID and A7.AttrID = 20
  LEFT JOIN LLAttrData A8 on A.ID = A8.ID and A8.AttrID = 62
  LEFT JOIN LLAttrData A9 on A.ID = A9.ID and A9.AttrID = 63
  LEFT JOIN LLAttrData A10 on A.ID = A10.ID and A10.AttrID = 13
  LEFT JOIN LLAttrData A11 on A.ID = A11.ID and A11.AttrID = 3
  LEFT JOIN LLAttrData A12 on A.ID = A12.ID and A12.AttrID = 59
  LEFT JOIN LLAttrData A13 on A.ID = A13.ID and A13.AttrID = 61
 
  WHERE (A.AttrID = 1) AND (A.DefID in (select Cat.DataID from DTreeCore Cat where Cat.Name = 'DAA Sweet fuel gas'))
  AND (SELECT SubType FROM DTreeCore WHERE DataID = A.ID) = 848
  AND (D.Deleted = 0)
  AND A2.ValInt is not Null

  UNION ALL

  SELECT A.ID
      ,A2.ValInt as Number
	  ,A3.ValStr as Contractor
	  ,A4.ValStr as Product
	  ,A5.ValStr as Contract
	  ,DateName(Month, A6.ValDate) as Month --A6.ValDate as DateSign
	  ,A7.ValStr as VolumeNet
	  ,ISNULL(A8.ValStr,'0.00') as Amount
	  ,A10.ValStr as Status
	  ,A11.ValDate as SignDate
	  ,A12.ValStr as MonthD
	  ,A13.ValStr as YearD
	  
  FROM LLAttrData A
  LEFT JOIN DTreeCore D on D.DataID = A.ID
  LEFT JOIN LLAttrData A2 on A.ID = A2.ID and A2.AttrID = 76
  LEFT JOIN LLAttrData A3 on A.ID = A3.ID and A3.AttrID = 34
  LEFT JOIN LLAttrData A4 on A.ID = A4.ID and A4.AttrID = 67
  LEFT JOIN LLAttrData A5 on A.ID = A5.ID and A5.AttrID = 35
  LEFT JOIN LLAttrData A6 on A.ID = A6.ID and A6.AttrID = 69
  LEFT JOIN LLAttrData A7 on A.ID = A7.ID and A7.AttrID = 20
  LEFT JOIN LLAttrData A8 on A.ID = A8.ID and A8.AttrID = 62
  LEFT JOIN LLAttrData A10 on A.ID = A10.ID and A10.AttrID = 13
  LEFT JOIN LLAttrData A11 on A.ID = A11.ID and A11.AttrID = 3
  LEFT JOIN LLAttrData A12 on A.ID = A12.ID and A12.AttrID = 72
  LEFT JOIN LLAttrData A13 on A.ID = A13.ID and A13.AttrID = 75
 
  WHERE (A.AttrID = 1) AND (A.DefID in (select Cat.DataID from DTreeCore Cat where Cat.Name = 'DAA Dry Gas Transportation'))
  AND (SELECT SubType FROM DTreeCore WHERE DataID = A.ID) = 848
  AND (D.Deleted = 0)
  AND A2.ValInt is not Null

GO


