package KPOMARKETING

public Object KPOMarketingWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpomarketing'
	override	String	fName = 'KPO Marketing'
	override	List	fOSpaces = { 'kpomarketing' }
	override	String	fSetUpQueryString = 'func=kpomarketing.configure&module=kpomarketing&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
end