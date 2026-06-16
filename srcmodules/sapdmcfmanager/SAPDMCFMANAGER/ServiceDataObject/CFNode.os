package SAPDMCFMANAGER::ServiceDataObject

public object CFNode inherits SAPDMCFMANAGER::ServiceDataObject

	override	String	_SDOName = 'SAPDMClassificationManager.CFNode'
	public		String	fDescription
	override	Boolean	fEnabled = TRUE
	public		Integer	fId
	public		String	fManagementType
	public		List	fMultilinguals
	public		String	fName
	override	String	fNamespace = 'SAPDMClassificationManager'
	public		Integer	fParentId
	override	String	fSDODescription = 'SDO description is missing'
	public		Boolean	fSelectable = FALSE
	public		Integer	fSubtype
	override	Boolean	isAbstract = FALSE
	override	Boolean	isEnum = FALSE
	override	Assoc	properties = assoc{ 'fMultilinguals': assoc{ 'isArray': TRUE, 'isReadOnly': FALSE, 'typeName': 'CFMultilingual', 'namespace': 'SAPDMClassificationManager', 'isNillable': FALSE, 'description': 'Undefined', 'isSDO': TRUE, 'isEnum': FALSE }, 'fDescription': assoc{ 'isArray': FALSE, 'typeName': 'String', 'isNillable': TRUE, 'description': 'Undefined', 'namespace': Undefined, 'isReadOnly': FALSE, 'isSDO': FALSE, 'isEnum': FALSE }, 'fSubtype': assoc{ 'namespace': Undefined, 'isArray': FALSE, 'isSDO': FALSE, 'isReadOnly': FALSE, 'isNillable': FALSE, 'description': 'Undefined', 'typeName': 'Integer', 'isEnum': FALSE }, 'fName': assoc{ 'namespace': Undefined, 'isSDO': FALSE, 'isEnum': FALSE, 'typeName': 'String', 'isReadOnly': FALSE, 'isArray': FALSE, 'description': 'Undefined', 'isNillable': FALSE }, 'fParentId': assoc{ 'isNillable': TRUE, 'namespace': Undefined, 'isArray': FALSE, 'typeName': 'Integer', 'isEnum': FALSE, 'isSDO': FALSE, 'isReadOnly': FALSE, 'description': 'Undefined' }, 'fManagementType': assoc{ 'isSDO': FALSE, 'isEnum': FALSE, 'namespace': Undefined, 'typeName': 'String', 'description': 'Undefined', 'isReadOnly': FALSE, 'isArray': FALSE, 'isNillable': TRUE }, 'fId': assoc{ 'isReadOnly': FALSE, 'description': 'Undefined', 'typeName': 'Integer', 'isEnum': FALSE, 'isArray': FALSE, 'namespace': Undefined, 'isNillable': FALSE, 'isSDO': FALSE }, 'fSelectable': assoc{ 'namespace': Undefined, 'isEnum': FALSE, 'isSDO': FALSE, 'typeName': 'Boolean', 'isArray': FALSE, 'description': 'Undefined', 'isReadOnly': FALSE, 'isNillable': TRUE } }

end
