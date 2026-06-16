/****** Object:  View [dbo].[KPO_MARKETING_SalesInvoice]    Script Date: 11.01.2023 15:14:50 ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE OR ALTER   view [dbo].[KPO_MARKETING_SalesInvoice] as
  SELECT A.ID
      ,A2.ValStr as Number
	  ,A3.ValDate as Date
	  ,A4.ValStr as Direction
	  ,DateName(Month, A5.ValDate) as Month 
	  ,A6.ValStr as Company
	  ,'?' as ProductPurchased
	  ,'?' as Unit
	  ,A7.ValInt as Volume
	  ,'?' as Currency
	  ,A8.ValStr as Amount
	  ,A9.ValStr as Status
	  ,(select us.FirstName + ' ' + us.LastName from KUAF us where us.ID = (select top 1 WT.SubWorkTask_PerformerID 
	  from WSubWorkTask WT where WT.SubWorkTask_Status = 2 
	  and WT.SubWorkTask_WorkID = W.Work_WorkID)) as Approver
	  ,(select top 1 WT.SubWorkTask_Title 
	  from WSubWorkTask WT where WT.SubWorkTask_Status = 2 
	  and WT.SubWorkTask_WorkID = W.Work_WorkID) as TaskTitle
	  ,W.Work_WorkID as WorkID
	  ,(select top 1 WT.SubWorkTask_PerformerID 
	  from WSubWorkTask WT where WT.SubWorkTask_Status = 2 
	  and WT.SubWorkTask_WorkID = W.Work_WorkID) as TaskID
	  
	  
	  
  FROM LLAttrData A
  LEFT JOIN DTreeCore D on D.DataID = A.ID
  LEFT JOIN LLAttrData A2 on A.ID = A2.ID and A2.AttrID = 5
  LEFT JOIN LLAttrData A3 on A.ID = A3.ID and A3.AttrID = 6
  LEFT JOIN LLAttrData A4 on A.ID = A4.ID and A4.AttrID = 22
  LEFT JOIN LLAttrData A5 on A.ID = A5.ID and A5.AttrID = 20
  LEFT JOIN LLAttrData A6 on A.ID = A6.ID and A6.AttrID = 23
  LEFT JOIN LLAttrData A7 on A.ID = A7.ID and A7.AttrID = 19
  LEFT JOIN LLAttrData A8 on A.ID = A8.ID and A8.AttrID = 21
  LEFT JOIN LLAttrData A9 on A.ID = A9.ID and A9.AttrID = 11
  LEFT JOIN WWork W on (CHARINDEX(Char(39) + 'DocID' + Char(39) + '=' + cast(A.ID as varchar),W.Work_CustomData) > 0)
 
  WHERE (A.AttrID = 1) AND (A.DefID in (select Cat.DataID from DTreeCore Cat where Cat.Name = 'Sales Invoice'))
  AND (SELECT SubType FROM DTreeCore WHERE DataID = A.ID) = 848
  AND (D.Deleted = 0)
  AND A2.ValStr is not Null
  
GO


