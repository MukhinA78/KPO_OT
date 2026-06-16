package SAPDMCFMANAGER::ServiceDataObject

public object CFMultilingual inherits SAPDMCFMANAGER::ServiceDataObject

	override	String	_SDOName = 'SAPDMClassificationManager.CFMultilingual'
	public		String	fDescription
	override	Boolean	fEnabled = TRUE
	public		String	fLanguage
	public		String	fName
	override	String	fNamespace = 'SAPDMClassificationManager'
	override	String	fSDODescription = 'SDO description is missing'
	override	Boolean	isAbstract = FALSE
	override	Boolean	isEnum = FALSE
	override	Assoc	properties = assoc{ 'fName': assoc{ 'isSDO': FALSE, 'typeName': 'String', 'isEnum': FALSE, 'namespace': Undefined, 'isReadOnly': FALSE, 'description': 'Undefined', 'isNillable': TRUE, 'isArray': FALSE }, 'fDescription': assoc{ 'isArray': FALSE, 'isNillable': TRUE, 'typeName': 'String', 'isReadOnly': FALSE, 'isEnum': FALSE, 'description': 'Undefined', 'isSDO': FALSE, 'namespace': Undefined }, 'fLanguage': assoc{ 'typeName': 'String', 'isReadOnly': FALSE, 'isEnum': FALSE, 'isArray': FALSE, 'description': 'Undefined', 'namespace': Undefined, 'isSDO': FALSE, 'isNillable': FALSE } }

end
