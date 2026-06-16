package PAWDATTRIBUTES::CSAttribute::Attributes

public object stringpopup inherits CSNODE::Attributes::#'String'#
	
	override	Boolean	enabled = true
	override	Integer	type = 616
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
		prototype.type = $PAWDATTRIBUTES_String_PopUp_Attr
		prototype.valid_values = definition.ValidValues
		
		return prototype
	end
end

