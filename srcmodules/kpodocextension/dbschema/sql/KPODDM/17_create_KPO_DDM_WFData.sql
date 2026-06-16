/* create table KPO_DDM_WFData and constraint */
begin transaction;

begin try

    if object_id('KPO_DDM_WFData', 'u') is null
    begin
        create table KPO_DDM_WFData (
            ID numeric(10, 0) identity(1,1) not null,
            DDMID int not null,
            WFID int not null,
            MapID int not null,
            MapVersion int not null,
            InitKUAFID int not null,
            DateStart datetime not null,
            constraint PK_KPO_DDM_WFData primary key (ID)
        );
    end;

    if not exists (
        select 1
        from sys.key_constraints kc
        where kc.parent_object_id = object_id('KPO_DDM_WFData')
          and kc.[type] = 'uq'
          and kc.name = 'UQ_KPO_DDM_WFData_WFID'
    )
    and not exists (
        select 1
        from sys.indexes i
        where i.object_id = object_id('KPO_DDM_WFData')
          and i.name = 'UQ_KPO_DDM_WFData_WFID'
    )
    begin
        alter table KPO_DDM_WFData
            add constraint UQ_KPO_DDM_WFData_WFID
            unique (WFID);
    end;

    if not exists (
        select 1
        from sys.indexes i
        where i.object_id = object_id('KPO_DDM_WFData')
          and i.name = 'IX_KPO_DDM_WFData_DDMID'
    )
    begin
        create index IX_KPO_DDM_WFData_DDMID
            on KPO_DDM_WFData (DDMID);
    end;

    commit transaction;

end try
begin catch

    if @@trancount > 0
        rollback transaction;

    throw;

end catch;