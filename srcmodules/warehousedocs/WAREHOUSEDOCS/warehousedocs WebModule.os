package WAREHOUSEDOCS

public object #'warehousedocs WebModule'# inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'warehousedocs'
	override	String	fName = 'Warehouse Docs'
	override	List	fOSpaces = { 'warehousedocs' }
	override	String	fSetUpQueryString = 'func=warehousedocs.configure&module=warehousedocs&nextUrl=%1'
	public		Boolean	fSettingsInheritFromLL = TRUE
	public		String	fSettingsPrefix
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}
	
end
