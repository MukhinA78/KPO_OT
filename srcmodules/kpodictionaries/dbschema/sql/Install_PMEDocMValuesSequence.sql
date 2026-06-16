CREATE SEQUENCE PMEDocMValuesSequence
  AS bigint
  START WITH 1
  INCREMENT BY 1
  NO CYCLE
  CACHE;

DECLARE @sth bigint;
SET @sth = IDENT_CURRENT('PMEDocMValues') + 1;
DECLARE @sql nvarchar(max);
SET @sql = N'ALTER SEQUENCE PMEDocMValuesSequence RESTART WITH ' + cast(@sth as nvarchar(20)) + ';';
EXEC(@sql);
