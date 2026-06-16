package PAWDATTRIBUTES::CSAttribute::FormCallback

public object TypePAWDSapRequestString inherits PAWDATTRIBUTES::CSAttribute::FormCallback::FormCallback
	
	override	boolean	enabled = true
	override	string	data_type = 'string'
	override	string	display_type = 'pawdsaprequest'
	override	string	key = '660_type_pawdsaprequest'
	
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
		
		assoc		retVal = super.Execute(self)
		assoc	_definition = self.getDefinitions() 
		dynamic currentNode = PAWDATTRIBUTES::CSAttribute::Attributes::Categories::Categories.currentNode
		assoc	_schema = $PAWDATTRIBUTES.CSUIUtils.fillExpandPrototype(self.getProgramSession(), retVal.schema, currentNode, _definition)
		
		_schema.SAPSystemID = _definition.SAPSystemID
		_schema.DelimiterDigits = _definition.DelimiterDigits
		_schema.DelimiterDecimal = _definition.DelimiterDecimal
		_schema.RFCName = _definition.RFCName
		_schema.RFCOutputParam = _definition.RFCOutputParam
		_schema.RFCInputParam = _definition.RFCInputParam
		_schema.CacheEnabled = _definition.CacheEnabled
		_schema.PassingData = _definition.PassingData
		_schema.RFCInputAttributeValue = _definition.RFCInputAttributeValue
		_schema.RFCInputCategoryValue = _definition.RFCInputCategoryValue
		_schema.CachePrefix = _definition.CachePrefix
		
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
		
		return (definitions.type == $PAWDATTRIBUTES_String_SAP_Request_Attr)
	end
	
	function assoc getDefinitions()
		
		return this.definitions
	end
	
	/**
	* This method will return the multi-value display.
	*
	* @return {Assoc}
	*/
	override function Assoc GetDisplayMultiValue()
		
		Assoc		items
		if (this.definitions.multi_value)
			
			items.showMoveDownItemButton = FALSE
			items.showMoveUpItemButton = FALSE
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
		items.CacheEnabled = _definition.CacheEnabled
		items.PassingData = _definition.PassingData
		items.RFCInputAttributeValue = _definition.RFCInputAttributeValue
		items.RFCInputCategoryValue = _definition.RFCInputCategoryValue
		items.CachePrefix = _definition.CachePrefix
		
		return items
	end
end
