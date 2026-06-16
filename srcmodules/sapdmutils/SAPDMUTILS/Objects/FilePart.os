package SAPDMUTILS::Objects

public object FilePart inherits SAPDMUTILS::Objects

	public		Integer	BoxId
	public		Date	DateClose = 2013-03-29T01:21:49
	public		Date	DateOpen = 2013-03-29T01:21:53
	public		Integer	DocSubtypeId
	public		String	FileIndex
	public		String	FilePartIndex
	public		String	FilePartNumber
	public		Integer	ID
	public		String	Location
	public		String	Name
	public		String	RSI
	public		Date	RetentionDate = 2013-03-29T01:23:39
	public		String	RetentionPeriod
	public		String	STATUS_CODE_ARCHIVE = 'AVAILABLE'
	public		String	STATUS_CODE_BORROWED = 'BORROWED'
	public		String	STATUS_CODE_CLOSED = 'CLOSED'
	public		String	STATUS_CODE_DISPOSAL = 'DESTROY_PENDING'
	public		String	STATUS_CODE_DISPOSED = 'DESTROYED'
	public		String	STATUS_CODE_OPEN = 'OPEN'
	public		String	STATUS_CODE_TRANSFER = 'TRANSFER_PENDING'
	public		String	ScanBatch
	public		String	Status
	public		Integer	UnitId


	override script Documentation
	
		/*
		???????? ???? ????
			- fpIndex
			- fpDateOpen
			- fpDateClose
			- fpNumber
			- fpSubtype
			- fpUnitId
			- fpFileIndex
		*/
		
	
	endscript

	script Get
	
		
		
		function Frame New()
			Frame tet = Frame.New({{"fParent", this}})
			return tet
		end
	
	endscript

end
