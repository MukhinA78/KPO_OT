if object_id(N'[%SCHEMA%].[KPO_DDM_MatrixStatuses]', N'U') is null
begin
	create table [%SCHEMA%].[KPO_DDM_MatrixStatuses] (
		[Attr_RecordID] [numeric](10, 0) identity(1, 1) not null,
		[Attr_Code] [nvarchar](50) not null,
		[Attr_Description] [nvarchar](255) null,
		[showInAttr] [int] null constraint [DF_KPO_DDM_MatrixStatuses_showInAttr] default 1,
		[showInSearch] [int] null constraint [DF_KPO_DDM_MatrixStatuses_showInSearch] default 1
	);
end;