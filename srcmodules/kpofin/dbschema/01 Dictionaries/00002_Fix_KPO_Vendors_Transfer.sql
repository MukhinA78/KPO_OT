SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[KPO_Vendors_Transfer]
AS
BEGIN
	
	MERGE INTO dbo.KPO_Vendors v
	USING 
		(SELECT DISTINCT
			[VENDOR] collate SQL_Latin1_General_CP1_CS_AS as [VENDOR],
			[VENDOR_NAME] collate SQL_Latin1_General_CP1_CS_AS as [VENDOR_NAME],
			[TYPE] collate SQL_Latin1_General_CP1_CS_AS as [TYPE],
			CAST([VENDOR_KAZ] collate SQL_Latin1_General_CP1_CS_AS as nvarchar(2)) as [VENDOR_KAZ],
			[ADDRESS1] collate SQL_Latin1_General_CP1_CS_AS as [ADDRESS1],
			[ADDRESS2] collate SQL_Latin1_General_CP1_CS_AS as [ADDRESS2],
			[ADDRESS3] collate SQL_Latin1_General_CP1_CS_AS as [ADDRESS3],
			[ADDRESS4] collate SQL_Latin1_General_CP1_CS_AS as [ADDRESS4],
			CAST([DISABLED] collate SQL_Latin1_General_CP1_CS_AS as nvarchar(2)) as [DISABLED],
			[VENDOR_NAME_RUS] collate SQL_Latin1_General_CP1_CS_AS as [VENDOR_NAME_RUS],
			[ADDRESS1_RUS] collate SQL_Latin1_General_CP1_CS_AS as [ADDRESS1_RUS],
			[ADDRESS2_RUS] collate SQL_Latin1_General_CP1_CS_AS as [ADDRESS2_RUS],
			[BUS_ID_NUM] collate SQL_Latin1_General_CP1_CS_AS as [BUS_ID_NUM]
		FROM [XECM_SAP].[SAP_IDS].[dbo].[SAP_OT_PA_VENDORS]
		WHERE [VENDOR] IS NOT NULL
			AND [VENDOR_NAME] IS NOT NULL
		) AS sap_v
	ON sap_v.[VENDOR] = v.Attr_Vendor
	WHEN MATCHED THEN
		UPDATE SET 
			v.Attr_Vendor_Name = sap_v.[VENDOR_NAME],
			v.Attr_Type = sap_v.[TYPE],
			v.Attr_Vendor_Kaz = sap_v.[VENDOR_KAZ],
			v.Attr_Address1 = sap_v.[ADDRESS1],
			v.Attr_Address2 = sap_v.[ADDRESS2],
			v.Attr_Address3 = sap_v.[ADDRESS3],
			v.Attr_Address4 = sap_v.[ADDRESS4],
			v.Attr_Disabled = sap_v.[DISABLED],
			v.Attr_Vendor_Name_Rus = sap_v.[VENDOR_NAME_RUS],
			v.Attr_Address1_Rus = sap_v.[ADDRESS1_RUS],
			v.Attr_Address2_Rus = sap_v.[ADDRESS2_RUS],
			v.Attr_BUS_ID_NUM = sap_v.[BUS_ID_NUM]
	WHEN NOT MATCHED THEN
		INSERT
			(Attr_Vendor, 
			Attr_Vendor_Name,
			Attr_Type,
			Attr_Vendor_Kaz,
			Attr_Address1,
			Attr_Address2,
			Attr_Address3,
			Attr_Address4,
			Attr_Disabled,
			Attr_Vendor_Name_Rus,
			Attr_Address1_Rus,
			Attr_Address2_Rus,
			Attr_BUS_ID_NUM)
		VALUES
			(sap_v.[VENDOR], 
			sap_v.[VENDOR_NAME],
			sap_v.[TYPE],
			sap_v.[VENDOR_KAZ],
			sap_v.[ADDRESS1],
			sap_v.[ADDRESS2],
			sap_v.[ADDRESS3],
			sap_v.[ADDRESS4],
			sap_v.[DISABLED],
			sap_v.[VENDOR_NAME_RUS],
			sap_v.[ADDRESS1_RUS],
			sap_v.[ADDRESS2_RUS],
			sap_v.[BUS_ID_NUM]);
END