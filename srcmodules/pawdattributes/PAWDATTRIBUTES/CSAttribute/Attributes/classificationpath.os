package PAWDATTRIBUTES::CSAttribute::Attributes

public object classificationpath inherits CSNODE::Attributes::#'String'#
	
	override	Boolean	enabled = true
	override	Integer	type = 652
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
		prototype.AllowedAll = definition.AllowedAll
		prototype.type = $PAWDATTRIBUTES_StringClassificationPath
		
		return prototype
	end
end

