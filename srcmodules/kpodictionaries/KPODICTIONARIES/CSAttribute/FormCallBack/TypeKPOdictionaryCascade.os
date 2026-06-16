package KPODICTIONARIES::CSAttribute::FormCallback

public object TypeKPOdictionaryCascade inherits KPODICTIONARIES::CSAttribute::FormCallback::FormCallback
	
	override	boolean	enabled = true
	override	string	data_type = 'kpodictionarycascade'
	override	string	display_type = 'kpodictionarycascade'
	override	string	key = '601_type_kpodictionarycascade'
	
	override function Assoc Execute(ObjRef self)
		
		assoc	retVal = super.Execute(self)
		assoc	_definition = self.getDefinitions()
		dynamic currentNode = PAWDATTRIBUTES::CSAttribute::Attributes::Categories::Categories.currentNode
		assoc	_schema = $PAWDATTRIBUTES.CSUIUtils.fillExpandPrototype(self.getProgramSession(), retVal.schema, currentNode, _definition)
		_schema.DictionaryID = _definition.DictionaryID
		_schema.DictionaryTableName = _definition.DictionaryTableName
		_schema.CurrentPrimaryKey = _definition.CurrentPrimaryKey
		_schema.TableFieldName = _definition.TableFieldName
		_schema.AnotherAttrNum = _definition.AnotherAttrNum
		_schema.isVisibleAttribute = true
		_schema.isAvailableAttribute = true
		retVal.schema = _schema
		return retVal
	end
	
	override function Boolean Match(Assoc definitions)
		
		return (definitions.type == $PME_DocsCascadeDictionaryAttr)
	end
	
	function assoc getDefinitions()
		
		return this.definitions
	end
	
	override function Assoc GetDataMultiValue()
	
		Assoc	items
		
		if (this.definitions.multi_value)
			
			items.type = this.GetDataType()
			
			if (this.definitions.multi_value_length_fixed)
				
				items.minItems = this.definitions.multi_value_length_default
				items.maxItems = this.definitions.multi_value_length_max
				
			else
				
				//
				// Content Server has a default minimum number of rows to display, which is different
				// than the Alpaca validation which enforces the minimum number of rows.
				// The minimum number of rows should be set to 1 so that the first row cannot be removed,
				// to mimic Content Server behavior.
				//
				items.minItems = 1
				items.maxItems = this.definitions.multi_value_length_max
				items.defaultItems = this.definitions.multi_value_length_default
				
			end
			
		end
		
		items.DictionaryID = this.definitions.DictionaryID
		items.DictionaryTableName = this.definitions.DictionaryTableName
		items.CurrentPrimaryKey = this.definitions.CurrentPrimaryKey
		items.TableFieldName = this.definitions.TableFieldName
		items.AnotherAttrNum = this.definitions.AnotherAttrNum
		items.isVisibleAttribute = true
		items.isAvailableAttribute = true
		
		return items
	end
end