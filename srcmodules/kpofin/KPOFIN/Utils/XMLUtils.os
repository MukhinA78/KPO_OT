package KPOFIN::Utils

public object XMLUtils inherits KPOFIN::KpofinRoot
	
	public function dynamic getDictValueByColumnValue( object prgCtx, integer dictID, integer dictFieldID, dynamic value )
		
		assoc head = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData( prgCtx, dictID )
		if( !head.ok )
			return undefined
		end
		
		assoc _fields = $KPODICTIONARIES.Utils.GetDictionaryFields( prgCtx, dictID )
		if( !_fields.ok )
			return undefined
		end
		string _tName = head.DictHeader.('_en_US').TableName
		string _tPk = head.DictHeader.('_en_US').pK
		integer i
		dynamic field
		for( i = 1; i <= Length( _fields.value ); i+=1 )
			if( _fields.value[ i ].ID == dictFieldID )
				field = _fields.value[ i ]
				break
			end
		end
		if( field == "" )
			return undefined
		end
		string sqlStr
		switch ( field.InternalDataType )
			case 'String'
				sqlStr = str.format( " select [%1] from [%2] where [%3]=N'%4' and [showInAttr] = 1", _tPk, _tName, field.InternalAttrName, value )
			end
			case 'Integer'
				sqlStr = str.format( " select [%1] from [%2] where [%3]=%4 [showInAttr] = 1", _tPk, _tName, field.InternalAttrName, value )
			end
		end
		
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		
		if( !res.ok || length( res.data ) <= 0 )
			return undefined
		end
		integer val = res.data[1].( _tPk )
		return val
	end
	
	public function integer getInvoiceType( assoc settings, assoc xml )
		assoc firstProduct
		
		firstProduct = xml.productSet.products[1]
		string tag = settings.XMLTagForInvoiceType
		dynamic tagValue = firstProduct.( tag )
		tagValue = ( type( tagValue ) == StringType ) ? str.StringToInteger( tagValue ) : tagValue
		if( tagValue > 0 && tagValue < 6 )
			return settings.InvoicesTypeMaterialValue
		end
		return settings.InvoicesTypeServiceValue
	end
	
	public function assoc getDataForAttributeByXML( assoc settings, assoc xml, integer attributeID, integer settingsSection = 0 )
		
		if( settingsSection == 0 && ( !IsFeature( settings, 'mapRows' ) || length( settings.mapRows ) == 0 ))
			return assoc{ "ok" : false, "errMsg" : "Incorrect settings. Accordance for Company name attribute wasn't found." }
		end
		
		if( settingsSection == 1 && ( !IsFeature( settings, 'AoAMapRows' ) || length( settings.AoAMapRows ) == 0 ))
			return assoc{ "ok" : false, "errMsg" : "Incorrect settings. Accordance for Company name attribute wasn't found." }
		end
		
		//! 
		
		list map = settings.mapRows
		if (settingsSection == 1)
			map = settings.AoAMapRows
		end
		 
		list rulesForCNAttr
		integer i, j
		for( i = 1; i<=length( map ); i+=1 )
			dynamic item = map[ i ]
			if( item.AttrID == attributeID )
				rulesForCNAttr = list.setAdd( rulesForCNAttr, item )
			end
		end
		
		if( length( rulesForCNAttr ) == 0 ) 
			return assoc{ "ok" : false, "errMsg" : "Incorrect settings. Accordance for Company name attribute wasn't found." }
		end
		
		rulesForCNAttr = .sortListByKey( rulesForCNAttr, "Priority" )
		list returnValue = {}
		for( i = 1; i<=length( rulesForCNAttr ); i+=1 )
			
			dynamic ruleItem = rulesForCNAttr[ i ]
			
			string	xmlTag = ( ruleItem.TagName ) ? ruleItem.TagName : undefined,
					xmlTag2 = ( ruleItem.TagName2 ) ? ruleItem.TagName2 : undefined,
					xmlValueTag = ( ruleItem.ValueTagName ) ? ruleItem.ValueTagName : undefined,
					xmlAlternativeTag = ( ruleItem.AlternativeValueTagName ) ? ruleItem.AlternativeValueTagName : undefined
					
			integer xmlDictID = ( ruleItem.DictID ) ? ruleItem.DictID : undefined,
					xmlDictFieldID = ( ruleItem.DictFieldID ) ? ruleItem.DictFieldID : undefined,
					attrType = ( ruleItem.AttrType ) ? ruleItem.AttrType : undefined
			
			if( xmlTag == undefined || !isFeature( xml, xmlTag ) )
				continue
			end
			// 1. Only main XML tag
			if( xmlTag2 == undefined && xmlValueTag == undefined && xmlAlternativeTag == undefined )
				
				if( xml.( xmlTag ) )
					
					returnValue = { xml.( xmlTag ) }
					if( attrType == 630 )
						if( xml.( xmlTag ) )
							returnValue = { Date.StringToDate( xml.( xmlTag ), "%d.%m.%Y" ) }
						end
					end
					
					break
				else
					continue
				end
			end
			// 2. Only main XML and Value tags
			if( xmlTag2 == undefined && xmlValueTag && xmlAlternativeTag == undefined )
				if( isFeature( xml, xmlTag ) && isFeature( xml.( xmlTag ), xmlValueTag ) )
					returnValue = { xml.( xmlTag ).( xmlValueTag ) }
					break
				else
					continue
				end
			end
			
			// 3. Only main XML and XML2 and Value tags
			object prgCtx = $SSCommon.Utils.getAdminPrgCtx()
			if( xmlTag2 && xmlValueTag && xmlAlternativeTag == undefined )
				if( isFeature( xml, xmlTag ) &&
					isFeature( xml.( xmlTag ), xmlTag2 ) &&
					isDefined( xml.( xmlTag ).( xmlTag2 ) ) )
					
					list keys = Assoc.Keys( xml.( xmlTag ) )
					dynamic v
					returnValue = {}
					for( j = 1; j<=length( keys ); j+=1 )
						
						v = xml.( xmlTag ).( keys[ j ] ).( xmlValueTag )
						if( xmlDictID && xmlDictFieldID )
							v = $KPOFIN.XMLUtils.getDictValueByColumnValue( prgCtx, xmlDictID, xmlDictFieldID, v )
						end
						
						returnValue = { @returnValue, v }
					end
					break
				else
					continue
				end
			end
		end
		return assoc{ "ok" : true, "data" : returnValue }
	end
	
	function list sortListByKey( list data, string key )
		integer i = 1
		recarray recIndexes = RecArray.Create( { "key", "data" } )
		for( i = 1; i<=length( data ); i+=1 )
			RecArray.AddRecord( recIndexes, { data[i].( key ), data[ i ] } )
		end
		recIndexes = RecArray.Sort( recIndexes, "key" )
		list res
		for( i = 1; i<=length( recIndexes ); i+=1 )
			
			res = list.setAdd( res, recIndexes[i].data )
		end
		
		return res
	end
	
	public function Assoc ParseXMLFile( Object prgCtx, String xmlFileName )
		
		Assoc result
		result.ok = True
		result.errMsg = ""
		
		Assoc data = .ReadXML( xmlFileName )
		
		if IsUndefined( data ) || (Type(data) != Assoc.AssocType) || Length(data) == 0
			result.ok = False
			result.errMsg = "Error reading undefined data of xml file " + xmlFileName
			return result
		end
		
		result.data = data
		return result
	end
	
	public function Assoc ParseXMLString( Object prgCtx, String xmlString )
		
		Assoc result
		result.ok = True
		result.errMsg = ""
		
		Assoc data = .ReadXML( xmlString, true )
		
		if IsUndefined( data ) || (Type(data) != Assoc.AssocType) || Length(data) == 0
			result.ok = False
			result.errMsg = "Error reading undefined data of xml string " + ( Length( xmlString ) > 50 ? ( xmlString[:50] + "..." ) : xmlString )
			return result
		end
		
		result.data = data
		
		return result
	end
	
	public function Assoc ReadXML( String fileName, boolean fromString = false )
		
		Assoc xmlData
		
		SAXParser 	parser = SAXParser.New()
		
		Object sax = $Xml.Import.New()
		parser.SetCharactersHandler( sax, sax.Characters )
		parser.SetEndDocumentHandler( sax, sax.EndDocument )
		parser.SetEndElementHandler( sax, sax.EndElement )
		parser.SetIgnorableWhitespaceHandler( sax, sax.IgnorableWhitespace )
		parser.SetProcessingInstructionHandler( sax, sax.ProcessingInstruction )
		parser.SetResetDocumentHandler( sax, sax.ResetDocument )
		parser.SetStartDocumentHandler( sax, sax.StartDocument )
		parser.SetStartElementHandler( sax, sax.StartElement )
		
		// setup customizations
		parser.SetDoValidation( false )
		parser.SetDoNamespaces( false )
		parser.SetExitOnFirstFatalError( false )
		Dynamic parsed 
		
		if fromString
			parsed = parser.ParseString( fileName )
		else
			parsed = parser.Parse( fileName )
		end
		if( parsed )
			
		end
		Dynamic	root = sax.fNodeStack.Top()
		
		Assoc	tempData
		
		tempData = .XMLToAssoc( root, tempData, 1 )
		
		xmlData = tempData
		
		return xmlData
	end
	
	public function Dynamic XMLToAssoc( Object genericNode, Dynamic metaData, Integer i )
		
		Assoc		childDefinition
		Assoc		nodeDefinition
		
		Dynamic		childMetaData
		
		List		children
		Object		child
		
		if ( IsDefined( genericNode ) )
			
			nodeDefinition = .DetermineNode( genericNode )
			
			if ( nodeDefinition.fSimpleType )
				
				.AddValueToMetaData( metaData, nodeDefinition)
				
			else
				
				if nodeDefinition.TypeStr == "DocName"
					
					nodeDefinition.TypeStr = "String"
					nodeDefinition.Name = "DocName"
					.AddValueToMetaData( metaData, nodeDefinition)
					
					nodeDefinition.TypeStr = "String"
					nodeDefinition.Value = nodeDefinition.ValueStr
					nodeDefinition.Name = "DocType"
					.AddValueToMetaData( metaData, nodeDefinition)
					
					nodeDefinition.TypeStr = "Assoc"
					
				end
				
				children = genericNode.GetChildren( )
				
				if ( IsDefined( children ) )
					
					for child in children
						
						childDefinition = .DetermineNode( child )
						childMetaData = .CreateMetaData( childDefinition.TypeStr )
						
						if ( childDefinition.TypeStr == 'String' )
						
							MetaData.(childDefinition.Name) = childDefinition.ValueStr
						elseif ( type( metaData ) == ListType )
							childMetaData = XMLToAssoc( child, childMetaData, i )
							metaData = .AddDataToMetaData( metaData, childMetaData, childDefinition.Name, i)
							i += 1
						else
							
							childMetaData = XMLToAssoc( child, childMetaData, i )
							metaData = .AddDataToMetaData( metaData, childMetaData, childDefinition.Name, i)
							i += 1
						end	
						
					end
				end
			end
		end
		
		return metaData
	end
	
	public function Assoc DetermineNode( Object node )
		
		Assoc nodeParam
		//Assoc nodeAttr
		
		nodeParam.Name			= node.fName
		nodeParam.TypeStr		= ""
		nodeParam.ValueStr		= ""
		nodeParam.Value			= Undefined
		nodeParam.fSimpleType	= False
		
		//nodeAttr = node.GetAttributesValues()
		
		String tmpValue = ""
		
		if Type(node.fValue) == StringType && Str.Trim(node.fValue)
			tmpValue = Str.Trim(node.fValue)
		end
		/*
		if IsDefined(nodeAttr) && length(nodeAttr)>0
			if IsFeature(nodeAttr, 'type')
				nodeParam.TypeStr = "DocName"
				nodeParam.Value = nodeAttr.name
				nodeParam.ValueStr = nodeAttr.type
			end
			if IsFeature(nodeAttr, 'actual')
				nodeParam.ValueStr = nodeAttr.actual
			end
		end
		*/
		if Length(node.fChildren) == 0
			nodeParam.TypeStr = 'String'
			nodeParam.ValueStr = tmpValue
			nodeParam.Value = tmpValue
			nodeParam.fSimpleType	= True
		else
			nodeParam.TypeStr = "Assoc"
		end
		
		if(nodeParam.Name == "products")
			nodeParam.TypeStr = "List"
		end
		
		return nodeParam
	end
	
	public function Dynamic CreateMetaData ( String nodeType)
		
		switch (nodeType)
			case "Record"
				return RecArray.CreateRecord()
			end
			case "RecArray"
				return RecArray.Create()
			end
			case "Assoc"
				return Assoc.CreateAssoc()
			end
			case "String"
				return ""
			end
			case "List"
				return {}
			end
			default
				return Assoc.CreateAssoc()
			end
		end
		
		return Undefined
	end
	
	public function Dynamic AddDataToMetaData( Dynamic MetaData, Dynamic Data, String newName, Integer i = 0 )
		
		Switch Type(MetaData)
			case RecArray.RecArrayType
				if RecArray.FieldNames(MetaData) == RecArray.FieldNames(Data)
					RecArray.InsertRecordAt( MetaData, Data, Length(MetaData)+1 )
					return MetaData
				else
					RecArray newMetaData = RecArray.Create( RecArray.FieldNames(Data) )
					RecArray.InsertRecordAt( newMetaData, Data, 1 )
					return newMetaData
				end
			end
			case Assoc.AssocType
				if Assoc.IsKey(MetaData, newName)
					newName = newName + Str.ValueToString(i)
				end
				
				MetaData.(newName) = Data
				return MetaData
			end
			case ListType
				MetaData = {@MetaData, Data}
				return MetaData
			end
			case RecArray.RecordType
				
				List fieldNames = RecArray.FieldNames(MetaData)
				fieldNames = {@fieldNames, newName}
				RecArray newMetaData = RecArray.Create( fieldNames )
				RecArray.InsertRecordAt( newMetaData, MetaData, 1 )
				MetaData = Str.StringToValue( Str.ValueToString( newMetaData[1] ) )
				MetaData.(newName) = Data.(newName)
				return MetaData
			end
		end
		return undefined
	end
	
	public function void AddValueToMetaData( Dynamic MetaData, Assoc ValueData )
		
		Switch Type(MetaData)
			case RecArray.RecordType
				
				List fieldNames = RecArray.FieldNames(MetaData)
				fieldNames = {@fieldNames, ValueData.Name}
				RecArray newMetaData = RecArray.Create( fieldNames )
				RecArray.InsertRecordAt( newMetaData, MetaData, 1 )
				MetaData = Str.StringToValue( Str.ValueToString( newMetaData[1] ) )
				MetaData.(ValueData.Name) = ValueData.Value
				
			end
			case Assoc.AssocType
				MetaData.(ValueData.Name) = ValueData.Value
			end
			case StringType
				MetaData.(ValueData.Name) = ValueData.Value
			end
		end	
	end
end
