/* create table KPO_DDM_AUDIT and indexes */
begin transaction;

begin try

    if object_id('dbo.KPO_DDM_AUDIT', 'u') is null
    begin
        create table dbo.KPO_DDM_AUDIT (
            ID numeric(10, 0) identity(1,1) not null,
            ObjectID int not null,
            ObjectType int not null,
            [Date] datetime not null,
            UserID int not null,
            [Action] nvarchar(255) collate SQL_Latin1_General_CP1_CS_AS not null,
            AttrName nvarchar(255) collate SQL_Latin1_General_CP1_CS_AS null,
            IsUserID int not null constraint DF_KPO_DDM_AUDIT_IsUserID default 0,
            ProjectID int null,
            Value1 nvarchar(max) collate SQL_Latin1_General_CP1_CS_AS null,
            Value2 nvarchar(max) collate SQL_Latin1_General_CP1_CS_AS null,
            DDMID int null,
            DocumentID int null,
            DisciplineID int null,
            constraint PK_DDM_AUDIT primary key (ID)
        );
    end;

    if not exists (
        select 1
        from sys.indexes i
        where i.object_id = object_id('dbo.KPO_DDM_AUDIT')
          and i.name = 'IX_KPO_DDM_AUDIT_DDMID'
    )
    begin
        create nonclustered index IX_KPO_DDM_AUDIT_DDMID
            on dbo.KPO_DDM_AUDIT (DDMID);
    end;

    if not exists (
        select 1
        from sys.indexes i
        where i.object_id = object_id('dbo.KPO_DDM_AUDIT')
          and i.name = 'IX_KPO_DDM_AUDIT_DocumentID'
    )
    begin
        create nonclustered index IX_KPO_DDM_AUDIT_DocumentID
            on dbo.KPO_DDM_AUDIT (DocumentID);
    end;

    if not exists (
        select 1
        from sys.indexes i
        where i.object_id = object_id('dbo.KPO_DDM_AUDIT')
          and i.name = 'IX_KPO_DDM_AUDIT_DisciplineID'
    )
    begin
        create nonclustered index IX_KPO_DDM_AUDIT_DisciplineID
            on dbo.KPO_DDM_AUDIT (DisciplineID);
    end;

    if not exists (
        select 1
        from sys.indexes i
        where i.object_id = object_id('dbo.KPO_DDM_AUDIT')
          and i.name = 'IX_KPO_DDM_AUDIT_Date'
    )
    begin
        create nonclustered index IX_KPO_DDM_AUDIT_Date
            on dbo.KPO_DDM_AUDIT ([Date]);
    end;

    commit transaction;

end try
begin catch

    if @@trancount > 0
        rollback transaction;

    throw;

end catch;