package SSCOMMON

public object SSCommonWebModule inherits WEBDSP::WebModule
	
	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'sscommon'
	override	String	fName = 'SSCommon'
	override	List	fOSpaces = { 'sscommon' }
	override	String	fSetUpQueryString = 'func=sscommon.configure&module=sscommon&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	
end
