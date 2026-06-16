package KPOEDPM::Utils

public Object Utils inherits KPOEDPM::KPOEDPMRoot
	
	function Boolean CheckNodeClass( Object dapiCtx, Integer nodeID )
		
		Boolean		rtnVal = false
		Object		prgCtx = dapiCtx.fPrgCtx
		
		Dynamic		settings = .getSettings( prgCtx )
		DAPINODE	node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
		Assoc		nodeClass = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		Dynamic		recClass
		
		if !( nodeClass.ok )
			return rtnVal
		end
		
		if IsFeature( settings, 'classifications' ) && isDefined( settings.classifications ) && Length(nodeClass.classids)>0//&& 
			for recClass in nodeClass.classids
				if ( recClass in settings.classifications )
					rtnVal = true
					break
				end
			end
		end
		
		return rtnVal
		
	end
	
	function void _test_getSettings()
		
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		Assoc		ret = .getSettings(prgCtx)
		Integer		i = 1
	end

	function Assoc getSettings( Object prgCtx )
		
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOEDPM', 'SQSettings' )
		Assoc		ret
		if IsUndefined( settings ) or IsError( settings )
			ret = Assoc{ 'classifications':{} }
		else
			ret = settings
		end
		return ret
	end
	
	function Boolean KeyAttributesExist( RecArray selectedAttrDefs )
			Boolean		found = False
			Integer		i
			
			for i = 1 to Length( selectedAttrDefs )
				if ( selectedAttrDefs[i].Key == 1 )
					found = True
					break
				end
			end
			
			return found
	end
	
	function Assoc UpdateCompleteNumbersAndRenameNode( Object dapiCtx, DAPINODE node, Assoc copyInfo, Dynamic context )
		
		assoc	ret
			
			ret = .UpdateCompleteNumbers( \
									dapiCtx.fPrgCtx, \
									node.pID, \
									node.pName, \
									node.pSubType, \
									node.pVersionNum, \
									copyInfo, \
									Undefined, \
									Undefined )
			
			if( !ret.ok )
				return ret
			end
			
			if( ret.ok && ret.ChangeNodeName )				
				if ( node.pName != ret.NewNodeName )					
					ret = $TLDOCNUMBERING.Utils.RenameNode( dapiCtx, node.pParentID, node, ret.NewNodeName )
					return ret
				end
			end
		
		return assoc{ "ok" : true, "errMsg" : "" }
	end
	
	function Assoc UpdateCompleteNumbers( \
				Object		prgCtx, \
				Integer		nodeID, \
				String		nodeName, \
				Integer		nodeSubType, \
				Integer		nodeVerNum, \
				Assoc		actionInfo, \
				Assoc		attrDef, \
				Assoc		attrData )
		
		Assoc		retVal, ret
		Dynamic		result
		Object		attrDataObj
		List		thisCat, catList
		Assoc		childAttr, childAttr1
		Integer 	setID
		
		Boolean		changeNodeName = false
		String		newName
		Boolean		needUpdate = False
		
		retVal.OK = True
			
		attrDataObj = $LLIApi.AttrData.New( prgCtx, nodeID, nodeVerNum )
		result = attrDataObj.DBGet()
		
		if ( result.OK )
			if ( !IsDefined( attrDef ) || !IsDefined( attrData ) )
				needUpdate = True
				attrDef = attrDataObj.fDefinitions
				attrData = attrDataObj.fData
			end
		else
			retVal = result
		end

		if( length( assoc.keys( attrDataObj.fDefinitions ) ) == 0 )
			attrDef = actionInfo.fDefinitions
			attrData = actionInfo.fData
		end
		
		if ( retVal.OK )
			catList = Assoc.Keys( attrDef )
			for thisCat in catList
				for childAttr in attrDef.( thisCat ).Children
					
					setID = 1
					if ( childAttr.Type == 10888 )
						ret = .UpdateCompleteNumber( \
											prgCtx, \
											nodeID, \
											nodeSubType, \
											nodeVerNum, \
											attrDef, \
											attrData, \
											childAttr, \
											setID, \
											thisCat )
						
						if ( !ret.Ok )
							retVal.Ok = False
							retVal.ErrMsg = ret.ErrMsg
						else
							changeNodeName = childAttr.ChangeNodeName
							newName = ret.CompleteNumber
						end
								
					elseif ( childAttr.Type == $AttrTypeSet )
						
						setID = childAttr.ID
						for childAttr1 in childAttr.Children
							
							if ( childAttr1.Type == 10888 )
								
								ret = .UpdateCompleteNumber( \
													prgCtx, \
													nodeID, \
													nodeSubType, \
													nodeVerNum, \
													attrDef, \
													attrData, \
													childAttr1, \
													setID, \
													thisCat )
								
								if ( !ret.Ok )
									retVal.Ok = False
									retVal.ErrMsg = ret.ErrMsg
								else
									changeNodeName = childAttr.ChangeNodeName
									newName = ret.CompleteNumber
								end
							end
							
							breakif ( !retVal.OK )
						end
					end
					
					breakif ( !retVal.OK )
				end
			end
			
			if ( retVal.Ok && needUpdate )
				
				result = attrDataObj.DBPut()
				
				if ( result.OK )
					retVal.OK = True
				else
					retVal.OK = False
				end
			end
		end
		
		retVal.ChangeNodeName = changeNodeName
		retVal.NewNodeName = newName
		
		return( retVal )
		
	end
	
	function Assoc GetAttributeValues( \
				Object 		prgCtx, \
				RecArray	selectedAttrDefs, \
				List		thisCat, \
				Assoc		attrDef, \
				Assoc		attrData )

			Assoc		retVal, ret, dicAttr
			Integer 	setID, attrID, isKey, attrType, num, i
			String 		value
			List		rec
			Dynamic		temp
			RecArray	arr
			
			retVal.Ok = True
			arr = RecArray.Create( {"ID", "Key", "Value" } )
			
			for i = 1 to Length( selectedAttrDefs )
				
				setID = selectedAttrDefs[i].SetID
				attrID = selectedAttrDefs[i].ID
				isKey = selectedAttrDefs[i].Key
				attrType = selectedAttrDefs[i].Type
				
				if ( setID == 1 )
					if( !isFeature( attrData.( thisCat ).Values[ 1 ], attrID ) )
						retVal.Ok = False
						retVal.ErrMsg = str.format( "Attribute ID=%1 wasn't found in category.", attrID )
						return retVal
					end
					if IsDefined( attrData.( thisCat ).Values[ 1 ].( attrID ).Values )
						temp = attrData.( thisCat ).Values[ 1 ].( attrID ).Values[ 1 ]
						value = type(temp) != StringType ? Str.ValueToString( temp ) : temp
					end
				else
					if IsDefined( attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values )
						temp = attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values[ 1 ]
						value = type(temp) != StringType ? Str.ValueToString( temp ) : temp
					end
				end
				
				// Load value from dictionary
				if ( attrType == 600 )
					
					ret = .GetAttrDef( attrDef,thisCat, selectedAttrDefs[i].ID )
					if ( ret.Ok )
						dicAttr = ret.Attr
					else
						retVal.Ok = False
						retVal.ErrMsg = "Could not find attribute definition."
						return retVal
					end
					
					num = Str.StringToValue( value )
					ret = $Tldocnumbering.Utils.GetDictionaryAttributeValue( \
							prgCtx, \
							dicAttr.DictionaryTableName, \
							dicAttr.CurrentPrimaryKey, \
							selectedAttrDefs[i].DictAttribute, \
							num )
					
					if ( ret.Ok )
						retVal.Ok = True
						value = ret.Value
					else
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
				
				elseif ( attrType == 620 )
					
					ret = .GetAttrDef( attrDef,thisCat, selectedAttrDefs[i].ID )
					if ( ret.Ok )
						dicAttr = ret.Attr
					else
						retVal.Ok = False
						retVal.ErrMsg = "Could not find attribute definition."
						return retVal
					end
					
					num = Str.StringToValue( value )
					ret = $Tldocnumbering.Utils.GetFirstValueOfMultivalueAttribute(
									prgCtx, \
									num, \
									thisCat[1], \
									dicAttr.ID, \
									dicAttr.DictionaryID )
					
					if ( ret.Ok )
						if IsDefined( ret.Value )
							
							ret = $Tldocnumbering.Utils.GetDictionaryAttributeValue( \
											prgCtx, \
											dicAttr.DictionaryTableName, \
											dicAttr.CurrentPrimaryKey, \
											selectedAttrDefs[i].DictAttribute, \
											ret.Value )
							if ( ret.Ok )
								retVal.Ok = True
								value = ret.Value
							else
								retVal.Ok = False
								retVal.ErrMsg = ret.ErrMsg
								return retVal
							end
						else
							value = Undefined
						end
					else
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
				end
				
				rec = { attrID, isKey, value }
				RecArray.AddRecord( arr, rec )
			end
			
			retVal.Data = arr
			return retVal
	end
		
	function Assoc GetAttrDef( Assoc attrDef, List thisCat, Integer attrId )
			
			Assoc		retVal, childAttr, childAttr1
			retVal.Ok = False
			for childAttr in attrDef.( thisCat ).Children
				if ( childAttr.ID == attrId )
					retVal.Ok = true
					retVal.Attr = childAttr
				elseif ( childAttr.Type == $AttrTypeSet )
					for childAttr1 in childAttr.Children
						if ( childAttr1.ID == attrId )
							retVal.Ok = true
							retVal.Attr = childAttr1
						end
					end
				end
			end
			
			return retVal
	end
		
	function Assoc UpdateAttributeValue( \
				Object		prgCtx,\
				List		thisCat,\
				Assoc		attrDef,\
				Assoc		attrData,\
				Integer		setID,\
				Assoc		attr,\
				Dynamic		value )
			
			Assoc		rootDef
			Object		attrObj
			Dynamic		result
			
			rootDef = attrDef.( thisCat )
			rootDef.ValueTemplate = attrData.( thisCat )
			attrObj = $LLIApi.LLAttributeSubsystem.GetItem( attr.Type )
			
			if ( setID == 1 )
				result = attrObj.ValueSet( prgCtx, attr, rootDef.ValueTemplate.Values[ 1 ].( attr.ID ), value )
			else
				result = attrObj.ValueSet( prgCtx, attr, rootDef.ValueTemplate.Values[ 1 ].( setID ).Values[ 1 ].( attr.ID ), value )
			end
			
			if ( result.OK )
				if ( setID == 1 )
					rootDef.ValueTemplate.Values[ 1 ].( attr.ID ).Values[ 1 ] = value
				else
					rootDef.ValueTemplate.Values[ 1 ].( setID ).Values[ 1 ].( attr.ID ).Values[ 1 ] = value
				end
				
				return assoc{ "ok" : true }
			else
				return assoc{ "ok" : false }
			end
	end
		
	function Assoc GetIntegerValue( List defs, List thisCat, Assoc attrData )
			Integer	setID, attrID, value
			
			setID = defs[1]
			attrID = defs[2]
			
			if ( setID == 1 )
				if IsDefined( attrData.( thisCat ).Values[ 1 ].( attrID ).Values )
					value = attrData.( thisCat ).Values[ 1 ].( attrID ).Values[ 1 ]
				end
			else
				if IsDefined( attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values )
					value = attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values[ 1 ]
				end
			end
			
			return assoc{ "ok" : true, "value": value }
	end
		
	function Assoc GetStringValue( List defs, List thisCat, Assoc attrData )
			Integer		setID, attrID
			String		value
			
			setID = defs[1]
			attrID = defs[2]
			
			if ( setID == 1 )
				if IsDefined( attrData.( thisCat ).Values[ 1 ].( attrID ).Values )
					value = attrData.( thisCat ).Values[ 1 ].( attrID ).Values[ 1 ]
				end
			else
				if IsDefined( attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values )
					value = attrData.( thisCat ).Values[ 1 ].( setID ).Values[ 1 ].( attrID ).Values[ 1 ]
				end
			end
			
			return assoc{ "ok" : true, "value": value }
	end
		
	public function Assoc SaveCompleteNumber( \
		Object		prgCtx, \
		Integer 	attrId, \
		Integer 	categoryId, \
		Integer 	objId, \
		String		completeNo )
		
		Assoc	retVal = Assoc.CreateAssoc()
		Object	dbConnect = prgCtx.fDbConnect
		Dynamic	result
		String	query
		
		query = "declare @DataId bigint = " + Str.ValueToString( objId ) + "; " + \
				"declare @CategoryId bigint = " + Str.ValueToString( categoryId ) + "; " + \
				"declare @AttributeId bigint = " + Str.ValueToString( attrId ) + "; " + \
				"declare @CompleteNo nvarchar(128) = '" + completeNo + "'; " + \
				"update CN_Sequences " + \
				"set CompleteNumber = @CompleteNo " + \
				"where CategoryId = @CategoryId and AttributeId = @AttributeId and DataId = @DataId;"
		
		result = CAPI.Exec( dbConnect.fConnection, query )
		if ( !IsError( result ))
			retVal.Ok = True
		else
			retVal.Ok = False
			retVal.ErrMsg = "Error occurred during Complete Number saving."
			retVal.ApiError = IsError( result ) ? result : Undefined
		end
		
		return retVal
	end
	
	function Assoc UpdateCompleteNumber( \
				Object		prgCtx, \
				Integer		nodeID, \
				Integer		nodeSubType, \
				Integer		nodeVerNum, \
				Assoc		attrDef, \
				Assoc		attrData, \
				Assoc		cnAttr, \
				Integer		setID, \
				List		thisCat )
		
		Assoc		ret, retVal, snAttr, subAttr
		RecArray	selectedAttrValues, arrayData
		Boolean		isDefinedSequenceNo, isDefinedSubDrawing
		Integer		categoryId, seqNo, subDrawing, seqFullLen
		String		completeNo, snAttrName, subAttrName
		
		Boolean		subDrawingIsUndefined = false, useOnlyMaxToGenerateSequenceNo = false
		
		categoryId = thisCat[1]
		
		// Find attributes values which will be used in complete number building
		ret = .GetAttributeValues( prgCtx, cnAttr.AttributeList, thisCat, attrDef, attrData )
		if ( !ret.Ok )
			retVal.Ok = False
			retVal.ErrMsg = ret.ErrMsg
			return retVal
		end
		
		selectedAttrValues = ret.Data
		
		boolean yes = true, no = false
		isDefinedSequenceNo = Length( cnAttr.SequenceNumAttribute ) > 0 ? yes : no
		isDefinedSubDrawing = Length( cnAttr.SubdrawingAttribute ) > 0 ? yes : no
		useOnlyMaxToGenerateSequenceNo = IsDefined(cnAttr.UseOnlyMaxToGenerateSequenceNo) ? cnAttr.UseOnlyMaxToGenerateSequenceNo : false
		
		if ( isDefinedSubDrawing )
			// Get attribute definition for SubDrawing attribute
			ret = .GetAttrDef( attrDef, thisCat, cnAttr.SubdrawingAttribute[2] )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				subAttr = ret.Attr
				subAttrName = subAttr.DisplayName
				
				// Get SubDrawing attribute value
				ret = .GetIntegerValue( cnAttr.SubdrawingAttribute, thisCat, attrData )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				subDrawingIsUndefined = IsUndefined( ret.Value )
				subDrawing = IsDefined( ret.Value ) && ret.Value > 0 ? ret.Value : 0
			else
				subDrawing = 0
			end
			
			if ( isDefinedSequenceNo )
				
				seqFullLen = Str.StringToValue( cnAttr.SeqNoFullLength )
				
				// Get attribute definition for SequenceNo attribute
				ret = .GetAttrDef( attrDef, thisCat, cnAttr.SequenceNumAttribute[2] )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				snAttr = ret.Attr
				snAttrName = snAttr.DisplayName
				
				// Get SequenceNo attribute value
				ret = .GetIntegerValue( 	cnAttr.SequenceNumAttribute, thisCat, attrData )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				// SequenceNo should be zero or positive number
				seqNo = IsDefined( ret.Value ) && ret.Value > 0 ? ret.Value : 0
				
				if ( seqNo != 0 )
					
					ret = $Tldocnumbering.Utils.CheckSequenceNumberUniquenessAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, subDrawing, selectedAttrValues )
					
					if ( !ret.Ok )
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
					
					if ( ret.Exists )
						if ( isDefinedSubDrawing )
							if ( !cnAttr.SubdrawingAutoGenerate )
								// Check SubDrawing uniqueness and save settings if OK
								ret = $Tldocnumbering.Utils.CheckSubDrawingUniquenessAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, subDrawing, selectedAttrValues )
								if ( !ret.Ok )
									retVal.Ok = False
									retVal.ErrMsg = ret.ErrMsg
									return retVal
								end
								
								if ( ret.Exists )
									retVal.Ok = False
									retVal.ErrMsg = Str.Format([TLDOCNUMBERING_ERRMSG.SubDrawingIsNotUnique], snAttrName, subAttrName)
									return retVal
								end
							else
								if ( subDrawingIsUndefined )
									// Check if SubDrawing = 0 is unique then save settings
									ret = $Tldocnumbering.Utils.CheckSubDrawingUniquenessAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, 0, selectedAttrValues )
									if ( !ret.Ok )
										retVal.Ok = False
										retVal.ErrMsg = ret.ErrMsg
										return retVal
									end
									
									if ( !ret.Exists )
										subDrawing = 0
									else
										// Generate unique SubDrawing and save settings
										ret = $Tldocnumbering.Utils.GenerateSubDrawingAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, selectedAttrValues )
										if ( !ret.Ok )
											retVal.Ok = False
											retVal.ErrMsg = ret.ErrMsg
											return retVal
										end
										
										subDrawing = ret.NewSubDrawing
									end
								else
									// Check SubDrawing uniqueness and save settings if OK
									ret = $Tldocnumbering.Utils.CheckSubDrawingUniquenessAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, seqNo, subDrawing, selectedAttrValues )
									if ( !ret.Ok )
										retVal.Ok = False
										retVal.ErrMsg = ret.ErrMsg
										return retVal
									end
									
									if ( ret.Exists )
										retVal.Ok = False
										retVal.ErrMsg = Str.Format([TLDOCNUMBERING_ERRMSG.SubDrawingIsNotUnique], snAttrName, subAttrName)
										return retVal
									end
								end
							end
						else
							retVal.Ok = False
							retVal.ErrMsg = Str.Format([TLDOCNUMBERING_ERRMSG.SequenceNumberIsNotUnique], snAttrName)
							return retVal
						end
					end
				else
					// Generate new SequenceNo and save settings
					ret = $Tldocnumbering.Utils.GenerateSequenceNumberAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, selectedAttrValues, subDrawing, useOnlyMaxToGenerateSequenceNo )
					if ( !ret.Ok )
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
					
					seqNo = ret.NewSeqNo
				end
				
				// Get Complete Number value
				List cnInfo = { setID, cnAttr.ID }
				ret = .GetStringValue( cnInfo, thisCat, attrData )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				completeNo = IsDefined( ret.Value ) ? ret.Value : ''
				
				if (completeNo == '')
					completeNo = $Tldocnumbering.Utils.BuildCompleteNumber( cnAttr.Template, selectedAttrValues, seqNo, seqFullLen, True, subDrawing )
				end
				
				// Save Complete Number attribute value
				ret = .UpdateAttributeValue( prgCtx, thisCat, attrDef, attrData, setID, cnAttr, completeNo )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				// Save SequenceNo attribute value
				ret = .UpdateAttributeValue( prgCtx, thisCat, attrDef, attrData, cnAttr.SequenceNumAttribute[1], snAttr, seqNo )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				// Save SubDrawing attribute value
				if ( isDefinedSubDrawing )
					ret = .UpdateAttributeValue( prgCtx, thisCat, attrDef, attrData, cnAttr.SubdrawingAttribute[1], subAttr, subDrawing )
					if ( !ret.Ok )
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
				end
				
				// Save Complete Number into DB
				ret = $Tldocnumbering.Utils.SaveCompleteNumber( prgCtx, cnAttr.ID, categoryId, nodeID, completeNo )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
			else
				if ( .KeyAttributesExist( cnAttr.AttributeList ) )
						// Check uniqueness and save settings if OK (SequenceNo = 0)
						ret = $Tldocnumbering.Utils.CheckSequenceNumberUniquenessAndSave( prgCtx, cnAttr.ID, categoryId, nodeID, 0, 0, selectedAttrValues )
						if ( !ret.Ok )
							retVal.Ok = False
							retVal.ErrMsg = ret.ErrMsg
							return retVal
						end
					
					if ( ret.Exists )
						retVal.Ok = False
						retVal.ErrMsg = [TLDOCNUMBERING_ERRMSG.CompleteNumberIsNotUnique]
						return retVal
					end
				else
					// Clear sequence settings
					ret = $Tldocnumbering.Utils.ClearSequenceSettings( prgCtx, cnAttr.ID, categoryId, nodeID )
					if ( !ret.Ok )
						retVal.Ok = False
						retVal.ErrMsg = ret.ErrMsg
						return retVal
					end
				end
				
				// Build complete number
				completeNo = $Tldocnumbering.Utils.BuildCompleteNumber( cnAttr.Template, selectedAttrValues, 0, 0, False, 0 )
				
				// Save Complete Number attribute value
				ret = .UpdateAttributeValue( prgCtx, thisCat, attrDef, attrData, setID, cnAttr, completeNo )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
				
				// Save Complete Number into DB
				ret = $Tldocnumbering.Utils.SaveCompleteNumber( prgCtx, cnAttr.ID, categoryId, nodeID, completeNo )
				if ( !ret.Ok )
					retVal.Ok = False
					retVal.ErrMsg = ret.ErrMsg
					return retVal
				end
			end
			
			retVal.Ok = True
			retVal.CompleteNumber = completeNo
			
			return ( retVal )
	end
		
	function Assoc DeleteNodeSequenceSettings(\
			Object		prgCtx, \
			Integer		nodeID, \
			Integer		nodeSubType, \
			Integer		nodeVerNum )
		
		Assoc	retVal, ret, attrDef
		List		catList, thisCat
		Assoc		attr, childAttr
		Integer		categoryId
		Object		attrDataObj
		Dynamic		result
		RecArray	arrayData

		retVal.Ok = True

			attrDataObj = $LLIApi.AttrData.New( prgCtx, nodeID, nodeVerNum )
			result = attrDataObj.DBGet()
			if ( result.OK )
				attrDef = attrDataObj.fDefinitions
			else
				retVal = result
			end

			if ( retVal.OK )
				catList = Assoc.Keys( attrDef )
				
				for thisCat in catList
					categoryId = thisCat[1]
					for attr in attrDef.( thisCat ).Children
						if ( attr.Type == 10888 )
							if ( !attr.RetainSequenceSetting )
								ret = $TLDOCNUMBERING.Utils.ClearSequenceSettings( prgCtx, attr.ID, categoryId, nodeID )
								if ( !ret.Ok )
									retVal.Ok = False
									retVal.ErrMsg = ret.ErrMsg
								end
							end
						elseif ( attr.Type == $AttrTypeSet )
							for childAttr in attr.Children
								if ( childAttr.Type == 10888 )
									if ( !attr.RetainSequenceSetting )
										ret = $TLDOCNUMBERING.Utils.ClearSequenceSettings( prgCtx, childAttr.ID, categoryId, nodeID )
										if ( !ret.Ok )
											retVal.Ok = False
											retVal.ErrMsg = ret.ErrMsg
										end
									end
								end
								breakif ( !retVal.OK )
							end
						end
						
						breakif ( !retVal.OK )
					end
				end
			end

		
		return retVal
	end
	
	function Assoc CreateCompoundByTempl(Object prgCtx, DAPINODE templateNode, /*Integer templateID,*/ Integer ParentID, String newName, Assoc createCompInfo)
		
		Assoc		retval
		DAPINODE	binderVolNode, /*templateNode, */tempSubNode
		Boolean		ok = true, useCompInfo = false
		String		errMsg = ""
		Assoc		templateClassification,	templateCategories, createInfo, status
		Dynamic		classf, res
		List		tempSubNodes
		DAPISESSION	dSession = prgCtx.Dsession().fSession
		Object		llNodeTemplate
		Object		adminCtx = $sscommon.Utils.getAdminPrgCtx()
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		
		CAPI.StartTransaction( con )
		
		retval.compoundNode = Undefined
		
		if isFeature( createCompInfo, "useCompInfo" ) && isDefined( createCompInfo.useCompInfo ) && createCompInfo.useCompInfo
			useCompInfo = true
		end
		
		binderVolNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, ParentID )
		
		if !IsError( binderVolNode )
			
			//templateNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, templateID )
			
			//if IsNotError( templateNode ) 
				
				llNodeTemplate = $LLIAPI.LLNodeSubsystem.GetItem( templateNode.pSubType )
				
				templateClassification = $DOCTEMPLATES.Util.GetClassifications( prgCtx, templateNode, true )
				
				if !templateClassification.ok
					errMsg = 'CreateCompoundDoc: ' + templateClassification.ErrMsg
					ok = false
				end
				
				if !useCompInfo
					templateCategories = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, templateNode, true )
					
					if !templateCategories.ok
						errMsg = 'CreateCompoundDoc: ' + templateCategories.ErrMsg
						ok = false
					end
				end
				
				tempSubNodes = DAPI.ListSubNodes( templateNode )
				
				if ok
					
					if Length( Str.Trim(newname ) ) == 0
						newname = templateNode.pName
					end
					
					status = llNodeTemplate.NodeAlloc( binderVolNode, newName )
					
					if !( status.ok )
						errMsg = 'CreateCompoundDoc: ' + status.ErrMsg
						ok = false
					else
						// add additional option to node
						status.Node.pExtendedData = templateNode.pExtendedData
						
						//attr data
						if useCompInfo
							createInfo.AttrDataObj = createCompInfo.AttrData
						else
							createInfo.AttrDataObj = templateCategories.AttrData
						end
						
						status = llNodeTemplate.NodeCreate( status.Node, binderVolNode, createInfo, false, Undefined )
						
						if ( status.ok )
							
							for classf in templateClassification.data
								
								$DOCTEMPLATES.Util.SetClassification( prgCtx, status.node, classf, false )
							end
							
							retval.node = status.node
							retval.nodeId = status.node.pID
							retval.subNodesList = {}
							
							if Length(tempSubNodes)> 0
								for tempSubNode in tempSubNodes
									res = $LLIApi.LLNode.NodeCopy( tempSubNode, retval.node, DAPI.COPY_DST_PERMS | DAPI.COPY_UNRESERVE | DAPI.COPY_UNLOCKV )
									if !( res.ok )
										ok = FALSE
										errMsg = Str.format( "[ Copy Template SubNode ]: ( %1 ) ", res.errMsg )
										break
									end
									retval.subNodesList = List.SetAdd( retval.subNodesList, res.newNode )
								end
								
								/*res = $LLIApi.AncestorsUtil.UpdateChildCount( prgCtx, retval.nodeId )
								if !res.ok
									ok = false
									errMsg = res.errMsg
								end*/
							end
							res = DAPI.UpdateNode(retval.node,false)
							if isError(res)
								.LOG( Str.Format( "issue updating %1", retval.nodeId), "SQ_import_log.log" )
							end
						else
							
							errMsg = 'CreateCompoundDoc: ' + status.ErrMsg
							ok = false
						end
					end
				end	
			/*else
				errMsg = 'CreateCompoundDoc: template node not found'
				ok = false
			end*/
		else
			ok = false
			errMsg = 'CreateCompoundDoc: parent node not found'
		end
		
		if !ok
			CAPI.EndTransaction( con, CAPI.rollback )
		else
			CAPI.EndTransaction( con, CAPI.COMMIT )
		end
		
		retval.ok = ok
		retval.errMsg = errMsg
		
		return retval
	end
	
	function Assoc SetListAttrValue(Dynamic attrData, Integer categoryID, Integer attrID, Dynamic attrValue)
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		Dynamic		catDefList, attrValueToSet
		//Loop over node categories
		for catDefList in Assoc.Keys( attrData.fDefinitions )
			
			// Check if category is right category to update
			if ( categoryID in catDefList)
				
				// Loop over category attributes
				for attrValueToSet in attrData.fData.( catDefList ).Values[ 1 ]
					
					// if found right attribute
					if (attrValueToSet.ID == attrID)
						attrValueToSet.Values = attrValue
						break
					end
				end
			end
		end
		
		retVal.ok = true
		return retVal
	end
	
end
