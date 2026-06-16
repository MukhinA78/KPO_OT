package PAWDATTRIBUTES

// Колбек индексирования активностей внутри Business Workspace
// К поисковым регионам активностей добавляет поисковые регионы категорий родительской Business Workspace
public object ActivityRegionsMetadataCallback inherits INDEXLIBRARY::MetaDataCallback

	override	Boolean	fEnabled = TRUE

	override function Assoc Registration()
			
		Assoc	a
		
		a.include = TRUE
		a.applTypes = {}
		a.nodetypes = {$ApplTypeDocument, $ApplTypeCompoundDoc}
		
		if isDefined( $ELSEARCH )
			a = .ExcludeELTypes( a )
		end
		
		return a
	end
	
	override function Assoc Execute( Object prgCtx, DAPINODE node, DAPIVERSION version = Undefined,	Assoc dataPkg = Undefined )
	
		Assoc 		retVal, attrsID, mCats
		Dynamic 	result, wkspNode, rec, cRet, cl, clssif, cat, curCatDef, attr
		String		attrName
		Integer		category
		List		allCats, attrs, valueList
		Boolean		ok = TRUE, isPWD = FALSE
		
		wkspNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, node.pVolumeID )
		
		if IsNotError( wkspNode ) && IsDefined( wkspNode )
		
			if ( wkspNode.pSubType <>  848 )
			
				isPWD = FALSE
			else
				
				cRet = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
				
				if IsNotError( cRet ) && IsDefined( cRet )
					
					if IsFeature( cRet, 'classMain' ) && IsDefined( cRet.classMain )
						
						clssif = $Doctemplates.Util.GetClassifications( prgCtx, wkspNode, TRUE )
						
						if ( clssif.ok )
							
							for cl in clssif.data
							
								if ( cl.pID == cRet.classMain )
									
									isPWD = TRUE
								end
							end
						end
					end
				end
			end
		else
			isPWD = false
		end
		
		if ( isPWD )
		
			result = $LLIApi.AttrUtil.GetValuesForIndexing( prgCtx, wkspNode.pID, wkspNode.pVERSIONNUM, 'Attr' )
			
			if ( ! result.ok )
				ok = FALSE
				retVal = result
			else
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
							if ( attr.Type == 620 )
								attrName = 'Attr_' + Str.String( mCats.(cat).CatID ) + '_' + Str.String( attr.ID )
								attrs = List.SetAdd( attrs, attrName )
								attrsID.( attrName ) = attr.ID
							end
						end
					end
				end
				
				// Для документов регионы с категориями родительского Business Workspace не добавляем, так как они добавятся стандартным колбеком IndexBusinessWorkspaceDocuments
				if (node.pSUBTYPE != $ApplTypeDocument)
					for category in Assoc.Keys( result.Categories )	
						$IndexObject.IndexObjectUtils.MetaString( 'OTDCategory', category )
					end
				end
				
				for rec in result.Records
					valueList = {}
					if ( rec.Name in attrs )
						if( rec.Value && rec.Value > 0 && IsDefined( node.pVERSIONNUM ) )
		 					String	sqlStr =	"select [RecID] from [PMEDocDictList] where DocID=" + Str.String( rec.Value ) + \
		 									" and CatID=" + Str.String( rec.CatID ) + \
		 									" and AttrID=" + Str.String( attrsID.( rec.Name ) ) + \
		 									" and Version=1"  + \ //1 - потому что при индексации получаем атрибуты BWS
		 									" and [RecID] is not null and [RecID] != ''"
		 									
		 					Dynamic dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		 					if( dbRes.ok && Length( dbRes.data ) > 0 )
		 						Dynamic valData 
		 						for valData in dbRes.data
		 							valueList = List.SetAdd( valueList, valData.RecID )
		 						end
		 					end
		 				end
		 				
		 				$IndexObject.IndexObjectUtils.MetaString( rec.Name, valueList, dataPkg )
					end
					
					// Для документов не добавляем остальные регионы, так как они добавятся стандартным колбеком IndexBusinessWorkspaceDocuments
					if (node.pSUBTYPE != $ApplTypeDocument)
						$IndexObject.IndexObjectUtils.MetaString( rec.Name, rec.Value, dataPkg )
					end
				end
			end
		end
		
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
		end
		
		return retVal
	end
end