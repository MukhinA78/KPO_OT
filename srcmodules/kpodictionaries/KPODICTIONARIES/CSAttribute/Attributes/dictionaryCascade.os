package KPODICTIONARIES::CSAttribute::Attributes

public object dictionaryCascade inherits CSNODE::Attributes::#'Integer'#
	
	override	Boolean	enabled = true
	override	Integer	type = 601
	/**
	* This method will convert an llAttribute definition into a csNode prototype.
	*
	* @param {ObjRef} self
	* @param {String} keyPrefix			category ID (eg. "3000") or set prefix (eg. "3000_2")
	* @param {Assoc} definition			attrData definition
	*	
	* @return {Assoc}
	*/
	override function Assoc GetPrototype(ObjRef self, String keyPrefix, Assoc definition)
		
		Assoc		prototype = super.GetPrototype(self, keyPrefix, definition)
		
		prototype = $PAWDATTRIBUTES.CSUIUtils.expandPrototype(prototype, definition)
		
		prototype.DictionaryID = definition.DictionaryID
		prototype.DictionaryTableName = definition.DictionaryTableName
		prototype.CurrentPrimaryKey = definition.CurrentPrimaryKey
		prototype.DictionaryDisplayFieldName = definition.DictionaryDisplayFieldName
		prototype.TableFieldName = definition.TableFieldName
		prototype.AnotherAttrNum = definition.AnotherAttrNum
		prototype.isVisibleAttribute = true
		prototype.isAvailableAttribute = true
		
		prototype.type = $PME_DocsCascadeDictionaryAttr
		return prototype
	end
end