package TLDOCNUMBERING

public object #'Number Attribute'# inherits LLIAPI::LLAttribute

	override	Integer	fDataType = -1
	override	Boolean	fEnabled = TRUE
	override	String	fName = [TLDOCNUMBERING_ERRMSG.AttrTextCompleteNumber]
	override	Integer	fSearchDisplayType
	override	Integer	fType = 10888
	override	Boolean	fUseRequired = FALSE
	override	Boolean	fUseRows = FALSE
	override	Boolean	fUseShowInSearch = TRUE
	
	override function Assoc DefCheckSubclass( \
		Object		prgCtx, \
		Assoc		defAssoc )
		
		Assoc		rtnval
		String		errMsg
		
		Boolean		ok = TRUE
		
		if defAssoc.Length <= 0
			ok = FALSE
			errMsg = [LLAPI_ErrMsg.InvalidTextAttrLength]
		elseif ( defAssoc.Length >= 255 )
			ok = FALSE
			errMsg = [LLAPI_ErrMsg.TextAttrLengthTooLong]
		end
		
		if ( IsDefined( defAssoc.SequenceNumAttribute ) && IsDefined( defAssoc.SubdrawingAttribute ) && defAssoc.SequenceNumAttribute == defAssoc.SubdrawingAttribute && Length( defAssoc.SequenceNumAttribute ) != 0)
			ok = FALSE
			errMsg = [TLDOCNUMBERING_ERRMSG.SeqNoAndSubDrwAttrAreEqual]
		end
		
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
		end
		
		return rtnval
	end
	
	override function Assoc DefNewSubclass( \
		Object		prgCtx, \
		Assoc		newInfo )
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		Dynamic		temp
		Integer		i
		
		Assoc		defAssoc = newInfo.DefAssoc
		Boolean		ok = TRUE
		Dynamic		request = newInfo.Request
		
		if IsFeature( request, 'AttrLength' )
			defAssoc.Length = request.AttrLength
		else
			defAssoc.Length = 50
		end
		
		if IsFeature( request, 'AttrDisplayLen' )
			defAssoc.DisplayLen = request.AttrDisplayLen
		else
			defAssoc.DisplayLen = 50
		end
		
		if IsFeature( request, 'Template' )
			defAssoc.Template = request.Template
		else
			defAssoc.Template = ""
		end
		
		if IsFeature( request, 'SeqNoFullLength' )
			defAssoc.SeqNoFullLength = request.SeqNoFullLength
		else
			defAssoc.SeqNoFullLength = 0
		end
		
		if( IsFeature( request, 'SequenceNumAttribute' ) )	
			defAssoc.SequenceNumAttribute = Str.StringToValue( request.SequenceNumAttribute )
		end	
		
		if( IsFeature( request, 'SubdrawingAttribute' ) )
			defAssoc.SubdrawingAttribute = Str.StringToValue( request.SubdrawingAttribute )
		end
		
		if( IsFeature( request, 'AttributeList' ) )
			temp = Str.StringToValue( request.AttributeList )
			
			RecArray	myRecArray = RecArray.Create( { "ID", "Name", "Key", "SetID", "Type", "DictAttribute" } )
			
			for i = 1 to Length( temp )
			
				// Exclude Sequence Number and SubDrawing Code attributes
				if defAssoc.SequenceNumAttribute[2] != temp[ i ][1] && defAssoc.SubdrawingAttribute[2] != temp[ i ][1]
					RecArray.AddRecord( myRecArray, temp[ i ] )
				end
			end
		
			defAssoc.AttributeList = myRecArray
		end
		
		if IsFeature( request, 'RetainSequenceSetting' ) && (request.RetainSequenceSetting == '1'  or str.lower(request.RetainSequenceSetting) =='on')
			defAssoc.RetainSequenceSetting = True
		else
			defAssoc.RetainSequenceSetting = False
		end
		
		if IsFeature( request, 'ChangeNodeName' ) && (request.ChangeNodeName == '1'  or str.lower(request.ChangeNodeName) =='on')
			defAssoc.ChangeNodeName = True
		else
			defAssoc.ChangeNodeName = False
		end
		
		// PogodK [22.05.2018]
		if IsFeature( request, 'SubdrawingAutoGenerate' ) && (request.SubdrawingAutoGenerate == '1'  or str.lower(request.SubdrawingAutoGenerate) =='on')
			defAssoc.SubdrawingAutoGenerate = True
		else
			defAssoc.SubdrawingAutoGenerate = False
		end
		
		// PogodK [15.07.2018]
		if IsFeature( request, 'UseOnlyMaxToGenerateSequenceNo' ) && (request.UseOnlyMaxToGenerateSequenceNo == '1'  or str.lower(request.UseOnlyMaxToGenerateSequenceNo) =='on')
			defAssoc.UseOnlyMaxToGenerateSequenceNo = True
		else
			defAssoc.UseOnlyMaxToGenerateSequenceNo = False
		end			
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	override function List DefSpecsSubclass()
		
		List	specs
		
		
		specs = { \
					{ "Length", IntegerType, TRUE, 32 }, \
					{ "DisplayLen", IntegerType, TRUE, 32 } }
					
		return specs
	end
	
	override function Assoc DefUpdateSubclass( \
		Object		prgCtx, \
		Assoc		updateInfo )
		
		Dynamic		temp
		Integer		i	
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Assoc		defAssoc = updateInfo.DefAssoc
		Boolean		ok = TRUE
		Dynamic		request = updateInfo.Request
		
		
		if IsFeature( request, 'AttrLength' )
			defAssoc.Length = request.AttrLength
		else
			defAssoc.Length = 50
		end
		
		if IsFeature( request, 'AttrDisplayLen' )
			defAssoc.DisplayLen = request.AttrDisplayLen
		else
			defAssoc.DisplayLen = 50
		end
		
		if IsFeature( request, 'Template' )
			defAssoc.Template = request.Template
		else
			defAssoc.Template = ""
		end
		
		if IsFeature( request, 'SeqNoFullLength' )
			defAssoc.SeqNoFullLength = request.SeqNoFullLength
		else
			defAssoc.SeqNoFullLength = 0
		end
		
		if( IsFeature( request, 'SequenceNumAttribute' ) )	
			defAssoc.SequenceNumAttribute = Str.StringToValue( request.SequenceNumAttribute )
		end	
		
		if( IsFeature( request, 'SubdrawingAttribute' ) )
			defAssoc.SubdrawingAttribute = Str.StringToValue( request.SubdrawingAttribute )
		end
		
		if( IsFeature( request, 'AttributeList' ) )
			temp = Str.StringToValue( request.AttributeList )
			
			RecArray	myRecArray = RecArray.Create( { "ID", "Name", "Key", "SetID", "Type", "DictAttribute" } )
			
			for i = 1 to Length( temp )
			
				// Exclude Sequence Number and SubDrawing Code attributes
				if defAssoc.SequenceNumAttribute[2] != temp[ i ][1] && defAssoc.SubdrawingAttribute[2] != temp[ i ][1]
					RecArray.AddRecord( myRecArray, temp[ i ] )
				end
			end
		
			defAssoc.AttributeList = myRecArray
		end
		
		if IsFeature( request, 'RetainSequenceSetting' ) && (request.RetainSequenceSetting == '1'  or str.lower(request.RetainSequenceSetting) =='on')
			defAssoc.RetainSequenceSetting = True
		else
			defAssoc.RetainSequenceSetting = False
		end
		
		if IsFeature( request, 'ChangeNodeName' ) && (request.ChangeNodeName == '1'  or str.lower(request.ChangeNodeName) =='on')
			defAssoc.ChangeNodeName = True
		else
			defAssoc.ChangeNodeName = False
		end
		
		// PogodK [22.05.2018]
		if IsFeature( request, 'SubdrawingAutoGenerate' ) && (request.SubdrawingAutoGenerate == '1'  or str.lower(request.SubdrawingAutoGenerate) =='on')
			defAssoc.SubdrawingAutoGenerate = True
		else
			defAssoc.SubdrawingAutoGenerate = False
		end
		
		// PogodK [15.07.2018]
		if IsFeature( request, 'UseOnlyMaxToGenerateSequenceNo' ) && (request.UseOnlyMaxToGenerateSequenceNo == '1'  or str.lower(request.UseOnlyMaxToGenerateSequenceNo) =='on')
			defAssoc.UseOnlyMaxToGenerateSequenceNo = True
		else
			defAssoc.UseOnlyMaxToGenerateSequenceNo = False
		end
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	override function Assoc ValueToDBValueSubclass( \
			Object		prgCtx, \
			Assoc		defAssoc, \
			Dynamic		value )
		
		Assoc		rtnval
		Dynamic		dbValue
		Dynamic		apiError
		Integer		dbType
		String		errMsg
		
		Boolean		ok = TRUE
		
		
		dbValue = value
		dbType = StringType
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
			
			rtnval.DBValue = dbValue
			rtnval.DBType = dbType
		end
		
		return rtnval
	end
	
	override function Dynamic XmlStringToValue ( String strValue )
	
		// Content Server stores all 'empty' attribute values as NULL in the database
		// So it doesn't matter if the incoming XML string represents an undefined attribute value or value with no length
		if ( IsDefined( strValue ) && Length( strValue ) == 0 )
			return UNDEFINED
		else
			return strValue
		end
	end

end