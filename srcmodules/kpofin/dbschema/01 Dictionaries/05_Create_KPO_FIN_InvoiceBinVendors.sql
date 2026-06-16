
execute('
CREATE VIEW KPO_FIN_InvoiceBinVendors
AS
select [Attr_RecordID], Attr_Vendor VendorID, Attr_Vendor_Name VendorName, Attr_BUS_ID_NUM BusID, 1 showInAttr, 1 showInSearch  from KPO_Vendors')