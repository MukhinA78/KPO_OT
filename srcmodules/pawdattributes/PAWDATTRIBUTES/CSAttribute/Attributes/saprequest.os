package PAWDATTRIBUTES::CSAttribute::Attributes

public object saprequest inherits CSNODE::Attributes::#'String'#
	
	override	Boolean	enabled = true
	override	Integer	type = 660
	/**
	* This method will convert an llAttribute definition into a csNode prototype.
	*
	* @param {ObjRef} self
	* @param {String} keyPrefix			category ID (eg. "3000") or set prefix (eg. "3000_2")
	* @param {Assoc} definition			attrData definition
	*	
	* @return {Assoc}
	*/
	override function Assoc GetPrototype(
		ObjRef		self,
		String		keyPrefix,
		Assoc		definition)
		
		Assoc		prototype = super.GetPrototype(self, keyPrefix, definition)
		
		prototype = $PAWDATTRIBUTES.CSUIUtils.expandPrototype(prototype, definition)
		
		prototype.SAPSystemID = definition.SAPSystemID
		prototype.DelimiterDigits = definition.DelimiterDigits
		prototype.DelimiterDecimal = definition.DelimiterDecimal
		prototype.RFCName = definition.RFCName
		prototype.RFCOutputData = definition.RFCOutputData
		prototype.RFCInputParam = definition.RFCInputParam
		prototype.CacheEnabled = definition.CacheEnabled
		prototype.PassingData = definition.PassingData
		prototype.RFCInputAttributeValue = definition.RFCInputAttributeValue
		prototype.RFCInputCategoryValue = definition.RFCInputCategoryValue
		prototype.CachePrefix = definition.CachePrefix
		prototype.type = $PAWDATTRIBUTES_String_SAP_Request_Attr
		
		return prototype
	end
end

