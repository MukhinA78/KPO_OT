package PAWDATTRIBUTES::CSAttribute::Attributes

public object usergroup inherits CSNODE::Attributes::#'Integer'#
	
	override	Boolean	enabled = true
	override	Integer	type = 615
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
		//Object		prgCtx = definition.prgCtx
		
		prototype = $PAWDATTRIBUTES.CSUIUtils.expandPrototype(prototype, definition)
		prototype.SelectGroup = definition.SelectGroup
		prototype.type = $PAWDATTRIBUTES_User_Attr
		
		return prototype
	end
end

