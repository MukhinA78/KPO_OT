package KPOCUSTRT

public object #'KPOCustRT WebModule'# inherits WEBDSP::WebModule

	override	Boolean	f64BitIntegerSupport = TRUE
	override	List	fDependencies = { { 'kernel', 16, 2 }, { 'webadmin', 16, 2 }, { 'webnode', 16, 2 } }
	override	Boolean	fEnabled = TRUE
	override	List	fFilesToCopy = { { '%3support%1', '%4%5%1' }, { '%3help%1', '%4help%1%5%1' }, { '%3scripts%1', '%2..%1scripts%1' } }
	override	String	fModuleName = 'kpocustrt'
	override	String	fName = 'KPO Customizations Run Time Environment'
	override	List	fOSpaces = { 'kpocustrt' }
	override	String	fPathPrefix = 'C:\OPENTEXT\module\kpocustrt_21_4_0\'
	override	String	fSetUpQueryString = 'func=KPOCustRT.KPOCustRTconfigure&module=KPOCustRT&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }

end
