declare @RefTable table ([NAME] nvarchar(100), DISPLAY_NAME nvarchar(150), SERVICE_QUALIFIED_NAME nvarchar(1024))

insert into @RefTable ([NAME], DISPLAY_NAME, SERVICE_QUALIFIED_NAME)
SELECT 'WareContract', 'Warehouse Contracts', 'SAPDM.KPO.Reference.WareContractReference, SAPDM.KPO.Reference'
insert into @RefTable ([NAME], DISPLAY_NAME, SERVICE_QUALIFIED_NAME)
SELECT 'WarePolineCascade', 'Warehouse PO Lines', 'SAPDM.KPO.Reference.WarePolineCascadeReference, SAPDM.KPO.Reference'
insert into @RefTable ([NAME], DISPLAY_NAME, SERVICE_QUALIFIED_NAME)
SELECT 'WareDeliveryNote', 'Warehouse Delivery Notes', 'SAPDM.KPO.Reference.WareDeliveryNoteReference, SAPDM.KPO.Reference'
insert into @RefTable ([NAME], DISPLAY_NAME, SERVICE_QUALIFIED_NAME)
SELECT 'WareShippingInvoice', 'Warehouse Shipping Invoices', 'SAPDM.KPO.Reference.WareShippingInvoiceReference, SAPDM.KPO.Reference'
insert into @RefTable ([NAME], DISPLAY_NAME, SERVICE_QUALIFIED_NAME)
SELECT 'WareMaterialDocNum', 'Warehouse Material DocNumbers', 'SAPDM.KPO.Reference.WareMaterialDocNumberReference, SAPDM.KPO.Reference'
insert into @RefTable ([NAME], DISPLAY_NAME, SERVICE_QUALIFIED_NAME)
SELECT 'WareBatch', 'Warehouse Batches', 'SAPDM.KPO.Reference.WareBatchReference, SAPDM.KPO.Reference'


MERGE INTO SAPDM_REFERENCES t
	USING @RefTable s
	ON t.[NAME] = s.[NAME]
	WHEN MATCHED and not (t.DISPLAY_NAME = s.DISPLAY_NAME and t.SERVICE_QUALIFIED_NAME = s.SERVICE_QUALIFIED_NAME) THEN
	UPDATE SET t.DISPLAY_NAME = s.DISPLAY_NAME, t.SERVICE_QUALIFIED_NAME = s.SERVICE_QUALIFIED_NAME
	WHEN NOT MATCHED THEN
		INSERT  ([NAME], DISPLAY_NAME, SERVICE_QUALIFIED_NAME)
		VALUES (s.[NAME], s.DISPLAY_NAME, s.SERVICE_QUALIFIED_NAME);






