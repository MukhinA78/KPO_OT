package KPOHR::SPDWizard

public object SelectEmployeeFromPAS inherits SPDWIZARD::WizardHandler
	override	Boolean	fEnabled = TRUE
	override	String	fName = "Select Employee from PAS"
	override	Integer	fStepID = 4
	override	Dynamic	fSubtype = 848
	override	String	fWebScript = "SelectEmployeeFromPAS.html"
				Assoc 	fSettings
				Dynamic fPersonID = Undefined
	override	Boolean	fIsFinishButtonActive = FALSE
	override	String	fActiveIcon = "add-user.png"
	override	String	fInactiveIcon = "add-user-inactive.png"
	
	override function Boolean IsEnabled(\
				Integer		subtype,\
				Dynamic		request )
		
		assoc settings = $KPOHR.SettingsUtils.getOldDataMigrateSettings( $sscommon.Utils.GetAdminPrgCtx() )
		if settings.ok
			if IsFeature(settings.data, "dstFolder_ID") && IsDefined(settings.data.dstFolder_ID)
				if 	Str.StringToInteger( settings.data.dstFolder_ID ) == request.parentID
					.fSettings = settings.data
					return true
				end
			end
		end
		return false
	
	end
	
	override function Assoc _SubclassReadDataForStep( 
		Object prgCtx, 
		Assoc cacheAssoc, 
		Dynamic request, 
		Dynamic response )
		
		Assoc 	rtnVal
		Boolean ok = TRUE
		String	errMsg
		List	fieldNames
		String	name
		
		// Modify the response assoc here...
		Assoc data = response.data
		
		._SubclassReadDataForStepPre( prgCtx, cacheAssoc, request, response, data )
		
		fieldNames = Assoc.Keys( cacheAssoc )
		
		for name in fieldNames
		
			data.( name ) = cacheAssoc.( name )
		
		end
		
		._SubclassReadDataForStepPost( prgCtx, cacheAssoc, request, response, data )
		
		rtnVal.ok = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.data = data
		
		return rtnVal
	
	end

	override function Assoc _SubclassSaveStep( Object prgCtx, Dynamic request, Dynamic response )
		
		Assoc 	rtnVal
		boolean ok = true
		String	errMsg
		//Assoc stepAssoc
		
		Assoc cacheAssoc = response.cacheAssoc
		
		Frame f = .GetCategoryFrameFromCache(prgCtx, cacheAssoc)
		
		if IsDefined(f)
			
			Assoc settings = .fSettings
			.setAttrValues(prgCtx, f, Str.StringToInteger(request.PersonID), settings)
			
			if ( ok	)
				cacheAssoc = .SetValueToCacheAssoc( cacheAssoc, "CategoryFrame", f )
				cacheAssoc = .SetValueToCacheAssoc( cacheAssoc, "PersonID", Str.StringToInteger(request.PersonID))
			end
		else
			ok = false
			errMsg = "Category Frame not found in the Wizard Cache"
		end
		
		rtnVal.ok = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.cacheAssoc = cacheAssoc
		
		return rtnVal
	end
	
	override function Dynamic GetValueFromCacheAssoc( \
		Assoc 		cacheAssoc, \
		Dynamic 	key, \
		Dynamic 	defaultValue = Undefined )
	
		Dynamic		retVal
		
		retVal = $DocTemplates.Util.GetValueFromCacheAssoc( cacheAssoc, key, defaultValue )
		
		return retVal
	end
	
	override function Assoc SetValueToCacheAssoc( \
		Assoc		cacheAssoc, \
		Dynamic		key, \
		Dynamic 	value )
		
		cacheAssoc = $DocTemplates.Util.SetValueToCacheAssoc( cacheAssoc, key, value )
		
		return cacheAssoc
	end
	
	function assoc setAttrValues(object prgCtx, Frame f, Integer PersonID, assoc settings)
		Assoc retVal = Assoc{"ok":true,"errMsg":Undefined}
		integer PersonAttrID = settings.srcKeyPersonAttrID
		//integer PersonFullNameFieldID = settings.srcKeyPersonFullNameID
		//FIO
		/*
		dynamic recordValue = $KPOHR.MigrateUtils.getDictionaryRecordValue( prgCtx, 47000, PersonFullNameFieldID, PersonID )
		
		if( isNotError( recordValue ) && isDefined( recordValue ) )
			assoc values = $KPOHR.MigrateUtils.parseFIO(recordValue)
			$SSCOMMON.Utils.SetAttrValue(f, settings.dstCategoryID, settings.dstFirstNameAttrID, values.firstName)
			$SSCOMMON.Utils.SetAttrValue(f, settings.dstCategoryID, settings.dstLastNameAttrID, values.lastName)
			$SSCOMMON.Utils.SetAttrValue(f, settings.dstCategoryID, settings.dstPatronymicAttrID, values.patronymic)			
		end	
		*/
		//other Person fields
		
		list	settingsAttrsMap = settings.attrsMap
		integer i = 1
		for( i = 1; i <= Length( settingsAttrsMap ); i+=1 )
			dynamic at = settingsAttrsMap[ i ]
			if at.srcAttrID == PersonAttrID //we need only PersonID fields
				
				assoc newData = $KPOHR.MigrateUtils.updateAttrValue( prgCtx, {PersonID}, {}, at )
				//neededWSAttrMap.( at.dstAttrID ) = at
				if( newData.ok && newData.values )
					// if new values is not empty
					if( newData.values && newData.values[1] )
						$SSCOMMON.Utils.SetAttrValue(f, settings.dstCategoryID, at.dstAttrID, newData.values[1])
					end
				end
			end
		end
		
		return retVal
	end

end
