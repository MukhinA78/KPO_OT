package KPOEXCELUTILS

public object kpoexcelutilsWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpoexcelutils'
	override	String	fName = 'kpoexcelutils'
	override	List	fOSpaces = { 'kpoexcelutils' }
	override	String	fSetUpQueryString = 'func=kpoexcelutils.configure&module=kpoexcelutils&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end
