/****** Object:  Table [dbo].[DTreeCore]    Script Date: 2/6/2026 2:42:54 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [KPO_FIN_LLAttrData] (
	[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[DataID] [bigint] NOT NULL,
	[Attr_29513705_2_InvoiceType] int NULL,
	[Attr_29513705_2_InvoiceType_DisplayValue] [nvarchar](255) NULL,
	[Attr_29513705_15_ESFRegNumber] [nvarchar](255) NULL,
	[Attr_29513705_16_CompanyName] [nvarchar](255) NULL,
	[Attr_29513705_34_InvoiceDate] datetime NULL,
	[Attr_29513705_3_PostingYear] int NULL,
	[Attr_29513705_3_PostingYear_DisplayValue] [nvarchar](255) NULL,
	[Attr_29513705_4_FI] [nvarchar](255) NULL,
	[Attr_29513705_20_Reference] [nvarchar](255) NULL,
	[Attr_29513705_5_Assigment] [nvarchar](255) NULL,
	[Attr_29513705_6_AoADNNumber] [nvarchar](255) NULL,
	[Attr_29513705_26_AoADNDate] datetime NULL,
	[Attr_29513705_21_Currency] [nvarchar](255) NULL,
	[Attr_29513705_17_VendorCode] int NULL,
	[Attr_29513705_17_VendorCode_DisplayValue] [nvarchar](255) NULL,
	[Attr_29513705_8_DepartmentCode] int NULL,
	[Attr_29513705_8_DepartmentCode_DisplayValue] [nvarchar](255) NULL,
	[Attr_29513705_9_DueDate] datetime NULL,
	[Attr_29513705_27_ClearingDate] datetime NULL,
	[Attr_29513705_35_ClearingDocument] [nvarchar](255) NULL,
	[Attr_29513705_28_DocumentArchived] datetime NULL,
	[Attr_29513705_29_TransferDateToUD] datetime NULL,
	[Attr_29513705_30_TransferDateFromUD] datetime NULL,
	[Attr_29513705_31_TransferToTrasury] datetime NULL,
	[Attr_29513705_10_Status] int NULL,
	[Attr_29513705_10_Status_DisplayValue] [nvarchar](255) NULL,
	[Attr_29513705_11_Accountant] int NULL,
	[Attr_29513705_11_Accountant_DisplayValue] [nvarchar](255) NULL,
	[Attr_29513705_18_SeniorAccountant] int NULL,
	[Attr_29513705_18_SeniorAccountant_DisplayValue] [nvarchar](255) NULL,
	[Attr_29513705_19_SectionHead] int NULL,
	[Attr_29513705_19_SectionHead_DisplayValue] [nvarchar](255) NULL,
	[Attr_29513705_32_Priority] [nvarchar](255) NULL,
	[Attr_29513705_12_Reason] int NULL,
	[Attr_29513705_12_Reason_DisplayValue] [nvarchar](255) NULL,
	[Attr_29513705_33_UPPerformer] int NULL,
	[Attr_29513705_33_UPPerformer_DisplayValue] [nvarchar](255) NULL,
	[Attr_29513705_13_Comment] [nvarchar](max) NULL,
	[Attr_29513705_25_IsOffset] int NULL,
	[Attr_29513705_23_IsInvoice] int NULL,
	[Attr_29513705_37_AmountTR] real NULL,
	[Attr_29513705_38_AmountBE] real NULL
) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IDX_FinanceInvoice_DataID] 
ON [KPO_FIN_LLAttrData] ([DataID]);
GO

CREATE NONCLUSTERED INDEX [IDX_FinanceInvoice_FI] 
ON [KPO_FIN_LLAttrData] ([Attr_29513705_4_FI]);
GO

CREATE NONCLUSTERED INDEX [IDX_PostingYear_DisplayValue] 
ON [KPO_FIN_LLAttrData] ([Attr_29513705_3_PostingYear_DisplayValue], [Attr_29513705_4_FI]);
GO

declare @finClass int = 29511398;
declare @finCatId int = 29513705;
SET XACT_ABORT, NOCOUNT ON; -- Recommended for robust transactions
BEGIN TRAN;

-- Attempt to update the target table from the source data
with SOURCE_TABLE (DataID,
	Attr_29513705_2_InvoiceType,
	Attr_29513705_2_InvoiceType_DisplayValue,
	Attr_29513705_15_ESFRegNumber,
	Attr_29513705_16_CompanyName,
	Attr_29513705_34_InvoiceDate,
	Attr_29513705_3_PostingYear,
	Attr_29513705_3_PostingYear_DisplayValue,
	Attr_29513705_4_FI,
	Attr_29513705_20_Reference,
	Attr_29513705_5_Assigment,
	Attr_29513705_6_AoADNNumber,
	Attr_29513705_26_AoADNDate,
	Attr_29513705_21_Currency,
	Attr_29513705_17_VendorCode,
	Attr_29513705_17_VendorCode_DisplayValue,
	Attr_29513705_8_DepartmentCode,
	Attr_29513705_8_DepartmentCode_DisplayValue,
	Attr_29513705_9_DueDate,
	Attr_29513705_27_ClearingDate,
	Attr_29513705_35_ClearingDocument,
	Attr_29513705_28_DocumentArchived,
	Attr_29513705_29_TransferDateToUD,
	Attr_29513705_30_TransferDateFromUD,
	Attr_29513705_31_TransferToTrasury,
	Attr_29513705_10_Status,
	Attr_29513705_10_Status_DisplayValue,
	Attr_29513705_11_Accountant,
	Attr_29513705_11_Accountant_DisplayValue,
	Attr_29513705_18_SeniorAccountant,
	Attr_29513705_18_SeniorAccountant_DisplayValue,
	Attr_29513705_19_SectionHead,
	Attr_29513705_19_SectionHead_DisplayValue,
	Attr_29513705_32_Priority,
	Attr_29513705_12_Reason,
	Attr_29513705_12_Reason_DisplayValue,
	Attr_29513705_33_UPPerformer,
	Attr_29513705_33_UPPerformer_DisplayValue,
	Attr_29513705_13_Comment,
	Attr_29513705_25_IsOffset,
	Attr_29513705_23_IsInvoice,
	Attr_29513705_37_AmountTR,
	Attr_29513705_38_AmountBE) as (
	select dt.DataID, 
		llInvoiceType.ValInt as Attr_29513705_2_InvoiceType, it.Attr_InvoiceType as Attr_29513705_2_InvoiceType_DisplayValue,
		esfRN.ValStr as Attr_29513705_15_ESFRegNumber,
		cn.ValStr as Attr_29513705_16_CompanyName,
		id.ValDate as Attr_29513705_34_InvoiceDate,
		py.ValInt as Attr_29513705_3_PostingYear, pyd.Attr_Year as Attr_29513705_3_PostingYear_DisplayValue,
		fi.ValStr as Attr_29513705_4_FI,
		ref.ValStr as Attr_29513705_20_Reference,
		assig.ValStr as Attr_29513705_5_Assigment,
		aoadn.ValStr as Attr_29513705_6_AoADNNumber,
		aoadnd.ValDate as Attr_29513705_26_AoADNDate,
		cur.ValStr as Attr_29513705_21_Currency,
		vc.ValInt as Attr_29513705_17_VendorCode, vcd.VendorID + ' ' + vcd.VendorName as Attr_29513705_17_VendorCode_DisplayValue,
		dc.ValInt as Attr_29513705_8_DepartmentCode, dcd.Attr_Code + ' ' + dcd.Attr_Department as Attr_29513705_8_DepartmentCode_DisplayValue,
		dd.ValDate as Attr_29513705_9_DueDate,
		cld.ValDate as Attr_29513705_27_ClearingDate,
		cldoc.ValStr as Attr_29513705_35_ClearingDocument,
		da.ValDate as Attr_29513705_28_DocumentArchived,
		dtoud.ValDate as Attr_29513705_29_TransferDateToUD,
		dfromud.ValDate as Attr_29513705_30_TransferDateFromUD,
		dtot.ValDate as Attr_29513705_31_TransferToTrasury,
		stat.ValInt as Attr_29513705_10_Status, statd.Attr_Status as Attr_29513705_10_Status_DisplayValue,
		acc.ValInt as Attr_29513705_11_Accountant, '(' + accd.Name + ') ' + accd.LastName + ' ' + accd.FirstName as Attr_29513705_11_Accountant_DisplayValue,
		sacc.ValInt as Attr_29513705_18_SeniorAccountant, '(' + saccd.Name + ') ' + saccd.LastName + ' ' + saccd.FirstName as Attr_29513705_11_SeniorAccountant_DisplayValue,
		sh.ValInt as Attr_29513705_19_SectionHead, '(' + shd.Name + ') ' + shd.LastName + ' ' + shd.FirstName as Attr_29513705_19_SectionHead_DisplayValue,
		pri.ValStr as Attr_29513705_32_Priority,
		reason.ValInt as Attr_29513705_12_Reason, reasond.Attr_Reason as Attr_29513705_12_Reason_DisplayValue,
		udp.ValInt as Attr_29513705_33_UPPerformer, '(' + udpd.Name + ') ' + udpd.LastName + ' ' + udpd.FirstName as Attr_29513705_33_UPPerformer_DisplayValue,
		comm.ValLong as Attr_29513705_13_Comment,
		isof.ValInt as Attr_29513705_25_IsOffset,
		isin.ValInt as Attr_29513705_23_IsInvoice
		
		amtr.ValReal as Attr_29513705_37_AmountTR,
		ambe.ValReal as Attr_29513705_38_AmountBE
		
		from KPO_FIN_DTreeCore dt
		
		left join LLAttrData llInvoiceType on llInvoiceType.ID = dt.DataID and llInvoiceType.VerNum = dt.VersionNum and llInvoiceType.DefID = 29513705 and llInvoiceType.AttrID = 2
		left join KPO_FIN_InvoiceTypes it on it.Attr_RecordID = llInvoiceType.ValInt
		
		left join LLAttrData esfRN on esfRN.ID = dt.DataID and esfRN.VerNum = dt.VersionNum and esfRN.DefID = 29513705 and esfRN.AttrID = 15
		left join LLAttrData cn on cn.ID = dt.DataID and cn.VerNum = dt.VersionNum and cn.DefID = 29513705 and cn.AttrID = 16
		left join LLAttrData id on id.ID = dt.DataID and id.VerNum = dt.VersionNum and id.DefID = 29513705 and id.AttrID = 34
		
		left join LLAttrData py on py.ID = dt.DataID and py.VerNum = dt.VersionNum and py.DefID = 29513705 and py.AttrID = 3
		left join KPO_FIN_InvoiceYears pyd on pyd.Attr_RecordID = py.ValInt
		
		left join LLAttrData fi on fi.ID = dt.DataID and fi.VerNum = dt.VersionNum and fi.DefID = 29513705 and fi.AttrID = 4
		left join LLAttrData ref on ref.ID = dt.DataID and ref.VerNum = dt.VersionNum and ref.DefID = 29513705 and ref.AttrID = 20
		left join LLAttrData assig on assig.ID = dt.DataID and assig.VerNum = dt.VersionNum and assig.DefID = 29513705 and assig.AttrID = 5
		left join LLAttrData aoadn on aoadn.ID = dt.DataID and aoadn.VerNum = dt.VersionNum and aoadn.DefID = 29513705 and aoadn.AttrID = 6
		left join LLAttrData aoadnd on aoadnd.ID = dt.DataID and aoadnd.VerNum = dt.VersionNum and aoadnd.DefID = 29513705 and aoadnd.AttrID = 26
		left join LLAttrData cur on cur.ID = dt.DataID and cur.VerNum = dt.VersionNum and cur.DefID = 29513705 and cur.AttrID = 21
		
		left join LLAttrData vc on vc.ID = dt.DataID and vc.VerNum = dt.VersionNum and vc.DefID = 29513705 and vc.AttrID = 17
		left join KPO_FIN_InvoiceBinVendors vcd on vcd.Attr_RecordID = vc.ValInt
		
		left join LLAttrData dc on dc.ID = dt.DataID and dc.VerNum = dt.VersionNum and dc.DefID = 29513705 and dc.AttrID = 8
		left join KPO_FIN_InvoiceDepartments dcd on dcd.Attr_RecordID = dc.ValInt
		
		left join LLAttrData dd on dd.ID = dt.DataID and dd.VerNum = dt.VersionNum and dd.DefID = 29513705 and dd.AttrID = 9
		left join LLAttrData cld on cld.ID = dt.DataID and cld.VerNum = dt.VersionNum and cld.DefID = 29513705 and cld.AttrID = 27
		left join LLAttrData cldoc on cldoc.ID = dt.DataID and cldoc.VerNum = dt.VersionNum and cldoc.DefID = 29513705 and cldoc.AttrID = 35
		left join LLAttrData da on da.ID = dt.DataID and da.VerNum = dt.VersionNum and da.DefID = 29513705 and da.AttrID = 28
		left join LLAttrData dtoud on dtoud.ID = dt.DataID and dtoud.VerNum = dt.VersionNum and dtoud.DefID = 29513705 and dtoud.AttrID = 29
		left join LLAttrData dfromud on dfromud.ID = dt.DataID and dfromud.VerNum = dt.VersionNum and dfromud.DefID = 29513705 and dfromud.AttrID = 30
		left join LLAttrData dtot on dtot.ID = dt.DataID and dtot.VerNum = dt.VersionNum and dtot.DefID = 29513705 and dtot.AttrID = 31
		
		left join LLAttrData stat on stat.ID = dt.DataID and stat.VerNum = dt.VersionNum and stat.DefID = 29513705 and stat.AttrID = 10
		left join KPO_FIN_InvoiceStatuses statd on statd.Attr_RecordID = stat.ValInt
		
		left join LLAttrData acc on acc.ID = dt.DataID and acc.VerNum = dt.VersionNum and acc.DefID = 29513705 and acc.AttrID = 11
		left join KUAF accd on accd.ID = acc.ValInt
		
		left join LLAttrData sacc on sacc.ID = dt.DataID and sacc.VerNum = dt.VersionNum and sacc.DefID = 29513705 and sacc.AttrID = 18
		left join KUAF saccd on saccd.ID = sacc.ValInt
		
		left join LLAttrData sh on sh.ID = dt.DataID and sh.VerNum = dt.VersionNum and sh.DefID = 29513705 and sh.AttrID = 19
		left join KUAF shd on shd.ID = sh.ValInt
		
		left join LLAttrData pri on pri.ID = dt.DataID and pri.VerNum = dt.VersionNum and pri.DefID = 29513705 and pri.AttrID = 32
		
		left join LLAttrData reason on reason.ID = dt.DataID and reason.VerNum = dt.VersionNum and reason.DefID = 29513705 and reason.AttrID = 12
		left join KPO_FIN_InvoiceReasons reasond on reasond.Attr_RecordID = reason.ValInt
		
		left join LLAttrData udp on udp.ID = dt.DataID and udp.VerNum = dt.VersionNum and udp.DefID = 29513705 and udp.AttrID = 33
		left join KUAF udpd on udpd.ID = udp.ValInt
		
		left join LLAttrData comm on comm.ID = dt.DataID and comm.VerNum = dt.VersionNum and comm.DefID = 29513705 and comm.AttrID = 13
		left join LLAttrData isof on isof.ID = dt.DataID and isof.VerNum = dt.VersionNum and isof.DefID = 29513705 and isof.AttrID = 25
		left join LLAttrData isin on isin.ID = dt.DataID and isin.VerNum = dt.VersionNum and isin.DefID = 29513705 and isin.AttrID = 23
		
		left join LLAttrData amtr on amtr.ID = dt.DataID and amtr.VerNum = dt.VersionNum and amtr.DefID = 29513705 and amtr.AttrID = 37
		left join LLAttrData ambe on ambe.ID = dt.DataID and ambe.VerNum = dt.VersionNum and ambe.DefID = 29513705 and ambe.AttrID = 38
		
		inner join LLClassify cl on cl.ID = dt.DataID 
			and cl.CID = @finClass
			and cl.Status = 'accepted' 
			and dt.Deleted = 0
		left join KPO_FIN_DTreeCore dtp on dt.ParentID = dtp.DataID
	)
UPDATE T
SET
	T.[DataID] = S.[DataID],
	T.[Attr_29513705_2_InvoiceType] = S.[Attr_29513705_2_InvoiceType],
	T.[Attr_29513705_2_InvoiceType_DisplayValue] = S.[Attr_29513705_2_InvoiceType_DisplayValue],
	T.[Attr_29513705_15_ESFRegNumber] = S.[Attr_29513705_15_ESFRegNumber],
	T.[Attr_29513705_16_CompanyName] = S.[Attr_29513705_16_CompanyName],
	T.[Attr_29513705_34_InvoiceDate] = S.[Attr_29513705_34_InvoiceDate],
	T.[Attr_29513705_3_PostingYear] = S.[Attr_29513705_3_PostingYear],
	T.[Attr_29513705_3_PostingYear_DisplayValue] = S.[Attr_29513705_3_PostingYear_DisplayValue],
	T.[Attr_29513705_4_FI] = S.[Attr_29513705_4_FI],
	T.[Attr_29513705_20_Reference] = S.[Attr_29513705_20_Reference],
	T.[Attr_29513705_5_Assigment] =  S.[Attr_29513705_5_Assigment],
	T.[Attr_29513705_6_AoADNNumber] = S.[Attr_29513705_6_AoADNNumber],
	T.[Attr_29513705_26_AoADNDate] = S.[Attr_29513705_26_AoADNDate],
	T.[Attr_29513705_21_Currency] = S.[Attr_29513705_21_Currency],
	T.[Attr_29513705_17_VendorCode] = S.[Attr_29513705_17_VendorCode],
	T.[Attr_29513705_17_VendorCode_DisplayValue] = S.[Attr_29513705_17_VendorCode_DisplayValue],
	T.[Attr_29513705_8_DepartmentCode] = S.[Attr_29513705_8_DepartmentCode],
	T.[Attr_29513705_8_DepartmentCode_DisplayValue] = S.[Attr_29513705_8_DepartmentCode_DisplayValue],
	T.[Attr_29513705_9_DueDate] = S.[Attr_29513705_9_DueDate],
	T.[Attr_29513705_27_ClearingDate] = S.[Attr_29513705_27_ClearingDate],
	T.[Attr_29513705_35_ClearingDocument] = S.[Attr_29513705_35_ClearingDocument],
	T.[Attr_29513705_28_DocumentArchived] = S.[Attr_29513705_28_DocumentArchived],
	T.[Attr_29513705_29_TransferDateToUD] = S.[Attr_29513705_29_TransferDateToUD],
	T.[Attr_29513705_30_TransferDateFromUD] = S.[Attr_29513705_30_TransferDateFromUD],
	T.[Attr_29513705_31_TransferToTrasury] = S.[Attr_29513705_31_TransferToTrasury],
	T.[Attr_29513705_10_Status] = S.[Attr_29513705_10_Status],
	T.[Attr_29513705_10_Status_DisplayValue] = S.[Attr_29513705_10_Status_DisplayValue],
	T.[Attr_29513705_11_Accountant] = S.[Attr_29513705_11_Accountant],
	T.[Attr_29513705_11_Accountant_DisplayValue] = S.[Attr_29513705_11_Accountant_DisplayValue],
	T.[Attr_29513705_18_SeniorAccountant] = S.[Attr_29513705_18_SeniorAccountant],
	T.[Attr_29513705_18_SeniorAccountant_DisplayValue] = S.[Attr_29513705_18_SeniorAccountant_DisplayValue],
	T.[Attr_29513705_19_SectionHead] = S.[Attr_29513705_19_SectionHead],
	T.[Attr_29513705_19_SectionHead_DisplayValue] = S.[Attr_29513705_19_SectionHead_DisplayValue],
	T.[Attr_29513705_32_Priority] = S.[Attr_29513705_32_Priority],
	T.[Attr_29513705_12_Reason] = S.[Attr_29513705_12_Reason],
	T.[Attr_29513705_12_Reason_DisplayValue] = S.[Attr_29513705_12_Reason_DisplayValue], 
	T.[Attr_29513705_33_UPPerformer] = S.[Attr_29513705_33_UPPerformer],
	T.[Attr_29513705_33_UPPerformer_DisplayValue] = S.[Attr_29513705_33_UPPerformer_DisplayValue], 
	T.[Attr_29513705_13_Comment] = S.[Attr_29513705_13_Comment],
	T.[Attr_29513705_25_IsOffset] = S.[Attr_29513705_25_IsOffset],
	T.[Attr_29513705_23_IsInvoice] = S.[Attr_29513705_23_IsInvoice],
	T.[Attr_29513705_37_AmountTR] = S.[Attr_29513705_37_AmountTR],
	T.[Attr_29513705_38_AmountBE] = S.[Attr_29513705_38_AmountBE]
FROM KPO_FIN_LLAttrData AS T
INNER JOIN SOURCE_TABLE AS S ON T.DataID = S.DataID;

-- If no rows were updated, insert the new records
IF @@ROWCOUNT = 0
BEGIN
	with SOURCE_TABLE (DataID,
		Attr_29513705_2_InvoiceType,
		Attr_29513705_2_InvoiceType_DisplayValue,
		Attr_29513705_15_ESFRegNumber,
		Attr_29513705_16_CompanyName,
		Attr_29513705_34_InvoiceDate,
		Attr_29513705_3_PostingYear,
		Attr_29513705_3_PostingYear_DisplayValue,
		Attr_29513705_4_FI,
		Attr_29513705_20_Reference,
		Attr_29513705_5_Assigment,
		Attr_29513705_6_AoADNNumber,
		Attr_29513705_26_AoADNDate,
		Attr_29513705_21_Currency,
		Attr_29513705_17_VendorCode,
		Attr_29513705_17_VendorCode_DisplayValue,
		Attr_29513705_8_DepartmentCode,
		Attr_29513705_8_DepartmentCode_DisplayValue,
		Attr_29513705_9_DueDate,
		Attr_29513705_27_ClearingDate,
		Attr_29513705_35_ClearingDocument,
		Attr_29513705_28_DocumentArchived,
		Attr_29513705_29_TransferDateToUD,
		Attr_29513705_30_TransferDateFromUD,
		Attr_29513705_31_TransferToTrasury,
		Attr_29513705_10_Status,
		Attr_29513705_10_Status_DisplayValue,
		Attr_29513705_11_Accountant,
		Attr_29513705_11_Accountant_DisplayValue,
		Attr_29513705_18_SeniorAccountant,
		Attr_29513705_18_SeniorAccountant_DisplayValue,
		Attr_29513705_19_SectionHead,
		Attr_29513705_19_SectionHead_DisplayValue,
		Attr_29513705_32_Priority,
		Attr_29513705_12_Reason,
		Attr_29513705_12_Reason_DisplayValue,
		Attr_29513705_33_UPPerformer,
		Attr_29513705_33_UPPerformer_DisplayValue,
		Attr_29513705_13_Comment,
		Attr_29513705_25_IsOffset,
		Attr_29513705_23_IsInvoice,
		Attr_29513705_37_AmountTR,
		Attr_29513705_38_AmountBE) as (
	select dt.DataID, 
		llInvoiceType.ValInt as Attr_29513705_2_InvoiceType, it.Attr_InvoiceType as Attr_29513705_2_InvoiceType_DisplayValue,
		esfRN.ValStr as Attr_29513705_15_ESFRegNumber,
		cn.ValStr as Attr_29513705_16_CompanyName,
		id.ValDate as Attr_29513705_34_InvoiceDate,
		py.ValInt as Attr_29513705_3_PostingYear, pyd.Attr_Year as Attr_29513705_3_PostingYear_DisplayValue,
		fi.ValStr as Attr_29513705_4_FI,
		ref.ValStr as Attr_29513705_20_Reference,
		assig.ValStr as Attr_29513705_5_Assigment,
		aoadn.ValStr as Attr_29513705_6_AoADNNumber,
		aoadnd.ValDate as Attr_29513705_26_AoADNDate,
		cur.ValStr as Attr_29513705_21_Currency,
		vc.ValInt as Attr_29513705_17_VendorCode, vcd.VendorID + ' ' + vcd.VendorName as Attr_29513705_17_VendorCode_DisplayValue,
		dc.ValInt as Attr_29513705_8_DepartmentCode, dcd.Attr_Code + ' ' + dcd.Attr_Department as Attr_29513705_8_DepartmentCode_DisplayValue,
		dd.ValDate as Attr_29513705_9_DueDate,
		cld.ValDate as Attr_29513705_27_ClearingDate,
		cldoc.ValStr as Attr_29513705_35_ClearingDocument,
		da.ValDate as Attr_29513705_28_DocumentArchived,
		dtoud.ValDate as Attr_29513705_29_TransferDateToUD,
		dfromud.ValDate as Attr_29513705_30_TransferDateFromUD,
		dtot.ValDate as Attr_29513705_31_TransferToTrasury,
		stat.ValInt as Attr_29513705_10_Status, statd.Attr_Status as Attr_29513705_10_Status_DisplayValue,
		acc.ValInt as Attr_29513705_11_Accountant, '(' + accd.Name + ') ' + accd.LastName + ' ' + accd.FirstName as Attr_29513705_11_Accountant_DisplayValue,
		sacc.ValInt as Attr_29513705_18_SeniorAccountant, '(' + saccd.Name + ') ' + saccd.LastName + ' ' + saccd.FirstName as Attr_29513705_11_SeniorAccountant_DisplayValue,
		sh.ValInt as Attr_29513705_19_SectionHead, '(' + shd.Name + ') ' + shd.LastName + ' ' + shd.FirstName as Attr_29513705_19_SectionHead_DisplayValue,
		pri.ValStr as Attr_29513705_32_Priority,
		reason.ValInt as Attr_29513705_12_Reason, reasond.Attr_Reason as Attr_29513705_12_Reason_DisplayValue,
		udp.ValInt as Attr_29513705_33_UPPerformer, '(' + udpd.Name + ') ' + udpd.LastName + ' ' + udpd.FirstName as Attr_29513705_33_UPPerformer_DisplayValue,
		comm.ValLong as Attr_29513705_13_Comment,
		isof.ValInt as Attr_29513705_25_IsOffset,
		isin.ValInt as Attr_29513705_23_IsInvoice,
		
		amtr.ValReal as Attr_29513705_37_AmountTR,
		ambe.ValReal as Attr_29513705_38_AmountBE
		
		from KPO_FIN_DTreeCore dt
		
		left join LLAttrData llInvoiceType on llInvoiceType.ID = dt.DataID and llInvoiceType.VerNum = dt.VersionNum and llInvoiceType.DefID = 29513705 and llInvoiceType.AttrID = 2
		left join KPO_FIN_InvoiceTypes it on it.Attr_RecordID = llInvoiceType.ValInt
		
		left join LLAttrData esfRN on esfRN.ID = dt.DataID and esfRN.VerNum = dt.VersionNum and esfRN.DefID = 29513705 and esfRN.AttrID = 15
		left join LLAttrData cn on cn.ID = dt.DataID and cn.VerNum = dt.VersionNum and cn.DefID = 29513705 and cn.AttrID = 16
		left join LLAttrData id on id.ID = dt.DataID and id.VerNum = dt.VersionNum and id.DefID = 29513705 and id.AttrID = 34
		
		left join LLAttrData py on py.ID = dt.DataID and py.VerNum = dt.VersionNum and py.DefID = 29513705 and py.AttrID = 3
		left join KPO_FIN_InvoiceYears pyd on pyd.Attr_RecordID = py.ValInt
		
		left join LLAttrData fi on fi.ID = dt.DataID and fi.VerNum = dt.VersionNum and fi.DefID = 29513705 and fi.AttrID = 4
		left join LLAttrData ref on ref.ID = dt.DataID and ref.VerNum = dt.VersionNum and ref.DefID = 29513705 and ref.AttrID = 20
		left join LLAttrData assig on assig.ID = dt.DataID and assig.VerNum = dt.VersionNum and assig.DefID = 29513705 and assig.AttrID = 5
		left join LLAttrData aoadn on aoadn.ID = dt.DataID and aoadn.VerNum = dt.VersionNum and aoadn.DefID = 29513705 and aoadn.AttrID = 6
		left join LLAttrData aoadnd on aoadnd.ID = dt.DataID and aoadnd.VerNum = dt.VersionNum and aoadnd.DefID = 29513705 and aoadnd.AttrID = 26
		left join LLAttrData cur on cur.ID = dt.DataID and cur.VerNum = dt.VersionNum and cur.DefID = 29513705 and cur.AttrID = 21
		
		left join LLAttrData vc on vc.ID = dt.DataID and vc.VerNum = dt.VersionNum and vc.DefID = 29513705 and vc.AttrID = 17
		left join KPO_FIN_InvoiceBinVendors vcd on vcd.Attr_RecordID = vc.ValInt
		
		left join LLAttrData dc on dc.ID = dt.DataID and dc.VerNum = dt.VersionNum and dc.DefID = 29513705 and dc.AttrID = 8
		left join KPO_FIN_InvoiceDepartments dcd on dcd.Attr_RecordID = dc.ValInt
		
		left join LLAttrData dd on dd.ID = dt.DataID and dd.VerNum = dt.VersionNum and dd.DefID = 29513705 and dd.AttrID = 9
		left join LLAttrData cld on cld.ID = dt.DataID and cld.VerNum = dt.VersionNum and cld.DefID = 29513705 and cld.AttrID = 27
		left join LLAttrData cldoc on cld.ID = dt.DataID and cldoc.VerNum = dt.VersionNum and cldoc.DefID = 29513705 and cldoc.AttrID = 35
		left join LLAttrData da on da.ID = dt.DataID and da.VerNum = dt.VersionNum and da.DefID = 29513705 and da.AttrID = 28
		left join LLAttrData dtoud on dtoud.ID = dt.DataID and dtoud.VerNum = dt.VersionNum and dtoud.DefID = 29513705 and dtoud.AttrID = 29
		left join LLAttrData dfromud on dfromud.ID = dt.DataID and dfromud.VerNum = dt.VersionNum and dfromud.DefID = 29513705 and dfromud.AttrID = 30
		left join LLAttrData dtot on dtot.ID = dt.DataID and dtot.VerNum = dt.VersionNum and dtot.DefID = 29513705 and dtot.AttrID = 31
		
		left join LLAttrData stat on stat.ID = dt.DataID and stat.VerNum = dt.VersionNum and stat.DefID = 29513705 and stat.AttrID = 10
		left join KPO_FIN_InvoiceStatuses statd on statd.Attr_RecordID = stat.ValInt
		
		left join LLAttrData acc on acc.ID = dt.DataID and acc.VerNum = dt.VersionNum and acc.DefID = 29513705 and acc.AttrID = 11
		left join KUAF accd on accd.ID = acc.ValInt
		
		left join LLAttrData sacc on sacc.ID = dt.DataID and sacc.VerNum = dt.VersionNum and sacc.DefID = 29513705 and sacc.AttrID = 18
		left join KUAF saccd on saccd.ID = sacc.ValInt
		
		left join LLAttrData sh on sh.ID = dt.DataID and sh.VerNum = dt.VersionNum and sh.DefID = 29513705 and sh.AttrID = 19
		left join KUAF shd on shd.ID = sh.ValInt
		
		left join LLAttrData pri on pri.ID = dt.DataID and pri.VerNum = dt.VersionNum and pri.DefID = 29513705 and pri.AttrID = 32
		
		left join LLAttrData reason on reason.ID = dt.DataID and reason.VerNum = dt.VersionNum and reason.DefID = 29513705 and reason.AttrID = 12
		left join KPO_FIN_InvoiceReasons reasond on reasond.Attr_RecordID = reason.ValInt
		
		left join LLAttrData udp on udp.ID = dt.DataID and udp.VerNum = dt.VersionNum and udp.DefID = 29513705 and udp.AttrID = 33
		left join KUAF udpd on udpd.ID = udp.ValInt
		
		left join LLAttrData comm on comm.ID = dt.DataID and comm.VerNum = dt.VersionNum and comm.DefID = 29513705 and comm.AttrID = 13
		left join LLAttrData isof on isof.ID = dt.DataID and isof.VerNum = dt.VersionNum and isof.DefID = 29513705 and isof.AttrID = 25
		left join LLAttrData isin on isin.ID = dt.DataID and isin.VerNum = dt.VersionNum and isin.DefID = 29513705 and isin.AttrID = 23
		
		left join LLAttrData amtr on amtr.ID = dt.DataID and amtr.VerNum = dt.VersionNum and amtr.DefID = 29513705 and amtr.AttrID = 37
		left join LLAttrData ambe on ambe.ID = dt.DataID and ambe.VerNum = dt.VersionNum and ambe.DefID = 29513705 and ambe.AttrID = 38
		
		inner join LLClassify cl on cl.ID = dt.DataID 
			and cl.CID = @finClass
			and cl.Status = 'accepted'
			and dt.Deleted = 0
		left join KPO_FIN_DTreeCore dtp on dt.ParentID = dtp.DataID
	)
	INSERT INTO KPO_FIN_LLAttrData (
	DataID,
	Attr_29513705_2_InvoiceType,
	Attr_29513705_2_InvoiceType_DisplayValue,
	Attr_29513705_15_ESFRegNumber,
	Attr_29513705_16_CompanyName,
	Attr_29513705_34_InvoiceDate,
	Attr_29513705_3_PostingYear,
	Attr_29513705_3_PostingYear_DisplayValue,
	Attr_29513705_4_FI,
	Attr_29513705_20_Reference,
	Attr_29513705_5_Assigment,
	Attr_29513705_6_AoADNNumber,
	Attr_29513705_26_AoADNDate,
	Attr_29513705_21_Currency,
	Attr_29513705_17_VendorCode,
	Attr_29513705_17_VendorCode_DisplayValue,
	Attr_29513705_8_DepartmentCode,
	Attr_29513705_8_DepartmentCode_DisplayValue,
	Attr_29513705_9_DueDate,
	Attr_29513705_27_ClearingDate,
	Attr_29513705_35_ClearingDocument,
	Attr_29513705_28_DocumentArchived,
	Attr_29513705_29_TransferDateToUD,
	Attr_29513705_30_TransferDateFromUD,
	Attr_29513705_31_TransferToTrasury,
	Attr_29513705_10_Status,
	Attr_29513705_10_Status_DisplayValue,
	Attr_29513705_11_Accountant,
	Attr_29513705_11_Accountant_DisplayValue,
	Attr_29513705_18_SeniorAccountant,
	Attr_29513705_18_SeniorAccountant_DisplayValue,
	Attr_29513705_19_SectionHead,
	Attr_29513705_19_SectionHead_DisplayValue,
	Attr_29513705_32_Priority,
	Attr_29513705_12_Reason,
	Attr_29513705_12_Reason_DisplayValue,
	Attr_29513705_33_UPPerformer,
	Attr_29513705_33_UPPerformer_DisplayValue,
	Attr_29513705_13_Comment,
	Attr_29513705_25_IsOffset,
	Attr_29513705_23_IsInvoice,
	Attr_29513705_37_AmountTR,
	Attr_29513705_38_AmountBE)
	SELECT DataID,
	Attr_29513705_2_InvoiceType,
	Attr_29513705_2_InvoiceType_DisplayValue,
	Attr_29513705_15_ESFRegNumber,
	Attr_29513705_16_CompanyName,
	Attr_29513705_34_InvoiceDate,
	Attr_29513705_3_PostingYear,
	Attr_29513705_3_PostingYear_DisplayValue,
	Attr_29513705_4_FI,
	Attr_29513705_20_Reference,
	Attr_29513705_5_Assigment,
	Attr_29513705_6_AoADNNumber,
	Attr_29513705_26_AoADNDate,
	Attr_29513705_21_Currency,
	Attr_29513705_17_VendorCode,
	Attr_29513705_17_VendorCode_DisplayValue,
	Attr_29513705_8_DepartmentCode,
	Attr_29513705_8_DepartmentCode_DisplayValue,
	Attr_29513705_9_DueDate,
	Attr_29513705_27_ClearingDate,
	Attr_29513705_35_ClearingDocument,
	Attr_29513705_28_DocumentArchived,
	Attr_29513705_29_TransferDateToUD,
	Attr_29513705_30_TransferDateFromUD,
	Attr_29513705_31_TransferToTrasury,
	Attr_29513705_10_Status,
	Attr_29513705_10_Status_DisplayValue,
	Attr_29513705_11_Accountant,
	Attr_29513705_11_Accountant_DisplayValue,
	Attr_29513705_18_SeniorAccountant,
	Attr_29513705_18_SeniorAccountant_DisplayValue,
	Attr_29513705_19_SectionHead,
	Attr_29513705_19_SectionHead_DisplayValue,
	Attr_29513705_32_Priority,
	Attr_29513705_12_Reason,
	Attr_29513705_12_Reason_DisplayValue,
	Attr_29513705_33_UPPerformer,
	Attr_29513705_33_UPPerformer_DisplayValue,
	Attr_29513705_13_Comment,
	Attr_29513705_25_IsOffset,
	Attr_29513705_23_IsInvoice,
	Attr_29513705_37_AmountTR,
	Attr_29513705_38_AmountBE
	FROM SOURCE_TABLE AS S
	WHERE NOT EXISTS (
		SELECT 1
		FROM KPO_FIN_LLAttrData AS T
		WHERE T.DataID = S.DataID
	);
END

COMMIT TRAN;