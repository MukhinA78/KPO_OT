package PAWDATTRIBUTES::CSAttribute::FormCallback

public object TypePAWDStringPopUp inherits PAWDATTRIBUTES::CSAttribute::FormCallback::FormCallback
	
	override	boolean	enabled = true
	override	string	data_type = 'string'
	override	string	display_type = 'pawdstringpopup'
	override	string	key = '616_type_pawdstringpopup'
	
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
		
		Assoc		retVal, schema, display
		Integer		i
		
		List		validValues = self.GetValidValues(),
					validValuesName = self.GetValidValuesName()
		
		retVal = super.Execute(self)
		//
		// Get the correct insertion point for "schema" and "display" depeding on if it is a multi-value attribute or not.
		//	
		schema = IsFeature(retVal.schema, "items") ? retVal.schema.items : retVal.schema
		display = IsFeature(retVal.display, "fields") ? retVal.display.fields.item : retVal.display
		
		if (Length(validValues) > 0)
			schema.enum = validValues	
		end
		
		if (Length(validValuesName) > 0)
			display.optionLabels = validValuesName
		end
		
		//
		// Alpaca seems to want an empty String for Undefined values (null doesn't appear to work).
		// For non-String values, "" appears to work fine (perhaps at this point, Alpaca treats everything as a String).
		//
		for i = 1 to Length(retVal.data)
			if (IsUndefined(retVal.data[i]))
				retVal.data[i] = ""
			end
		end
		
		assoc	_definition = self.getDefinitions() 
		dynamic currentNode = PAWDATTRIBUTES::CSAttribute::Attributes::Categories::Categories.currentNode
		assoc	_schema = $PAWDATTRIBUTES.CSUIUtils.fillExpandPrototype(self.getProgramSession(), retVal.schema, currentNode, _definition)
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
		
		return (definitions.type == $PAWDATTRIBUTES_String_PopUp_Attr)
	end
	
	function assoc getDefinitions()
		
		return this.definitions
	end
	
	/**
	* This method will return the data type.
	*
	* @return {String}
	*/
	override function String GetDataType()
	
		String		dataType
		switch (this.definitions.type)
			
			case BooleanType
				dataType = "boolean"
			end
			case DateType
				dataType = "string"
			end
			case IntegerType
				dataType = "integer"
			end
			case RealType
				dataType = "number"
			end
			case StringType
				dataType = "string"
			end
			case File.FileType
				dataType = "string"
			end
			case -18 // $AttrTypeSet
				dataType = "object"
			end
		end
		
		return dataType
	end
	
	/**
	* This method will return the display type.
	*
	* @return {String}
	*/
	override function String GetDisplayType()
	
		String		displayType	
		if (this.definitions.multi_value)
			//
			// Alpaca seems to have a bug with arrays of radio buttons, elements after the first
			// one seem linked together.  Render a drop-down box for the time being.
			//
			displayType = "pawdstringpopup"
		else
			if (Length(this.definitions.valid_values) <= 3)
				
				displayType = "radio"
			else
				
				displayType = "pawdstringpopup"
			end
		end
		
		return displayType
	end
	
	/**
	* This method will return the valid values.
	*
	* @return {List}
	*/
	function List GetValidValues()
		
		return this.definitions.valid_values
	end
	
	/**
	* This method will return the valid values display names.
	*
	* @return {List}
	*/
	function List GetValidValuesName()
		
		return this.definitions.valid_values_name
	end
	
	/**
	* This method will return the multi-value schema.
	*
	* @return {Assoc}
	*/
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
		
		dynamic currentNode = PAWDATTRIBUTES::CSAttribute::Attributes::Categories::Categories.currentNode
		items = $PAWDATTRIBUTES.CSUIUtils.fillExpandPrototype(.getProgramSession(), items, currentNode, items)
		
		return items
	end
end