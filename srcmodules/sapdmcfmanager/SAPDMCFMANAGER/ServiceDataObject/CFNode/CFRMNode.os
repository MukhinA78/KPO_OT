package SAPDMCFMANAGER::ServiceDataObject::CFNode

public object CFRMNode inherits SAPDMCFMANAGER::ServiceDataObject::CFNode

	override	String	_SDOName = 'SAPDMClassificationManager.CFRMNode'
	public		Dynamic	fClosedDate
	public		Boolean	fClosedFlag = FALSE
	public		Dynamic	fCreateDate
	public		Integer	fCyclePeriod
	public		String	fDispAuthority
	override	Boolean	fEnabled = TRUE
	public		String	fEssential
	public		String	fFileNumber
	public		String	fFileStatus
	public		Dynamic	fFileStatusDate
	public		String	fKeywords
	override	String	fNamespace = 'SAPDMClassificationManager'
	public		String	fRSI
	override	String	fSDODescription = 'SDO description is missing'
	public		String	fStorage
	public		String	fSubject
	override	Boolean	isAbstract = FALSE
	override	Boolean	isEnum = FALSE
	override	Assoc	properties = assoc{ 'fRSI': assoc{ 'isArray': FALSE, 'typeName': 'String', 'description': 'Undefined', 'namespace': Undefined, 'isNillable': TRUE, 'isReadOnly': FALSE, 'isSDO': FALSE, 'isEnum': FALSE }, 'fFileStatus': assoc{ 'typeName': 'String', 'isNillable': TRUE, 'namespace': Undefined, 'isArray': FALSE, 'isReadOnly': FALSE, 'description': 'Undefined', 'isSDO': FALSE, 'isEnum': FALSE }, 'fCyclePeriod': assoc{ 'isEnum': FALSE, 'typeName': 'Integer', 'namespace': Undefined, 'isNillable': TRUE, 'isSDO': FALSE, 'description': 'Undefined', 'isArray': FALSE, 'isReadOnly': FALSE }, 'fFileStatusDate': assoc{ 'isNillable': TRUE, 'typeName': 'Date', 'isSDO': FALSE, 'isReadOnly': FALSE, 'namespace': Undefined, 'description': 'Undefined', 'isEnum': FALSE, 'isArray': FALSE }, 'fDispAuthority': assoc{ 'isReadOnly': FALSE, 'isSDO': FALSE, 'typeName': 'String', 'description': 'Undefined', 'isNillable': TRUE, 'isArray': FALSE, 'isEnum': FALSE, 'namespace': Undefined }, 'fClosedDate': assoc{ 'isNillable': TRUE, 'isEnum': FALSE, 'isArray': FALSE, 'description': 'Undefined', 'typeName': 'Date', 'isSDO': FALSE, 'namespace': Undefined, 'isReadOnly': FALSE }, 'fCreateDate': assoc{ 'isReadOnly': FALSE, 'namespace': Undefined, 'isArray': FALSE, 'isSDO': FALSE, 'typeName': 'Date', 'description': 'Undefined', 'isNillable': TRUE, 'isEnum': FALSE }, 'fStorage': assoc{ 'typeName': 'String', 'isArray': FALSE, 'isReadOnly': FALSE, 'isSDO': FALSE, 'isEnum': FALSE, 'isNillable': TRUE, 'namespace': Undefined, 'description': 'Undefined' }, 'fEssential': assoc{ 'isNillable': TRUE, 'namespace': Undefined, 'isSDO': FALSE, 'typeName': 'String', 'isArray': FALSE, 'isReadOnly': FALSE, 'isEnum': FALSE, 'description': 'Undefined' }, 'fClosedFlag': assoc{ 'isArray': FALSE, 'isSDO': FALSE, 'isReadOnly': FALSE, 'namespace': Undefined, 'isNillable': TRUE, 'typeName': 'Boolean', 'description': 'Undefined', 'isEnum': FALSE }, 'fSubject': assoc{ 'isSDO': FALSE, 'isNillable': TRUE, 'isReadOnly': FALSE, 'typeName': 'String', 'namespace': Undefined, 'description': 'Undefined', 'isArray': FALSE, 'isEnum': FALSE }, 'fKeywords': assoc{ 'isNillable': TRUE, 'isSDO': FALSE, 'isReadOnly': FALSE, 'namespace': Undefined, 'isArray': FALSE, 'description': 'Undefined', 'typeName': 'String', 'isEnum': FALSE }, 'fFileNumber': assoc{ 'description': 'Undefined', 'isArray': FALSE, 'isNillable': TRUE, 'isReadOnly': FALSE, 'namespace': Undefined, 'isSDO': FALSE, 'isEnum': FALSE, 'typeName': 'String' } }

end
