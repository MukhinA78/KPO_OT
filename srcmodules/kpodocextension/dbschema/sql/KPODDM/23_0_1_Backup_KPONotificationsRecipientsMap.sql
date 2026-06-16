/* backup table */
declare @schema_name sysname = 'dbo';
declare @table_name sysname = 'KPONotificationsRecipientsMap';

declare @source_object nvarchar(517);
declare @backup_table_name sysname;
declare @backup_object nvarchar(517);
declare @timestamp varchar(14);
declare @sql nvarchar(max);

if object_id(quotename(@schema_name) + '.' + quotename(@table_name), 'u') is null
begin
    throw 50001, 'source table does not exist', 1;
end;

set @timestamp =
    convert(char(8), getdate(), 112) +
    replace(convert(char(8), getdate(), 108), ':', '');

set @source_object = quotename(@schema_name) + '.' + quotename(@table_name);
set @backup_table_name = @table_name + '_bak' + @timestamp;
set @backup_object = quotename(@schema_name) + '.' + quotename(@backup_table_name);

if object_id(@backup_object, 'u') is not null
begin
    throw 50002, 'backup table already exists', 1;
end;

set @sql = '
    select *
    into ' + @backup_object + '
    from ' + @source_object + ';
';

exec sp_executesql @sql;

select
    @source_object as source_table,
    @backup_object as backup_table;