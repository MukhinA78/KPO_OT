package KPODICTIONARIES::CSAttribute::Attributes::Forms

public object forms inherits PAWDATTRIBUTES::CSAttribute::Attributes::Forms::forms
	
	override	Boolean	fEnabled = true
	Integer fType = -1000
	Integer fDataType = -1000
	
	function Assoc GetDisplayValue(Object prgCtx, Dynamic rec)
		
		return Assoc{
					'ok': true,
					'errMsg': "",
					'apiError': "",
					'columnsInfo': "",
					'DisplayValue': ""}
	end
end