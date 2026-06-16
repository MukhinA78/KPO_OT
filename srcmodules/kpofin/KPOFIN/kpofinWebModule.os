package KPOFIN

public object kpofinWebModule inherits WEBDSP::WebModule
	
	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpofin'
	override	String	fName = 'KPO Finance'
	override	List	fOSpaces = { 'kpofin' }
	override	String	fSetUpQueryString = 'func=kpofin.configure&module=kpofin&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}
	override	List	fFilesToCopy = { { '%3support%1', '%4%5%1' }, { '%3help%1', '%4help%1' }, { '%3adminhelp%1', '%4adminhelp%1' }, { '%3documentation%1', '%6%5%1' } }
end
