package SSCOMMON::AdminRequestHandlers::ImportUesersToGroups

public object uploadExportXml inherits SSCOMMON::SSCommonAdminLLRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = .PrgSession()
		UAPISESSION	uSession = prgCtx.USession().fSession
		if !(IsFeature(r, "file") && IsDefined(r.file) && Length(r.file) > 0)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, assoc{ "ok" : false, "errMsg" : "Upload error file to server." } )
		end
		
		assoc res = .ParseXML(prgCtx, r.file )
		
		if( !res.ok )
			return res
		end
		if( !isFeature( res, 'data' ) || !isFeature( res.data, 'groups') || length( res.data.groups ) <= 1 )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{"ok":false, "errMsg": "Invalid XML file."} ) )
		end
		integer i = 1
		assoc el
		recArray resultData = RecArray.Create( {"Name", "Type", "ID", "Status", "isError"} )
		for( i = 1; i<=length( res.data.groups ); i+=1 ) 
			if( type( res.data.groups[ i ] ) == Assoc.AssocType ) 
				el = res.data.groups[ i ]
			else
				continue
			end
			list content = el.content
			string groupName = el.groupName
			if( isUndefined( groupName ) || groupName == '' )
				RecArray.AddRecord( resultData, { groupName, 0, undefined, "Error. Can't parse tag [groupName].", 1 } )
				continue
			end
			assoc groupData = .getGroupIDbyName( prgCtx, groupName )
			if( !groupData.ok )
				
				RecArray.AddRecord( resultData, { groupName, 0, undefined, "Error. Can't get group by Name.", 1 } )
				continue
			end
			
			integer groupID
			boolean doDelete = el.delete
			dynamic result
			if( doDelete )
				if( length( groupData.data ) > 0 )
					groupID = groupData.data[1].ID
					result = UAPI.Delete( uSession,
								UAPI.GROUP,
								groupName,
								1 )
					if IsError( result )
						RecArray.AddRecord( resultData, { groupName, 0, groupID, Error.ErrorToString( result ) } )
					else
						RecArray.AddRecord( resultData, { groupName, 0, groupID, "Success. Group successfuly deleted.", 0 } )
					end
				else
					RecArray.AddRecord( resultData, { groupName, 0, undefined, "Error. Group isn't exist.", 1 } )
				end
				continue
			end
			
			if( length( groupData.data ) > 0 )
				groupID = groupData.data[ 1 ].ID
				RecArray.AddRecord( resultData, { groupName, 0, groupID, "Success. Group already exist.", 0 } )
			else
				//create new group
				result = UAPI.Create(
					uSession,
					UAPI.Group,
					0,
					groupName )
				
				if ( isError( result ) )
					RecArray.AddRecord( resultData, { groupName, 0, undefined, Error.ErrorToString( result ) } )
					continue
				end
				groupID = result
				RecArray.AddRecord( resultData, { groupName, 0, groupID, "Success. Group successfuly created.", 0 } )
			end
			// add users to group
			integer j = 1
			for( j = 1; j<=length( content ); j+=1 )
				el = content[ j ]
				string name = el.name
				
				doDelete = el.delete // check delete from group
				assoc contentData
				boolean isGroup = false
				if( el.type == 1 || el.type == '1' )
					contentData = .getUserIDbyName( prgCtx, name )
				elseif( el.type == 0 || el.type == '0' )
					isGroup = true
					contentData = .getGroupIDbyName( prgCtx, name )
				else
					RecArray.AddRecord( resultData, { name, 1, undefined, "No filled tag [type]" } )
					continue
				end
				if( !contentData.ok || length( contentData ) <= 0 )
					if( isGroup )
						RecArray.AddRecord( resultData, { name, 1, undefined, "Error. Can't get group by name.", 1 } )
					else
						RecArray.AddRecord( resultData, { name, 1, undefined, "Error. Can't get user by name.", 1 } )
					end
					continue
				end
				integer contentID = contentData.data[ 1 ].ID
				if( contentID )
					if( doDelete )
						//remove from group
						result = UAPI.DeleteFromByIDs( uSession, contentID, groupID )
						if IsError( result )
							RecArray.AddRecord( resultData, { name, 1, contentID, Error.ErrorToString( result ) } )
						else
							if( isGroup )
								RecArray.AddRecord( resultData, { name, 1, contentID, "Success. Group successfuly deleted from group.", 0 } )
							else
								RecArray.AddRecord( resultData, { name, 1, contentID, "Success. User successfuly deleted from group.", 0 } )
							end
						end
					else
						result = UAPI.AddToByIDs( uSession, contentID, groupID )
						if IsError( result )
							RecArray.AddRecord( resultData, { name, 1, contentID, Error.ErrorToString( result ) } )
						else
							if( isGroup )
								RecArray.AddRecord( resultData, { name, 1, contentID, "Success. Group successfuly added to group.", 0 } )
							else
								RecArray.AddRecord( resultData, { name, 1, contentID, "Success. User successfuly added to group.", 0 } )
							end
						end
					end
				else
					
					if( isGroup )
						RecArray.AddRecord( resultData, { name, 1, undefined, "Error. Can't get group by name.", 1 } )
					else
						RecArray.AddRecord( resultData, { name, 1, undefined, "Error. Can't get user by name.", 1 } )
					end
				end
			end
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{"ok":true, "data" : resultData } ) )
	end
	
	function Assoc getGroupIDbyName( object prgCtx, string groupName )
		string sqlStr = "select k.[ID] from [KUAF] k where [Type] = 1 and [Deleted] = 0 and upper( k.[Name] ) = N'%1'"
		sqlStr = str.format( sqlStr, Str.Upper( groupName ) )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		return res
	end
	
	function Assoc getUserIDbyName( object prgCtx, string userName )
		string sqlStr = "select k.[ID] from [KUAF] k where [Type] = 0 and [Deleted] = 0 and upper( k.[Name] ) = N'%1'"
		sqlStr = str.format( sqlStr, Str.Upper( userName ) )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		return res
	end
	
	function Assoc ParseXML(object prgCtx, String fileSelect)
		Dynamic res
		
		res = .ParseXMLFile(prgCtx, fileSelect)
		
		return res
	end
	
	public function Assoc ParseXMLFile( Object prgCtx, String xmlFileName )
				
		Assoc result
		result.ok = True
		result.errMsg = ""
		
		Assoc data = .ReadXML(  xmlFileName )
		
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
		
		Assoc data = .ReadXML(  xmlString, true )
				
		if IsUndefined( data ) || (Type(data) != Assoc.AssocType) || Length(data) == 0
			result.ok = False
			result.errMsg = "Error reading undefined data of xml string " + (Length(xmlString) > 50 ? (xmlString[:50] + "...") : xmlString)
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
		
		if fromString
			parser.ParseString( fileName )
		else
			parser.Parse( fileName )
		end
		Dynamic root = sax.fNodeStack.Top()
		
		Assoc  tempData
		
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
				children = genericNode.GetChildren( )
				
				if ( IsDefined( children ) )
					
					for child in children
						
						childDefinition = .DetermineNode( child )
						childMetaData = .CreateMetaData( childDefinition.TypeStr )
						
						if ( childDefinition.TypeStr == 'String' )
						
							MetaData.(childDefinition.Name) = childDefinition.ValueStr
						elseif ( childDefinition.TypeStr == 'Boolean' )
						
							MetaData.(childDefinition.Name) = childDefinition.Value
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
		
		nodeParam.Name			= node.fName
		nodeParam.TypeStr		= ""
		nodeParam.ValueStr		= ""
		nodeParam.Value			= Undefined
		nodeParam.fSimpleType	= False
		
		String tmpValue = ""
		
		if Type(node.fValue) == StringType && Str.Trim(node.fValue)
			tmpValue = Str.Trim(node.fValue)
		end
		if ( tmpValue <> "" && ( Str.Upper( tmpValue ) == "TRUE" || Str.Upper( tmpValue ) == "FALSE" ) )
			nodeParam.TypeStr = 'Boolean'
			nodeParam.Value = Str.StringToValue( tmpValue )
			nodeParam.fSimpleType	= True
		elseif tmpValue <> ""
			nodeParam.TypeStr = 'String'
			nodeParam.ValueStr = tmpValue
			nodeParam.Value = tmpValue
			nodeParam.fSimpleType	= True
		else
			nodeParam.TypeStr = "Assoc"	
		end
		
		if( nodeParam.Name == "groups" || nodeParam.Name == "content" )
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
			case "Boolean"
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
