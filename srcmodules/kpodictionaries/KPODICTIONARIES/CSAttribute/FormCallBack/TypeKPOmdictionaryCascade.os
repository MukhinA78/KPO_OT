package KPODICTIONARIES::CSAttribute::FormCallback

public object TypeKPOmdictionaryCascade inherits KPODICTIONARIES::CSAttribute::FormCallback::FormCallback
	
	override	boolean	enabled = true
	override	string	data_type = 'kpomdictionarycascade'
	override	string	display_type = 'kpomdictionarycascade'
	override	string	key = '621_type_kpomdictionarycascade'
	
	/**
	* This method will return the Alpaca data for the current object.
	*
	*	NOTE:	This method should not be overwritten, in case additional "base" fields need to be returned later.
	*			Use "super" to add additional data.
	*
	* @param {ObjRef} self
	*
	* @return {Assoc}
	* @returnFeature {Assoc} data
	* @returnFeature {Assoc} display
	* @returnFeature {Assoc} schema
	*/
	override function Assoc Execute(ObjRef self)
		
		assoc	retVal = super.Execute(self)
		assoc	_definition = self.getDefinitions() 
		dynamic currentNode = PAWDATTRIBUTES::CSAttribute::Attributes::Categories::Categories.currentNode
		assoc	_schema = $PAWDATTRIBUTES.CSUIUtils.fillExpandPrototype(self.getProgramSession(), retVal.schema, currentNode, _definition)
		_schema.DictionaryID = _definition.DictionaryID
		_schema.DictionaryTableName = _definition.DictionaryTableName
		_schema.CurrentPrimaryKey = _definition.CurrentPrimaryKey
		_schema.TableFieldName = _definition.TableFieldName
		_schema.isVisibleAttribute = true
		_schema.isAvailableAttribute = true
		retVal.schema = _schema
		
		return retVal
	end
	
	/**
	* This method will return a Boolean indicating if the definitions match the current rule.
	*
	* @param {Assoc} definitions
	*
	* @return {Boolean}
	*/
	
	override function Boolean Match(Assoc definitions)
		
		return (definitions.type == $PME_DocsDictionaryMCascadeAttr)
	end
	
	override function Assoc GetDataMultiValue()
		
		Assoc		items
		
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
		items.isVisibleAttribute = true
      	items.isAvailableAttribute = true
		
		return items
	end
	
	function assoc getDefinitions()
		
		return this.definitions
	end
end