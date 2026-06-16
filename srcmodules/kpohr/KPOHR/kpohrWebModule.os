package KPOHR

public object kpohrWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpohr'
	override	String	fName = 'KPO Human Resource'
	override	List	fOSpaces = { 'kpohr' }
	override	String	fSetUpQueryString = 'func=kpohr.configure&module=kpohr&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon', 21 ,4 }}

end
