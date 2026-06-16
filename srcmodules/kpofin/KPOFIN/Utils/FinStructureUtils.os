package KPOFIN::Utils

public Object FinStructureUtils inherits KPOFIN::KpofinRoot
	
	function void updateFinDTreeByNodeID(Object prgCtx, Integer nodeID)
		
		String updateFinDTreeSql = "SET XACT_ABORT, NOCOUNT ON;" +
		"BEGIN TRAN;" +
		"with SOURCE_TABLE ([OwnerID]," +
		"		[ParentID]," +
		"		[DataID]," +
		"		[ParentName]," +
		"		[Name]," +
		"		[OriginOwnerID]," +
		"		[OriginDataID]," +
		"		[UserID]," +
		"		[GroupID]," +
		"		[UPermissions]," +
		"		[GPermissions]," +
		"		[WPermissions]," +
		"		[SPermissions]," +
		"		[ACLCount]," +
		"		[PermID]," +
		"		[DataType]," +
		"		[CreatedBy]," +
		"		[CreateDate]," +
		"		[ModifiedBy]," +
		"		[ModifyDate]," +
		"		[MaxVers]," +
		"		[Reserved]," +
		"		[ReservedBy]," +
		"		[ReservedDate]," +
		"		[VersionNum]," +
		"		[DComment]," +
		"		[DCategory]," +
		"		[SubType]," +
		"		[ExAtt1]," +
		"		[ExAtt2]," +
		"		[Ordering]," +
		"		[Major]," +
		"		[Minor]," +
		"		[ReleaseRef]," +
		"		[ChildCount]," +
		"		[AssignedTo]," +
		"		[DateAssigned]," +
		"		[DateEffective]," +
		"		[DateExpiration]," +
		"		[DateDue]," +
		"		[DateStarted]," +
		"		[DateCompleted]," +
		"		[Status]," +
		"		[Priority]," +
		"		[GIF]," +
		"		[ExtendedData]," +
		"		[Catalog]," +
		"		[CacheExpiration]," +
		"		[Deleted]," +
		"		[GUID]) as (" +
		"	select dt.[OwnerID]," +
		"		dt.[ParentID]," +
		"		dt.[DataID]," +
		"		dtp.[Name] as [ParentName]," +
		"		dt.[Name]," +
		"		dt.[OriginOwnerID]," +
		"		dt.[OriginDataID]," +
		"		dt.[UserID]," +
		"		dt.[GroupID]," +
		"		dt.[UPermissions]," +
		"		dt.[GPermissions]," +
		"		dt.[WPermissions]," +
		"		dt.[SPermissions]," +
		"		dt.[ACLCount]," +
		"		dt.[PermID]," +
		"		dt.[DataType]," +
		"		dt.[CreatedBy]," +
		"		dt.[CreateDate]," +
		"		dt.[ModifiedBy]," +
		"		dt.[ModifyDate]," +
		"		dt.[MaxVers]," +
		"		dt.[Reserved]," +
		"		dt.[ReservedBy]," +
		"		dt.[ReservedDate]," +
		"		dt.[VersionNum]," +
		"		dt.[DComment]," +
		"		dt.[DCategory]," +
		"		dt.[SubType]," +
		"		dt.[ExAtt1]," +
		"		dt.[ExAtt2]," +
		"		dt.[Ordering]," +
		"		dt.[Major]," +
		"		dt.[Minor]," +
		"		dt.[ReleaseRef]," +
		"		dt.[ChildCount]," +
		"		dt.[AssignedTo]," +
		"		dt.[DateAssigned]," +
		"		dt.[DateEffective]," +
		"		dt.[DateExpiration]," +
		"		dt.[DateDue]," +
		"		dt.[DateStarted]," +
		"		dt.[DateCompleted]," +
		"		dt.[Status]," +
		"		dt.[Priority]," +
		"		dt.[GIF]," +
		"		dt.[ExtendedData]," +
		"		dt.[Catalog]," +
		"		dt.[CacheExpiration]," +
		"		dt.[Deleted]," +
		"		dt.[GUID]" +
				
		"		from DTreeCore dt" +
		"		left join DTreeCore dtp on dtp.DataID = dt.ParentID" +
		"		inner join LLClassify cl on cl.ID = dt.DataID" +
		"			and cl.CID = %1" +
		"			and cl.Status = 'accepted'" + 
		"			and dt.Deleted = 0" +
		"		where dt.SubType = 144 and dt.DataID = %2" +
		"	) " +
		"UPDATE T" +
		"	SET" +
		"		T.[OwnerID] = S.[OwnerID]," +
		"		T.[ParentID] = S.[ParentID]," +
		"		T.[DataID] = S.[DataID]," +
		"		T.[ParentName] = S.[ParentName]," +
		"		T.[Name] = S.[Name]," +
		"		T.[OriginOwnerID] = S.[OriginOwnerID]," +
		"		T.[OriginDataID] = S.[OriginDataID]," +
		"		T.[UserID] = S.[UserID]," +
		"		T.[GroupID] = S.[GroupID]," +
		"		T.[UPermissions] = S.[UPermissions]," +
		"		T.[GPermissions] = S.[GPermissions]," +
		"		T.[WPermissions] = S.[WPermissions]," +
		"		T.[SPermissions] = S.[SPermissions]," +
		"		T.[ACLCount] = S.[ACLCount]," +
		"		T.[PermID] = S.[PermID]," +
		"		T.[DataType] = S.[DataType]," +
		"		T.[CreatedBy] = S.[CreatedBy]," +
		"		T.[CreateDate] = S.[CreateDate]," +
		"		T.[ModifiedBy] = S.[ModifiedBy]," +
		"		T.[ModifyDate] = S.[ModifyDate]," +
		"		T.[MaxVers] = S.[MaxVers]," +
		"		T.[Reserved] = S.[Reserved]," +
		"		T.[ReservedBy] = S.[ReservedBy]," +
		"		T.[ReservedDate] = S.[ReservedDate]," +
		"		T.[VersionNum] = S.[VersionNum]," +
		"		T.[DComment] = S.[DComment]," +
		"		T.[DCategory] = S.[DCategory]," +
		"		T.[SubType] = S.[SubType]," +
		"		T.[ExAtt1] = S.[ExAtt1]," +
		"		T.[ExAtt2] = S.[ExAtt2]," +
		"		T.[Ordering] = S.[Ordering]," +
		"		T.[Major] = S.[Major]," +
		"		T.[Minor] = S.[Minor]," +
		"		T.[ReleaseRef] = S.[ReleaseRef]," +
		"		T.[ChildCount] = S.[ChildCount]," +
		"		T.[AssignedTo] = S.[AssignedTo]," +
		"		T.[DateAssigned] = S.[DateAssigned]," +
		"		T.[DateEffective] = S.[DateEffective]," +
		"		T.[DateExpiration] = S.[DateExpiration]," +
		"		T.[DateDue] = S.[DateDue]," +
		"		T.[DateStarted] = S.[DateStarted]," +
		"		T.[DateCompleted] = S.[DateCompleted]," +
		"		T.[Status] = S.[Status]," +
		"		T.[Priority] = S.[Priority]," +
		"		T.[GIF] = S.[GIF]," +
		"		T.[ExtendedData] = S.[ExtendedData]," +
		"		T.[Catalog] = S.[Catalog]," +
		"		T.[CacheExpiration] = S.[CacheExpiration]," +
		"		T.[Deleted] = S.[Deleted]," +
		"		T.[GUID] = S.[GUID] " +
		"FROM KPO_FIN_DTreeCore AS T " +
		"INNER JOIN SOURCE_TABLE AS S ON T.DataID = S.DataID; " +
		"IF @@ROWCOUNT = 0" +
		"BEGIN" +
		"	with SOURCE_TABLE ([OwnerID]," +
		"		[ParentID]," +
		"		[DataID]," +
		"		[ParentName]," +
		"		[Name]," +
		"		[OriginOwnerID]," +
		"		[OriginDataID]," +
		"		[UserID]," +
		"		[GroupID]," +
		"		[UPermissions]," +
		"		[GPermissions]," +
		"		[WPermissions]," +
		"		[SPermissions]," +
		"		[ACLCount]," +
		"		[PermID]," +
		"		[DataType]," +
		"		[CreatedBy]," +
		"		[CreateDate]," +
		"		[ModifiedBy]," +
		"		[ModifyDate]," +
		"		[MaxVers]," +
		"		[Reserved]," +
		"		[ReservedBy]," +
		"		[ReservedDate]," +
		"		[VersionNum]," +
		"		[DComment]," +
		"		[DCategory]," +
		"		[SubType]," +
		"		[ExAtt1]," +
		"		[ExAtt2]," +
		"		[Ordering]," +
		"		[Major]," +
		"		[Minor]," +
		"		[ReleaseRef]," +
		"		[ChildCount]," +
		"		[AssignedTo]," +
		"		[DateAssigned]," +
		"		[DateEffective]," +
		"		[DateExpiration]," +
		"		[DateDue]," +
		"		[DateStarted]," +
		"		[DateCompleted]," +
		"		[Status]," +
		"		[Priority]," +
		"		[GIF]," +
		"		[ExtendedData]," +
		"		[Catalog]," +
		"		[CacheExpiration]," +
		"		[Deleted]," +
		"		[GUID]) as (" +
		"	select dt.[OwnerID]," +
		"		dt.[ParentID]," +
		"		dt.[DataID]," +
		"		dtp.[Name] as [ParentName]," +
		"		dt.[Name]," +
		"		dt.[OriginOwnerID]," +
		"		dt.[OriginDataID]," +
		"		dt.[UserID]," +
		"		dt.[GroupID]," +
		"		dt.[UPermissions]," +
		"		dt.[GPermissions]," +
		"		dt.[WPermissions]," +
		"		dt.[SPermissions]," +
		"		dt.[ACLCount]," +
		"		dt.[PermID]," +
		"		dt.[DataType]," +
		"		dt.[CreatedBy]," +
		"		dt.[CreateDate]," +
		"		dt.[ModifiedBy]," +
		"		dt.[ModifyDate]," +
		"		dt.[MaxVers]," +
		"		dt.[Reserved]," +
		"		dt.[ReservedBy]," +
		"		dt.[ReservedDate]," +
		"		dt.[VersionNum]," +
		"		dt.[DComment]," +
		"		dt.[DCategory]," +
		"		dt.[SubType]," +
		"		dt.[ExAtt1]," +
		"		dt.[ExAtt2]," +
		"		dt.[Ordering]," +
		"		dt.[Major]," +
		"		dt.[Minor]," +
		"		dt.[ReleaseRef]," +
		"		dt.[ChildCount]," +
		"		dt.[AssignedTo]," +
		"		dt.[DateAssigned]," +
		"		dt.[DateEffective]," +
		"		dt.[DateExpiration]," +
		"		dt.[DateDue]," +
		"		dt.[DateStarted]," +
		"		dt.[DateCompleted]," +
		"		dt.[Status]," +
		"		dt.[Priority]," +
		"		dt.[GIF]," +
		"		dt.[ExtendedData]," +
		"		dt.[Catalog]," +
		"		dt.[CacheExpiration]," +
		"		dt.[Deleted]," +
		"		dt.[GUID]" +
				
		"		from DTreeCore dt" +
		"		left join DTreeCore dtp on dtp.DataID = dt.ParentID" +
		"		inner join LLClassify cl on cl.ID = dt.DataID" + 
		"			and cl.CID = %1" +
		"			and cl.Status = 'accepted'" + 
		"			and dt.Deleted = 0" +
		"		where dt.SubType = 144 and dt.DataID = %2" +
		"	)" +
		"	INSERT INTO KPO_FIN_DTreeCore([OwnerID]," +
		"		[ParentID]," +
		"		[DataID]," +
		"		[ParentName]," +
		"		[Name]," +
		"		[OriginOwnerID]," +
		"		[OriginDataID]," +
		"		[UserID]," +
		"		[GroupID]," +
		"		[UPermissions]," +
		"		[GPermissions]," +
		"		[WPermissions]," +
		"		[SPermissions]," +
		"		[ACLCount]," +
		"		[PermID]," +
		"		[DataType]," +
		"		[CreatedBy]," +
		"		[CreateDate]," +
		"		[ModifiedBy]," +
		"		[ModifyDate]," +
		"		[MaxVers]," +
		"		[Reserved]," +
		"		[ReservedBy]," +
		"		[ReservedDate]," +
		"		[VersionNum]," +
		"		[DComment]," +
		"		[DCategory]," +
		"		[SubType]," +
		"		[ExAtt1]," +
		"		[ExAtt2]," +
		"		[Ordering]," +
		"		[Major]," +
		"		[Minor]," +
		"		[ReleaseRef]," +
		"		[ChildCount]," +
		"		[AssignedTo]," +
		"		[DateAssigned]," +
		"		[DateEffective]," +
		"		[DateExpiration]," +
		"		[DateDue]," +
		"		[DateStarted]," +
		"		[DateCompleted]," +
		"		[Status]," +
		"		[Priority]," +
		"		[GIF]," +
		"		[ExtendedData]," +
		"		[Catalog]," +
		"		[CacheExpiration]," +
		"		[Deleted]," +
		"		[GUID])" +
		"    SELECT [OwnerID]," +
		"		[ParentID]," +
		"		[DataID]," +
		"		[ParentName]," +
		"		[Name]," +
		"		[OriginOwnerID]," +
		"		[OriginDataID]," +
		"		[UserID]," +
		"		[GroupID]," +
		"		[UPermissions]," +
		"		[GPermissions]," +
		"		[WPermissions]," +
		"		[SPermissions]," +
		"		[ACLCount]," +
		"		[PermID]," +
		"		[DataType]," +
		"		[CreatedBy]," +
		"		[CreateDate]," +
		"		[ModifiedBy]," +
		"		[ModifyDate]," +
		"		[MaxVers]," +
		"		[Reserved]," +
		"		[ReservedBy]," +
		"		[ReservedDate]," +
		"		[VersionNum]," +
		"		[DComment]," +
		"		[DCategory]," +
		"		[SubType]," +
		"		[ExAtt1]," +
		"		[ExAtt2]," +
		"		[Ordering]," +
		"		[Major]," +
		"		[Minor]," +
		"		[ReleaseRef]," +
		"		[ChildCount]," +
		"		[AssignedTo]," +
		"		[DateAssigned]," +
		"		[DateEffective]," +
		"		[DateExpiration]," +
		"		[DateDue]," +
		"		[DateStarted]," +
		"		[DateCompleted]," +
		"		[Status]," +
		"		[Priority]," +
		"		[GIF]," +
		"		[ExtendedData]," +
		"		[Catalog]," +
		"		[CacheExpiration]," +
		"		[Deleted]," +
		"		[GUID]" +
		"	FROM SOURCE_TABLE AS S" +
		"	WHERE NOT EXISTS (" +
		"		SELECT 1" +
		"		FROM KPO_FIN_DTreeCore AS T" +
		"		WHERE T.DataID = S.DataID" +
		"	);" +
		"END " +
		
		"COMMIT TRAN;"
		
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		Integer finInvoicesClassification = settings.FinanceInvoicesClassificationID
		updateFinDTreeSql = Str.Format(updateFinDTreeSql, finInvoicesClassification, nodeID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateFinDTreeSql, false)
		echo(res)
	end
	
	function void updateFinLLAttrDataByNodeID(Object prgCtx, Integer nodeID)
		
		String updateFinLLAttrDataSql = "SET XACT_ABORT, NOCOUNT ON; " +
		"BEGIN TRAN; " +
		"with SOURCE_TABLE (DataID, " +
		"	Attr_%1_2_InvoiceType, " +
		"	Attr_%1_2_InvoiceType_DisplayValue, " +
		"	Attr_%1_15_ESFRegNumber, " +
		"	Attr_%1_16_CompanyName, " +
		"	Attr_%1_34_InvoiceDate, " +
		"	Attr_%1_3_PostingYear, " +
		"	Attr_%1_3_PostingYear_DisplayValue, " +
		"	Attr_%1_4_FI, " +
		"	Attr_%1_20_Reference, " +
		"	Attr_%1_5_Assigment, " +
		"	Attr_%1_6_AoADNNumber, " +
		"	Attr_%1_26_AoADNDate, " +
		"	Attr_%1_21_Currency, " +
		"	Attr_%1_17_VendorCode, " +
		"	Attr_%1_17_VendorCode_DisplayValue, " +
		"	Attr_%1_8_DepartmentCode, " +
		"	Attr_%1_8_DepartmentCode_DisplayValue, " +
		"	Attr_%1_9_DueDate, " +
		"	Attr_%1_27_ClearingDate, " +
		"	Attr_%1_35_ClearingDocument, " +
		"	Attr_%1_28_DocumentArchived, " +
		"	Attr_%1_29_TransferDateToUD, " +
		"	Attr_%1_30_TransferDateFromUD, " +
		"	Attr_%1_31_TransferToTrasury, " +
		"	Attr_%1_10_Status, " +
		"	Attr_%1_10_Status_DisplayValue, " +
		"	Attr_%1_11_Accountant, " +
		"	Attr_%1_11_Accountant_DisplayValue, " +
		"	Attr_%1_18_SeniorAccountant, " +
		"	Attr_%1_18_SeniorAccountant_DisplayValue, " +
		"	Attr_%1_19_SectionHead, " +
		"	Attr_%1_19_SectionHead_DisplayValue, " +
		"	Attr_%1_32_Priority, " +
		"	Attr_%1_12_Reason, " +
		"	Attr_%1_12_Reason_DisplayValue, " +
		"	Attr_%1_33_UPPerformer, " +
		"	Attr_%1_33_UPPerformer_DisplayValue, " +
		"	Attr_%1_13_Comment, " +
		"	Attr_%1_25_IsOffset, " +
		"	Attr_%1_23_IsInvoice, " +
		"	Attr_%1_37_AmountTR, " +
		"	Attr_%1_38_AmountBE) as ( " +
		"	select dt.DataID, " +
		"		llInvoiceType.ValInt as Attr_%1_2_InvoiceType, it.Attr_InvoiceType as Attr_%1_2_InvoiceType_DisplayValue, " +
		"		esfRN.ValStr as Attr_%1_15_ESFRegNumber, " +
		"		cn.ValStr as Attr_%1_16_CompanyName, " +
		"		id.ValDate as Attr_%1_34_InvoiceDate, " +
		"		py.ValInt as Attr_%1_3_PostingYear, pyd.Attr_Year as Attr_%1_3_PostingYear_DisplayValue, " +
		"		fi.ValStr as Attr_%1_4_FI, " +
		"		ref.ValStr as Attr_%1_20_Reference, " +
		"		assig.ValStr as Attr_%1_5_Assigment, " +
		"		aoadn.ValStr as Attr_%1_6_AoADNNumber, " +
		"		aoadnd.ValDate as Attr_%1_26_AoADNDate, " +
		"		cur.ValStr as Attr_%1_21_Currency, " +
		"		vc.ValInt as Attr_%1_17_VendorCode, vcd.VendorID + ' ' + vcd.VendorName as Attr_%1_17_VendorCode_DisplayValue, " +
		"		dc.ValInt as Attr_%1_8_DepartmentCode, dcd.Attr_Code + ' ' + dcd.Attr_Department as Attr_%1_8_DepartmentCode_DisplayValue, " +
		"		dd.ValDate as Attr_%1_9_DueDate, " +
		"		cld.ValDate as Attr_%1_27_ClearingDate, " +
		"		cldoc.ValStr as Attr_%1_35_ClearingDocument, " +
		"		da.ValDate as Attr_%1_28_DocumentArchived, " +
		"		dtoud.ValDate as Attr_%1_29_TransferDateToUD, " +
		"		dfromud.ValDate as Attr_%1_30_TransferDateFromUD, " +
		"		dtot.ValDate as Attr_%1_31_TransferToTrasury, " +
		"		stat.ValInt as Attr_%1_10_Status, statd.Attr_Status as Attr_%1_10_Status_DisplayValue, " +
		"		acc.ValInt as Attr_%1_11_Accountant, '(' + accd.Name + ') ' + accd.LastName + ' ' + accd.FirstName as Attr_%1_11_Accountant_DisplayValue, " +
		"		sacc.ValInt as Attr_%1_18_SeniorAccountant, '(' + saccd.Name + ') ' + saccd.LastName + ' ' + saccd.FirstName as Attr_%1_11_SeniorAccountant_DisplayValue, " +
		"		sh.ValInt as Attr_%1_19_SectionHead, '(' + shd.Name + ') ' + shd.LastName + ' ' + shd.FirstName as Attr_%1_19_SectionHead_DisplayValue, " +
		"		pri.ValStr as Attr_%1_32_Priority, " +
		"		reason.ValInt as Attr_%1_12_Reason, reasond.Attr_Reason as Attr_%1_12_Reason_DisplayValue, " +
		"		udp.ValInt as Attr_%1_33_UPPerformer, '(' + udpd.Name + ') ' + udpd.LastName + ' ' + udpd.FirstName as Attr_%1_33_UPPerformer_DisplayValue, " +
		"		comm.ValLong as Attr_%1_13_Comment, " +
		"		isof.ValInt as Attr_%1_25_IsOffset, " +
		"		isin.ValInt as Attr_%1_23_IsInvoice, " +
		
		"		amtr.ValReal as Attr_%1_37_AmountTR, " +
		"		ambe.ValReal as Attr_%1_38_AmountBE " +
		
		"		from KPO_FIN_DTreeCore dt " +
				
		"		left join LLAttrData llInvoiceType on llInvoiceType.ID = dt.DataID and llInvoiceType.VerNum = dt.VersionNum and llInvoiceType.DefID = %1 and llInvoiceType.AttrID = 2 " +
		"		left join KPO_FIN_InvoiceTypes it on it.Attr_RecordID = llInvoiceType.ValInt " +
			
		"		left join LLAttrData esfRN on esfRN.ID = dt.DataID and esfRN.VerNum = dt.VersionNum and esfRN.DefID = %1 and esfRN.AttrID = 15 " +
		"		left join LLAttrData cn on cn.ID = dt.DataID and cn.VerNum = dt.VersionNum and cn.DefID = %1 and cn.AttrID = 16 " +
		"		left join LLAttrData id on id.ID = dt.DataID and id.VerNum = dt.VersionNum and id.DefID = %1 and id.AttrID = 34 " +
				
		"		left join LLAttrData py on py.ID = dt.DataID and py.VerNum = dt.VersionNum and py.DefID = %1 and py.AttrID = 3 " +
		"		left join KPO_FIN_InvoiceYears pyd on pyd.Attr_RecordID = py.ValInt " +
				
		"		left join LLAttrData fi on fi.ID = dt.DataID and fi.VerNum = dt.VersionNum and fi.DefID = %1 and fi.AttrID = 4 " +
		"		left join LLAttrData ref on ref.ID = dt.DataID and ref.VerNum = dt.VersionNum and ref.DefID = %1 and ref.AttrID = 20 " +
		"		left join LLAttrData assig on assig.ID = dt.DataID and assig.VerNum = dt.VersionNum and assig.DefID = %1 and assig.AttrID = 5 " +
		"		left join LLAttrData aoadn on aoadn.ID = dt.DataID and aoadn.VerNum = dt.VersionNum and aoadn.DefID = %1 and aoadn.AttrID = 6 " +
		"		left join LLAttrData aoadnd on aoadnd.ID = dt.DataID and aoadnd.VerNum = dt.VersionNum and aoadnd.DefID = %1 and aoadnd.AttrID = 26 " +
		"		left join LLAttrData cur on cur.ID = dt.DataID and cur.VerNum = dt.VersionNum and cur.DefID = %1 and cur.AttrID = 21 " +
				
		"		left join LLAttrData vc on vc.ID = dt.DataID and vc.VerNum = dt.VersionNum and vc.DefID = %1 and vc.AttrID = 17 " +
		"		left join KPO_FIN_InvoiceBinVendors vcd on vcd.Attr_RecordID = vc.ValInt " +
				
		"		left join LLAttrData dc on dc.ID = dt.DataID and dc.VerNum = dt.VersionNum and dc.DefID = %1 and dc.AttrID = 8 " +
		"		left join KPO_FIN_InvoiceDepartments dcd on dcd.Attr_RecordID = dc.ValInt " +
				
		"		left join LLAttrData dd on dd.ID = dt.DataID and dd.VerNum = dt.VersionNum and dd.DefID = %1 and dd.AttrID = 9 " +
		"		left join LLAttrData cld on cld.ID = dt.DataID and cld.VerNum = dt.VersionNum and cld.DefID = %1 and cld.AttrID = 27 " +
		"		left join LLAttrData cldoc on cldoc.ID = dt.DataID and cldoc.VerNum = dt.VersionNum and cldoc.DefID = %1 and cldoc.AttrID = 35 " +
		"		left join LLAttrData da on da.ID = dt.DataID and da.VerNum = dt.VersionNum and da.DefID = %1 and da.AttrID = 28 " +
		"		left join LLAttrData dtoud on dtoud.ID = dt.DataID and dtoud.VerNum = dt.VersionNum and dtoud.DefID = %1 and dtoud.AttrID = 29 " +
		"		left join LLAttrData dfromud on dfromud.ID = dt.DataID and dfromud.VerNum = dt.VersionNum and dfromud.DefID = %1 and dfromud.AttrID = 30 " +
		"		left join LLAttrData dtot on dtot.ID = dt.DataID and dtot.VerNum = dt.VersionNum and dtot.DefID = %1 and dtot.AttrID = 31 " +
				
		"		left join LLAttrData stat on stat.ID = dt.DataID and stat.VerNum = dt.VersionNum and stat.DefID = %1 and stat.AttrID = 10 " +
		"		left join KPO_FIN_InvoiceStatuses statd on statd.Attr_RecordID = stat.ValInt " +
		
		"		left join LLAttrData acc on acc.ID = dt.DataID and acc.VerNum = dt.VersionNum and acc.DefID = %1 and acc.AttrID = 11 " +
		"		left join KUAF accd on accd.ID = acc.ValInt " +
				
		"		left join LLAttrData sacc on sacc.ID = dt.DataID and sacc.VerNum = dt.VersionNum and sacc.DefID = %1 and sacc.AttrID = 18 " +
		"		left join KUAF saccd on saccd.ID = sacc.ValInt " +
				
		"		left join LLAttrData sh on sh.ID = dt.DataID and sh.VerNum = dt.VersionNum and sh.DefID = %1 and sh.AttrID = 19 " +
		"		left join KUAF shd on shd.ID = sh.ValInt " +
				
		"		left join LLAttrData pri on pri.ID = dt.DataID and pri.VerNum = dt.VersionNum and pri.DefID = %1 and pri.AttrID = 32 " +
				
		"		left join LLAttrData reason on reason.ID = dt.DataID and reason.VerNum = dt.VersionNum and reason.DefID = %1 and reason.AttrID = 12 " +
		"		left join KPO_FIN_InvoiceReasons reasond on reasond.Attr_RecordID = reason.ValInt " +
				
		"		left join LLAttrData udp on udp.ID = dt.DataID and udp.VerNum = dt.VersionNum and udp.DefID = %1 and udp.AttrID = 33 " +
		"		left join KUAF udpd on udpd.ID = udp.ValInt " +
				
		"		left join LLAttrData comm on comm.ID = dt.DataID and comm.VerNum = dt.VersionNum and comm.DefID = %1 and comm.AttrID = 13 " +
		"		left join LLAttrData isof on isof.ID = dt.DataID and isof.VerNum = dt.VersionNum and isof.DefID = %1 and isof.AttrID = 25 " +
		"		left join LLAttrData isin on isin.ID = dt.DataID and isin.VerNum = dt.VersionNum and isin.DefID = %1 and isin.AttrID = 23 " +
		
		"		left join LLAttrData amtr on amtr.ID = dt.DataID and amtr.VerNum = dt.VersionNum and amtr.DefID = %1 and amtr.AttrID = 37 " +
		"		left join LLAttrData ambe on ambe.ID = dt.DataID and ambe.VerNum = dt.VersionNum and ambe.DefID = %1 and ambe.AttrID = 38 " +
		
		"		left join KPO_FIN_DTreeCore dtp on dt.ParentID = dtp.DataID " +
		"		where dt.DataID = %2 " +
		"	) " +
		"UPDATE T " +
		"SET " +
		"	T.[DataID] = S.[DataID], " +
		"	T.[Attr_%1_2_InvoiceType] = S.[Attr_%1_2_InvoiceType], " +
		"	T.[Attr_%1_2_InvoiceType_DisplayValue] = S.[Attr_%1_2_InvoiceType_DisplayValue], " +
		"	T.[Attr_%1_15_ESFRegNumber] = S.[Attr_%1_15_ESFRegNumber], " +
		"	T.[Attr_%1_16_CompanyName] = S.[Attr_%1_16_CompanyName], " +
		"	T.[Attr_%1_34_InvoiceDate] = S.[Attr_%1_34_InvoiceDate], " +
		"	T.[Attr_%1_3_PostingYear] = S.[Attr_%1_3_PostingYear], " +
		"	T.[Attr_%1_3_PostingYear_DisplayValue] = S.[Attr_%1_3_PostingYear_DisplayValue], " +
		"	T.[Attr_%1_4_FI] = S.[Attr_%1_4_FI], " +
		"	T.[Attr_%1_20_Reference] = S.[Attr_%1_20_Reference], " +
		"	T.[Attr_%1_5_Assigment] =  S.[Attr_%1_5_Assigment], " +
		"	T.[Attr_%1_6_AoADNNumber] = S.[Attr_%1_6_AoADNNumber], " +
		"	T.[Attr_%1_26_AoADNDate] = S.[Attr_%1_26_AoADNDate], " +
		"	T.[Attr_%1_21_Currency] = S.[Attr_%1_21_Currency], " +
		"	T.[Attr_%1_17_VendorCode] = S.[Attr_%1_17_VendorCode], " +
		"	T.[Attr_%1_17_VendorCode_DisplayValue] = S.[Attr_%1_17_VendorCode_DisplayValue], " +
		"	T.[Attr_%1_8_DepartmentCode] = S.[Attr_%1_8_DepartmentCode], " +
		"	T.[Attr_%1_8_DepartmentCode_DisplayValue] = S.[Attr_%1_8_DepartmentCode_DisplayValue], " +
		"	T.[Attr_%1_9_DueDate] = S.[Attr_%1_9_DueDate], " +
		"	T.[Attr_%1_27_ClearingDate] = S.[Attr_%1_27_ClearingDate], " +
		"	T.[Attr_%1_35_ClearingDocument] = S.[Attr_%1_35_ClearingDocument], " +
		"	T.[Attr_%1_28_DocumentArchived] = S.[Attr_%1_28_DocumentArchived], " +
		"	T.[Attr_%1_29_TransferDateToUD] = S.[Attr_%1_29_TransferDateToUD], " +
		"	T.[Attr_%1_30_TransferDateFromUD] = S.[Attr_%1_30_TransferDateFromUD], " +
		"	T.[Attr_%1_31_TransferToTrasury] = S.[Attr_%1_31_TransferToTrasury], " +
		"	T.[Attr_%1_10_Status] = S.[Attr_%1_10_Status], " +
		"	T.[Attr_%1_10_Status_DisplayValue] = S.[Attr_%1_10_Status_DisplayValue], " +
		"	T.[Attr_%1_11_Accountant] = S.[Attr_%1_11_Accountant], " +
		"	T.[Attr_%1_11_Accountant_DisplayValue] = S.[Attr_%1_11_Accountant_DisplayValue], " +
		"	T.[Attr_%1_18_SeniorAccountant] = S.[Attr_%1_18_SeniorAccountant], " +
		"	T.[Attr_%1_18_SeniorAccountant_DisplayValue] = S.[Attr_%1_18_SeniorAccountant_DisplayValue], " +
		"	T.[Attr_%1_19_SectionHead] = S.[Attr_%1_19_SectionHead], " +
		"	T.[Attr_%1_19_SectionHead_DisplayValue] = S.[Attr_%1_19_SectionHead_DisplayValue], " +
		"	T.[Attr_%1_32_Priority] = S.[Attr_%1_32_Priority], " +
		"	T.[Attr_%1_12_Reason] = S.[Attr_%1_12_Reason], " +
		"	T.[Attr_%1_12_Reason_DisplayValue] = S.[Attr_%1_12_Reason_DisplayValue], " + 
		"	T.[Attr_%1_33_UPPerformer] = S.[Attr_%1_33_UPPerformer], " +
		"	T.[Attr_%1_33_UPPerformer_DisplayValue] = S.[Attr_%1_33_UPPerformer_DisplayValue], " + 
		"	T.[Attr_%1_13_Comment] = S.[Attr_%1_13_Comment], " +
		"	T.[Attr_%1_25_IsOffset] = S.[Attr_%1_25_IsOffset], " +
		"	T.[Attr_%1_23_IsInvoice] = S.[Attr_%1_23_IsInvoice], " +
		"	T.[Attr_%1_37_AmountTR] = S.[Attr_%1_37_AmountTR], " +
		"	T.[Attr_%1_38_AmountBE] = S.[Attr_%1_38_AmountBE] " +
		"FROM KPO_FIN_LLAttrData AS T " +
		"INNER JOIN SOURCE_TABLE AS S ON T.DataID = S.DataID AND S.DataID = %2; " +
		
		"IF @@ROWCOUNT = 0 " +
		"BEGIN " +
		"	with SOURCE_TABLE (DataID, " +
		"		Attr_%1_2_InvoiceType, " +
		"		Attr_%1_2_InvoiceType_DisplayValue, " +
		"		Attr_%1_15_ESFRegNumber, " +
		"		Attr_%1_16_CompanyName, " +
		"		Attr_%1_34_InvoiceDate, " +
		"		Attr_%1_3_PostingYear, " +
		"		Attr_%1_3_PostingYear_DisplayValue, " +
		"		Attr_%1_4_FI, " +
		"		Attr_%1_20_Reference, " +
		"		Attr_%1_5_Assigment, " +
		"		Attr_%1_6_AoADNNumber, " +
		"		Attr_%1_26_AoADNDate, " +
		"		Attr_%1_21_Currency, " +
		"		Attr_%1_17_VendorCode, " +
		"		Attr_%1_17_VendorCode_DisplayValue, " +
		"		Attr_%1_8_DepartmentCode, " +
		"		Attr_%1_8_DepartmentCode_DisplayValue, " +
		"		Attr_%1_9_DueDate, " +
		"		Attr_%1_27_ClearingDate, " +
		"		Attr_%1_35_ClearingDocument, " +
		"		Attr_%1_28_DocumentArchived, " +
		"		Attr_%1_29_TransferDateToUD, " +
		"		Attr_%1_30_TransferDateFromUD, " +
		"		Attr_%1_31_TransferToTrasury, " +
		"		Attr_%1_10_Status, " +
		"		Attr_%1_10_Status_DisplayValue, " +
		"		Attr_%1_11_Accountant, " +
		"		Attr_%1_11_Accountant_DisplayValue, " +
		"		Attr_%1_18_SeniorAccountant, " +
		"		Attr_%1_18_SeniorAccountant_DisplayValue, " +
		"		Attr_%1_19_SectionHead, " +
		"		Attr_%1_19_SectionHead_DisplayValue, " +
		"		Attr_%1_32_Priority, " +
		"		Attr_%1_12_Reason, " +
		"		Attr_%1_12_Reason_DisplayValue, " +
		"		Attr_%1_33_UPPerformer, " +
		"		Attr_%1_33_UPPerformer_DisplayValue, " +
		"		Attr_%1_13_Comment, " +
		"		Attr_%1_25_IsOffset, " +
		"		Attr_%1_23_IsInvoice, " +
		"		Attr_%1_37_AmountTR, " +
		"		Attr_%1_38_AmountBE) as ( " +
		"	select dt.DataID, " +
		"		llInvoiceType.ValInt as Attr_%1_2_InvoiceType, it.Attr_InvoiceType as Attr_%1_2_InvoiceType_DisplayValue, " +
		"		esfRN.ValStr as Attr_%1_15_ESFRegNumber, " +
		"		cn.ValStr as Attr_%1_16_CompanyName, " +
		"		id.ValDate as Attr_%1_34_InvoiceDate, " +
		"		py.ValInt as Attr_%1_3_PostingYear, pyd.Attr_Year as Attr_%1_3_PostingYear_DisplayValue, " +
		"		fi.ValStr as Attr_%1_4_FI, " +
		"		ref.ValStr as Attr_%1_20_Reference, " +
		"		assig.ValStr as Attr_%1_5_Assigment, " +
		"		aoadn.ValStr as Attr_%1_6_AoADNNumber, " +
		"		aoadnd.ValDate as Attr_%1_26_AoADNDate, " +
		"		cur.ValStr as Attr_%1_21_Currency, " +
		"		vc.ValInt as Attr_%1_17_VendorCode, vcd.VendorID + ' ' + vcd.VendorName as Attr_%1_17_VendorCode_DisplayValue, " +
		"		dc.ValInt as Attr_%1_8_DepartmentCode, dcd.Attr_Code + ' ' + dcd.Attr_Department as Attr_%1_8_DepartmentCode_DisplayValue, " +
		"		dd.ValDate as Attr_%1_9_DueDate, " +
		"		cld.ValDate as Attr_%1_27_ClearingDate, " +
		"		cldoc.ValStr as Attr_%1_35_ClearingDocument, " +
		"		da.ValDate as Attr_%1_28_DocumentArchived, " +
		"		dtoud.ValDate as Attr_%1_29_TransferDateToUD, " +
		"		dfromud.ValDate as Attr_%1_30_TransferDateFromUD, " +
		"		dtot.ValDate as Attr_%1_31_TransferToTrasury, " +
		"		stat.ValInt as Attr_%1_10_Status, statd.Attr_Status as Attr_%1_10_Status_DisplayValue, " +
		"		acc.ValInt as Attr_%1_11_Accountant, '(' + accd.Name + ') ' + accd.LastName + ' ' + accd.FirstName as Attr_%1_11_Accountant_DisplayValue, " +
		"		sacc.ValInt as Attr_%1_18_SeniorAccountant, '(' + saccd.Name + ') ' + saccd.LastName + ' ' + saccd.FirstName as Attr_%1_11_SeniorAccountant_DisplayValue, " +
		"		sh.ValInt as Attr_%1_19_SectionHead, '(' + shd.Name + ') ' + shd.LastName + ' ' + shd.FirstName as Attr_%1_19_SectionHead_DisplayValue, " +
		"		pri.ValStr as Attr_%1_32_Priority, " +
		"		reason.ValInt as Attr_%1_12_Reason, reasond.Attr_Reason as Attr_%1_12_Reason_DisplayValue, " +
		"		udp.ValInt as Attr_%1_33_UPPerformer, '(' + udpd.Name + ') ' + udpd.LastName + ' ' + udpd.FirstName as Attr_%1_33_UPPerformer_DisplayValue, " +
		"		comm.ValLong as Attr_%1_13_Comment, " +
		"		isof.ValInt as Attr_%1_25_IsOffset, " +
		"		isin.ValInt as Attr_%1_23_IsInvoice, " +
		
		"		amtr.ValReal as Attr_%1_37_AmountTR, " +
		"		ambe.ValReal as Attr_%1_38_AmountBE" +
				
		"		from KPO_FIN_DTreeCore dt " +
				
		"		left join LLAttrData llInvoiceType on llInvoiceType.ID = dt.DataID and llInvoiceType.VerNum = dt.VersionNum and llInvoiceType.DefID = %1 and llInvoiceType.AttrID = 2 " +
		"		left join KPO_FIN_InvoiceTypes it on it.Attr_RecordID = llInvoiceType.ValInt " +
				
		"		left join LLAttrData esfRN on esfRN.ID = dt.DataID and esfRN.VerNum = dt.VersionNum and esfRN.DefID = %1 and esfRN.AttrID = 15 " +
		"		left join LLAttrData cn on cn.ID = dt.DataID and cn.VerNum = dt.VersionNum and cn.DefID = %1 and cn.AttrID = 16 " +
		"		left join LLAttrData id on id.ID = dt.DataID and id.VerNum = dt.VersionNum and id.DefID = %1 and id.AttrID = 34 " +
				
		"		left join LLAttrData py on py.ID = dt.DataID and py.VerNum = dt.VersionNum and py.DefID = %1 and py.AttrID = 3 " +
		"		left join KPO_FIN_InvoiceYears pyd on pyd.Attr_RecordID = py.ValInt " +
				
		"		left join LLAttrData fi on fi.ID = dt.DataID and fi.VerNum = dt.VersionNum and fi.DefID = %1 and fi.AttrID = 4 " +
		"		left join LLAttrData ref on ref.ID = dt.DataID and ref.VerNum = dt.VersionNum and ref.DefID = %1 and ref.AttrID = 20 " +
		"		left join LLAttrData assig on assig.ID = dt.DataID and assig.VerNum = dt.VersionNum and assig.DefID = %1 and assig.AttrID = 5 " +
		"		left join LLAttrData aoadn on aoadn.ID = dt.DataID and aoadn.VerNum = dt.VersionNum and aoadn.DefID = %1 and aoadn.AttrID = 6 " +
		"		left join LLAttrData aoadnd on aoadnd.ID = dt.DataID and aoadnd.VerNum = dt.VersionNum and aoadnd.DefID = %1 and aoadnd.AttrID = 26 " +
		"		left join LLAttrData cur on cur.ID = dt.DataID and cur.VerNum = dt.VersionNum and cur.DefID = %1 and cur.AttrID = 21 " +
				
		"		left join LLAttrData vc on vc.ID = dt.DataID and vc.VerNum = dt.VersionNum and vc.DefID = %1 and vc.AttrID = 17 " +
		"		left join KPO_FIN_InvoiceBinVendors vcd on vcd.Attr_RecordID = vc.ValInt " +
				
		"		left join LLAttrData dc on dc.ID = dt.DataID and dc.VerNum = dt.VersionNum and dc.DefID = %1 and dc.AttrID = 8 " +
		"		left join KPO_FIN_InvoiceDepartments dcd on dcd.Attr_RecordID = dc.ValInt " +
				
		"		left join LLAttrData dd on dd.ID = dt.DataID and dd.VerNum = dt.VersionNum and dd.DefID = %1 and dd.AttrID = 9 " +
		"		left join LLAttrData cld on cld.ID = dt.DataID and cld.VerNum = dt.VersionNum and cld.DefID = %1 and cld.AttrID = 27 " +
		"		left join LLAttrData cldoc on cldoc.ID = dt.DataID and cldoc.VerNum = dt.VersionNum and cldoc.DefID = %1 and cldoc.AttrID = 35 " +
		"		left join LLAttrData da on da.ID = dt.DataID and da.VerNum = dt.VersionNum and da.DefID = %1 and da.AttrID = 28 " +
		"		left join LLAttrData dtoud on dtoud.ID = dt.DataID and dtoud.VerNum = dt.VersionNum and dtoud.DefID = %1 and dtoud.AttrID = 29 " +
		"		left join LLAttrData dfromud on dfromud.ID = dt.DataID and dfromud.VerNum = dt.VersionNum and dfromud.DefID = %1 and dfromud.AttrID = 30 " +
		"		left join LLAttrData dtot on dtot.ID = dt.DataID and dtot.VerNum = dt.VersionNum and dtot.DefID = %1 and dtot.AttrID = 31 " +
				
		"		left join LLAttrData stat on stat.ID = dt.DataID and stat.VerNum = dt.VersionNum and stat.DefID = %1 and stat.AttrID = 10 " +
		"		left join KPO_FIN_InvoiceStatuses statd on statd.Attr_RecordID = stat.ValInt " +
				
		"		left join LLAttrData acc on acc.ID = dt.DataID and acc.VerNum = dt.VersionNum and acc.DefID = %1 and acc.AttrID = 11 " +
		"		left join KUAF accd on accd.ID = acc.ValInt " +
				
		"		left join LLAttrData sacc on sacc.ID = dt.DataID and sacc.VerNum = dt.VersionNum and sacc.DefID = %1 and sacc.AttrID = 18 " +
		"		left join KUAF saccd on saccd.ID = sacc.ValInt " +
				
		"		left join LLAttrData sh on sh.ID = dt.DataID and sh.VerNum = dt.VersionNum and sh.DefID = %1 and sh.AttrID = 19 " +
		"		left join KUAF shd on shd.ID = sh.ValInt " +
				
		"		left join LLAttrData pri on pri.ID = dt.DataID and pri.VerNum = dt.VersionNum and pri.DefID = %1 and pri.AttrID = 32 " +
				
		"		left join LLAttrData reason on reason.ID = dt.DataID and reason.VerNum = dt.VersionNum and reason.DefID = %1 and reason.AttrID = 12 " +
		"		left join KPO_FIN_InvoiceReasons reasond on reasond.Attr_RecordID = reason.ValInt " +
				
		"		left join LLAttrData udp on udp.ID = dt.DataID and udp.VerNum = dt.VersionNum and udp.DefID = %1 and udp.AttrID = 33 " +
		"		left join KUAF udpd on udpd.ID = udp.ValInt " +
				
		"		left join LLAttrData comm on comm.ID = dt.DataID and comm.VerNum = dt.VersionNum and comm.DefID = %1 and comm.AttrID = 13 " +
		"		left join LLAttrData isof on isof.ID = dt.DataID and isof.VerNum = dt.VersionNum and isof.DefID = %1 and isof.AttrID = 25 " +
		"		left join LLAttrData isin on isin.ID = dt.DataID and isin.VerNum = dt.VersionNum and isin.DefID = %1 and isin.AttrID = 23 " +
				
		"		left join LLAttrData amtr on amtr.ID = dt.DataID and amtr.VerNum = dt.VersionNum and amtr.DefID = %1 and amtr.AttrID = 37 " +
		"		left join LLAttrData ambe on ambe.ID = dt.DataID and ambe.VerNum = dt.VersionNum and ambe.DefID = %1 and ambe.AttrID = 38 " +
				
		"		left join KPO_FIN_DTreeCore dtp on dt.ParentID = dtp.DataID " +
		"		where dt.DataID = %2 " +
		"	) " +
		"	INSERT INTO KPO_FIN_LLAttrData ( " +
		"	DataID, " +
		"	Attr_%1_2_InvoiceType, " +
		"	Attr_%1_2_InvoiceType_DisplayValue, " +
		"	Attr_%1_15_ESFRegNumber, " +
		"	Attr_%1_16_CompanyName, " +
		"	Attr_%1_34_InvoiceDate, " +
		"	Attr_%1_3_PostingYear, " +
		"	Attr_%1_3_PostingYear_DisplayValue, " +
		"	Attr_%1_4_FI, " +
		"	Attr_%1_20_Reference, " +
		"	Attr_%1_5_Assigment, " +
		"	Attr_%1_6_AoADNNumber, " +
		"	Attr_%1_26_AoADNDate, " +
		"	Attr_%1_21_Currency, " +
		"	Attr_%1_17_VendorCode, " +
		"	Attr_%1_17_VendorCode_DisplayValue, " +
		"	Attr_%1_8_DepartmentCode, " +
		"	Attr_%1_8_DepartmentCode_DisplayValue, " +
		"	Attr_%1_9_DueDate, " +
		"	Attr_%1_27_ClearingDate, " +
		"	Attr_%1_35_ClearingDocument, " +
		"	Attr_%1_28_DocumentArchived, " +
		"	Attr_%1_29_TransferDateToUD, " +
		"	Attr_%1_30_TransferDateFromUD, " +
		"	Attr_%1_31_TransferToTrasury, " +
		"	Attr_%1_10_Status, " +
		"	Attr_%1_10_Status_DisplayValue, " +
		"	Attr_%1_11_Accountant, " +
		"	Attr_%1_11_Accountant_DisplayValue, " +
		"	Attr_%1_18_SeniorAccountant, " +
		"	Attr_%1_18_SeniorAccountant_DisplayValue, " +
		"	Attr_%1_19_SectionHead, " +
		"	Attr_%1_19_SectionHead_DisplayValue, " +
		"	Attr_%1_32_Priority, " +
		"	Attr_%1_12_Reason, " +
		"	Attr_%1_12_Reason_DisplayValue, " +
		"	Attr_%1_33_UPPerformer, " +
		"	Attr_%1_33_UPPerformer_DisplayValue, " +
		"	Attr_%1_13_Comment, " +
		"	Attr_%1_25_IsOffset, " +
		"	Attr_%1_23_IsInvoice, " +
		"	Attr_%1_37_AmountTR, " +
		"	Attr_%1_38_AmountBE) " +
		"	SELECT DataID, " +
		"	Attr_%1_2_InvoiceType, " +
		"	Attr_%1_2_InvoiceType_DisplayValue, " +
		"	Attr_%1_15_ESFRegNumber, " +
		"	Attr_%1_16_CompanyName, " +
		"	Attr_%1_34_InvoiceDate, " +
		"	Attr_%1_3_PostingYear, " +
		"	Attr_%1_3_PostingYear_DisplayValue, " +
		"	Attr_%1_4_FI, " +
		"	Attr_%1_20_Reference, " +
		"	Attr_%1_5_Assigment, " +
		"	Attr_%1_6_AoADNNumber, " +
		"	Attr_%1_26_AoADNDate, " +
		"	Attr_%1_21_Currency, " +
		"	Attr_%1_17_VendorCode, " +
		"	Attr_%1_17_VendorCode_DisplayValue, " +
		"	Attr_%1_8_DepartmentCode, " +
		"	Attr_%1_8_DepartmentCode_DisplayValue, " +
		"	Attr_%1_9_DueDate, " +
		"	Attr_%1_27_ClearingDate, " +
		"	Attr_%1_35_ClearingDocument, " +
		"	Attr_%1_28_DocumentArchived, " +
		"	Attr_%1_29_TransferDateToUD, " +
		"	Attr_%1_30_TransferDateFromUD, " +
		"	Attr_%1_31_TransferToTrasury, " +
		"	Attr_%1_10_Status, " +
		"	Attr_%1_10_Status_DisplayValue, " +
		"	Attr_%1_11_Accountant, " +
		"	Attr_%1_11_Accountant_DisplayValue, " +
		"	Attr_%1_18_SeniorAccountant, " +
		"	Attr_%1_18_SeniorAccountant_DisplayValue, " +
		"	Attr_%1_19_SectionHead, " +
		"	Attr_%1_19_SectionHead_DisplayValue, " +
		"	Attr_%1_32_Priority, " +
		"	Attr_%1_12_Reason, " +
		"	Attr_%1_12_Reason_DisplayValue, " +
		"	Attr_%1_33_UPPerformer, " +
		"	Attr_%1_33_UPPerformer_DisplayValue, " +
		"	Attr_%1_13_Comment, " +
		"	Attr_%1_25_IsOffset, " +
		"	Attr_%1_23_IsInvoice, " +
		"	Attr_%1_37_AmountTR, " +
		"	Attr_%1_38_AmountBE " +
		"	FROM SOURCE_TABLE AS S " +
		"	WHERE NOT EXISTS ( " +
		"		SELECT 1 " +
		"		FROM KPO_FIN_LLAttrData AS T " +
		"		WHERE T.DataID = S.DataID " +
		"	); " +
		"END " +
		"COMMIT TRAN; "
		
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		Integer finInvoicesCategory = settings.FinanceInvoicesCategoryID
		updateFinLLAttrDataSql = Str.Format(updateFinLLAttrDataSql, finInvoicesCategory, nodeID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, updateFinLLAttrDataSql, false)
		echo(res)
	end
	
	function void updateFinStructureByNodeID(Object prgCtx, Integer nodeID)
		
		.updateFinDTreeByNodeID(prgCtx, nodeID)
		.updateFinLLAttrDataByNodeID(prgCtx, nodeID)
		echo(1)
	end
	
	function void __testUpdateFinStructureByNodeID()
		
		Object prgCtx = $SSCommon.Utils.getAdminPrgCtx
		Integer nodeID = 123 
		
		.updateFinDTreeByNodeID(prgCtx, nodeID)
		.updateFinLLAttrDataByNodeID(prgCtx, nodeID)
		echo(1)
	end
end
