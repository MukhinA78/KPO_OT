package PAWDATTRIBUTES::CSAttribute::Attributes

public object #'sqlpopup'# inherits CSNODE::Attributes::#'String'#
	
	override	Boolean	enabled = true
	override	Integer	type = 631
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
		Assoc		definition )
		 
		Assoc		prototype = super.GetPrototype(self, keyPrefix, definition)
		
		prototype = $PAWDATTRIBUTES.CSUIUtils.expandPrototype(prototype, definition)
		prototype.Query = definition.Query
		prototype.type = $PAWDATTRIBUTES_String_PopUp_Select_Attr
		
		return prototype
	end
end

