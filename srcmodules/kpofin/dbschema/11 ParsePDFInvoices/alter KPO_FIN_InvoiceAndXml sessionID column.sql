DECLARE @table_id AS INT
DECLARE @name_column_id AS INT
DECLARE @sql nvarchar(255) 

-- Find table id
SET @table_id = OBJECT_ID('KPO_FIN_InvoiceAndXml')

-- Find name column id
SELECT @name_column_id = column_id
FROM sys.columns
WHERE object_id = @table_id
AND name = 'sessionID'

-- Remove default constraint from name column
SELECT @sql = 'ALTER TABLE KPO_FIN_InvoiceAndXml DROP CONSTRAINT ' + D.name
FROM sys.default_constraints AS D
WHERE D.parent_object_id = @table_id
AND D.parent_column_id = @name_column_id
EXECUTE sp_executesql @sql
go
alter table KPO_FIN_InvoiceAndXml alter column [sessionID] VARBINARY(8)
go
alter table KPO_FIN_InvoiceAndXml alter column [sessionID] UNIQUEIDENTIFIER NOT NULL
go