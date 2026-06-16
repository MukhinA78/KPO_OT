package PMEDOCSNOTIFICATIONS

public object pmedocsnotificationsWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'pmedocsnotifications'
	override	String	fName = 'pmedocsnotifications'
	override	List	fOSpaces = { 'pmedocsnotifications' }
	override	String	fSetUpQueryString = 'func=pmedocsnotifications.configure&module=pmedocsnotifications&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end
