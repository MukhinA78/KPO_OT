package KPONOTIFICATIONS

public object KPONOTIFICATIONSWebModule inherits WEBDSP::WebModule
	
	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kponotifications'
	override	String	fName = 'KPO notifications'
	override	List	fOSpaces = { 'kponotifications' }
	override	String	fSetUpQueryString = 'func=kponotifications.configure&module=kponotifications&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'webadmin', 16, 2 },
		{ 'webnode', 16, 2 },
		{ 'webnotify', 16, 2 },
		{ 'sscommon',21,4 },
		{ 'pawdattributes', 21, 4 },
		{ 'kpodictionaries', 21, 4 } }
	
end
