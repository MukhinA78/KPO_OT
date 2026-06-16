package KPODICTIONARIES::Metadata::FacetMetadataType

public object CascadeDictionatyAttrFacetMetadataType inherits LLIAPI::MetadataType::FacetMetadataType
	
	override	Integer	fDataType = IntegerType
	override	Boolean	fEnabled = True 
	override	Integer	fType = 601
	
	override function Assoc GetDisplayValue(Object prgCtx, Assoc facet, Dynamic value)
		
		String displayValue
		
		if (Type(value) == IntegerType)
			
			displayValue = Str.ValueToString(value)
		else
			
			displayValue = value
		end
		
		return Assoc{"OK":true, "ErrMsg":"", "DisplayValue":displayValue}
	end
end