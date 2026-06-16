package PAWDATTRIBUTES::CSAttribute::Attributes

public object documentlinkinteger inherits CSNODE::Attributes::#'Integer'#
	
	override	Boolean	enabled = true
	override	Integer	type = 641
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
		prototype.attrsForDisplayed = definition.attrsForDisplayed
		prototype.attrsForSearch = definition.attrsForSearch
		prototype.withVersions = definition.withVersions
		prototype.makeCrossLink = definition.makeCrossLink
		prototype.parentClassifications = definition.parentClassifications
		prototype.type = $PAWDATTRIBUTES_DocumentLink_Integer_Attr
		
		return prototype
	end
end
