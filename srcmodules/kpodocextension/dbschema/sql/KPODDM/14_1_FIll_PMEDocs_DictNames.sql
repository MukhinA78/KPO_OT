set xact_abort on;

begin try
	begin transaction;

	declare @Tmp table (
		ID numeric(10, 0) not null,
		DictName nvarchar(256) not null,
		DictDescr nvarchar(512) not null,
		languageCode nvarchar(20) not null
	);

	insert into @Tmp (ID, DictName, DictDescr, languageCode)
	values
		(53001, N'DDM Matrix statuses', N'DDM Matrix statuses', N'_en_US'),
		(53001, N'DDM Matrix statuses', N'DDM Matrix statuses', N'_ru_RU'),
		(53002, N'DDM Document Statuses', N'DDM Document Statuses', N'_en_US'),
		(53002, N'DDM Document Statuses', N'DDM Document Statuses', N'_ru_RU'),
		(53003, N'DDM Roles', N'DDM Roles', N'_en_US'),
		(53003, N'DDM Roles', N'DDM Roles', N'_ru_RU');

	merge into dbo.PMEDocs_DictNames as wt
	using @Tmp as t
		on wt.ID = t.ID
		and wt.languageCode = t.languageCode
	when matched then
		update set
			wt.DictName = t.DictName,
			wt.DictDescr = t.DictDescr
	when not matched then
		insert (
			ID,
			DictName,
			DictDescr,
			languageCode
		)
		values (
			t.ID,
			t.DictName,
			t.DictDescr,
			t.languageCode
		);

	select *
	from dbo.PMEDocs_DictNames
	where ID in (53001, 53002, 53003)
	order by ID, languageCode;

	commit transaction;

	print N'PMEDocs_DictNames release data script completed successfully.';
end try
begin catch
	if @@trancount > 0
		rollback transaction;

	declare @ErrorMessage nvarchar(4000) = error_message();
	declare @ErrorSeverity int = error_severity();
	declare @ErrorState int = error_state();

	print N'PMEDocs_DictNames release data script failed.';
	raiserror(@ErrorMessage, @ErrorSeverity, @ErrorState);
end catch;