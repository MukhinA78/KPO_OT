package PAWDPATCHES

public object CastomisationRegMetaDataCallback inherits INDEXLIBRARY::MetaDataCallback
	override	Boolean	fEnabled = TRUE
	
	override function Assoc Execute( Object prgCtx, \
							DAPINODE node, \
							DAPIVERSION 	version = Undefined,\
							Assoc 			dataPkg = Undefined )
		
		Assoc 		retVal, result, mCats, curCatDef, attrsID
		Integer		versionNum
		Dynamic 	apiError, cat, rec, attr
		String		errMsg, attrName, metaString = ''
		List		allCats, attrs, valueList
		
		Boolean		ok = TRUE
		
		attrsID = Assoc.CreateAssoc();
		if ( IsNotError( version ) && IsDefined( version ) )
			versionNum = version.pNumber
		else	
			versionNum = node.pVersionNum
		end
		
		result = $LLIApi.AttrUtil.GetValuesForIndexing( prgCtx, node.pID, versionNum, 'Attr' )
		
		if ( ! result.ok )
			ok = FALSE
			retVal = result
		else
			
			Dynamic		settings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'castomisationSearchSettings' )
			List		settingsData = {}
			if( IsNotError( settings ) )
				settings = Str.StringToValue( settings )
				for attr in settings
					String aName = 'Attr_' + Str.String( attr.category ) + '_' + Str.String( attr.attribute )
					settingsData = List.setAdd( settingsData, aName )
				end
			end
			allCats = Assoc.Keys( result.Categories )
			for cat in allCats
				for rec in result.records
					if ( rec.CatID == cat )
						mCats.(cat) = Assoc.CreateAssoc()
						mCats.(cat).CatID = cat
						mCats.(cat).CatVer = rec.CatVerNum
						break
					end
				end
				
				if !IsFeature( mCats, cat )
					continue
				end
				
				curCatDef = $LLIApi.AttrUtil.AttrDefGet( prgCtx, mCats.(cat).CatID, mCats.(cat).CatVer )
				
				if ( curCatDef.ok )
					for attr in curCatDef.Definition.Children
						if 'Attr_' + Str.String( mCats.(cat).CatID ) + '_' + Str.String( attr.ID ) in settingsData	
							attrName = 'Attr_' + Str.String( mCats.(cat).CatID ) + '_' + Str.String( attr.ID )
							attrs = List.SetAdd( attrs, attrName )
							attrsID.( attrName ) = attr.ID
						end
					end
				else
					ok = FALSE
					errMsg = curCatDef.errMsg
					apiError = curCatDef.apiError
					break
				end
			end
			
			if ( ok )
				for rec in result.records
					valueList = {};	
					if ( rec.Name in attrs )
						Dynamic	s = rec.Value
						
						if ( Type( rec.value ) == StringType )
							s = Str.ReplaceAll( s, Str.Ascii( 47 ), '_'  )
							s = Str.ReplaceAll( s, Str.Ascii( 92 ), '_'  )
							s = Str.ReplaceAll( s, '-', '_'  )
						end
						valueList = List.setAdd( valueList, s )
						metaString += $IndexObject.IndexObjectUtils.MetaString( rec.Name, valueList, dataPkg )
					end
				end
			end
		end
		 
		retVal.metaString = metaString
		
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.metaString = ''
		end
		
		return retVal
	end
	
	override function Assoc Registration()
		Assoc	a
		
		a.include = TRUE
		a.applTypes = {}
		a.nodetypes = {144, 0}
		
		if isDefined( $ELSEARCH )
			a = .ExcludeELTypes( a )
		end
		
		return a
	end
end
