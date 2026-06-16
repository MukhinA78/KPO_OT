package WAREHOUSEDOCS

public object Constants inherits WAREHOUSEDOCS::warehousedocsRoot
	public		List	fAttributeNames = { 'Document Type', 'Sequence Number', 'Full Path', 'WO Number', 'Old Number', 'PO', 'Contract', 'Polines', 'Room', 'Row', 'Cabinet', 'Shelf', 'Folder', 'Call-off', '#', 'Original document name', 'PO lines', "Warehouse" }
	public		String	fCabinetFieldName_CabinetNumber = 'Attr_CabinetNumber'
	public		String	fDocTypeFieldName_Code = 'Attr_Code'
	public		String	fDocTypeFieldName_IsWarehouseDoc = 'Attr_IsWarehouseDoc'
	public		String	fFolderFieldName_FolderNumber = 'Attr_FolderNumber'
	public		String	fPoFieldName_PO = 'Attr_PO'
	public		String	fPoFieldName_Prefix = 'Attr_Prefix'
	public		String 	fPoFieldName_VendorName = 'Attr_VendorName'
	public		String	fPolinesFieldName_PO = 'Attr_PO'
	public		String	fPolinesFieldName_PO2 = 'Attr_PO2'
	public		String	fRoomFieldName_Building = 'Attr_Building'
	public		String	fRoomFieldName_RoomNumber = 'Attr_RoomNumber'
	public		String	fRoomFieldName_Type = 'Attr_Type'
	public		String	fRowFieldName_RowNumber = 'Attr_RowNumber'
	public		String	fWoFieldName_WONUM = 'Attr_WoNum'
	public		String	fConFieldName_PO = 'Attr_PO'
	public		String	fPoFieldName_Contract = 'Attr_PONum'
	public		String	fPoNumFull_Contract = 'Attr_FinNum'
	public		String	fPoFieldName_COC = 'Attr_COCNum'
	public		String	fFieldName_POLines = 'Attr_POLineNum'
	
	public		Integer	fSequenceType = -1
	public		String	fShelfFieldName_ShelfNumber = 'Attr_ShelfNumber'
	
	public		Integer	fWarehouseCategoryId = 422985 //08
	//public		Integer	fWarehouseCategoryId = 315419 // inner
	//public		Integer	fWarehouseCategoryId = 1674796 //07
	public		Integer	fScGroupID = 232203 //08
	//public		Integer	fScGroupID = 353241 //Inner
	//public		Integer	fScGroupID = 1673904 //07
	public		Integer	fArchiveGroupID = 233303 //08
	//public		Integer	fArchiveGroupID = 353242 //Inner
	//public		Integer	fArchiveGroupID = 1674293 //07
end
