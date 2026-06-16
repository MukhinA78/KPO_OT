package PAWDATTRIBUTES::CSAttribute::FormCallback

public object TypePAWDSapSelectRequestString inherits PAWDATTRIBUTES::CSAttribute::FormCallback::FormCallback
	
	override	boolean	enabled = true
	override	string	data_type = 'string'
	override	string	display_type = 'pawdsapselectrequest'
	override	string	key = '680_type_pawdsapselectrequest'
	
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
		
		_schema.SAPSystemID = _definition.SAPSystemID
		_schema.DelimiterDigits = _definition.DelimiterDigits
		_schema.DelimiterDecimal = _definition.DelimiterDecimal
		_schema.RFCName = _definition.RFCName
		_schema.RFCOutputParam = _definition.RFCOutputParam
		_schema.RFCInputParam = _definition.RFCInputParam
		_schema.RFCInputAttributeValue = _definition.RFCInputAttributeValue
		_schema.RFCInputCategoryValue = _definition.RFCInputCategoryValue
		
		_schema.DataMapping = _definition.DataMapping
		_schema.locationCurrentObj = _definition.locationCurrentObj
		_schema.locationCurrentBWS = _definition.locationCurrentBWS
		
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
		
		return (definitions.type == $PAWDATTRIBUTES_String_SAP_Manual_Select_Attr)
	end
	
	function assoc getDefinitions()
		
		return this.definitions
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
		
		assoc	_definition = this.getDefinitions()
		dynamic currentNode = PAWDATTRIBUTES::CSAttribute::Attributes::Categories::Categories.currentNode
		items = $PAWDATTRIBUTES.CSUIUtils.fillExpandPrototype(.getProgramSession(), items, currentNode, items)
		items.SAPSystemID = _definition.SAPSystemID
		items.DelimiterDigits = _definition.DelimiterDigits
		items.DelimiterDecimal = _definition.DelimiterDecimal
		items.RFCName = _definition.RFCName
		items.RFCOutputParam = _definition.RFCOutputParam
		items.RFCInputParam = _definition.RFCInputParam
		items.RFCInputAttributeValue = _definition.RFCInputAttributeValue
		items.RFCInputCategoryValue = _definition.RFCInputCategoryValue
		
		items.DataMapping = _definition.DataMapping
		items.locationCurrentObj = _definition.locationCurrentObj
		items.locationCurrentBWS = _definition.locationCurrentBWS
		return items
	end
end

