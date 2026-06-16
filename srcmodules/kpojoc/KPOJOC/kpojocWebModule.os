package KPOJOC

public object kpojocWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpojoc'
	override	String	fName = 'KPO JOC Secretariat'
	override	List	fOSpaces = { 'kpojoc' }
	override	String	fSetUpQueryString = 'func=kpojoc.configure&module=kpojoc&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon', 21 ,4 },
		{'kpowfextention', 21, 4 }, 
		{'kpocustrt', 21, 4 }}

end
