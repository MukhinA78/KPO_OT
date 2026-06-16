package REPORTS

public object ReportsWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'reports'
	override	String	fName = 'Reports'
	override	List	fOSpaces = { 'reports' }
	override	String	fSetUpQueryString = 'func=reports.configure&module=reports&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end