package KPOINTEGRATIONS

public object KPOINTEGRATIONSWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpointegrations'
	override	String	fName = 'KPOINTEGRATIONS'
	override	List	fOSpaces = { 'kpointegrations' }
	override	String	fSetUpQueryString = 'func=kpointegrations.configure&module=kpointegrations&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
		override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon', 21, 4 },
		{ 'kponotifications', 21, 4}}

end
