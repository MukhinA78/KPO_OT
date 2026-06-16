alter view KPO_FIN_InvoiceBinVendors as
  select [Attr_RecordID], 
  Attr_Vendor VendorID, 
  Attr_Vendor_Name VendorName, 
  Attr_BUS_ID_NUM BusID, 
  showInAttr = case when Attr_Disabled = 'N' then 1 else 0 end, 
  1 showInSearch
  from KPO_Vendors