package KPORECIPIENTSEXTENSION

public object KPORecipientsExtensionWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kporecipientsextension'
	override	String	fName = 'KPO Recipients Extension'
	override	List	fOSpaces = { 'kporecipientsextension' }
	override	String	fSetUpQueryString = 'func=kporecipientsextension.configure&module=kporecipientsextension&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end
