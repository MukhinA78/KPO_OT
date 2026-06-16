package PAWDATTRIBUTES::MetaDataCallback

public object CONAttributesMetaDataCallback inherits INDEXLIBRARY::MetaDataCallback
	
	override	Boolean	fEnabled = true
	
	override function Assoc Registration()
		Assoc	a
		a.include = TRUE
		a.applTypes = {}
		a.nodetypes = {848}
		if isDefined( $ELSEARCH )
			a = .ExcludeELTypes( a )
		end
		return a
	end
	
	override function Assoc Execute( Object prgCtx, \
									 DAPINODE wkspNode, \
									 DAPIVERSION 	version = Undefined, \
									 Assoc 			dataPkg = Undefined )
		
		Assoc 		retVal, attrsID, mCats
		Dynamic 	apiError, result, res, parentNode, rec, cRet, cl, classif, item, cat, curCatDef, attr
		List		allCats, attrs, valueList
		String		errMsg, metaString = '', attrName
		Integer		versionNum
		Boolean		ok = TRUE, isCON = FALSE
		
		if ( IsNotError( version ) && IsDefined( version ) )
			versionNum = version.pNumber
		else
			versionNum = wkspNode.pVersionNum
		end
		// check for node is CON
		if IsDefined( wkspNode )
			if ( wkspNode.pSubType ==  848 )
				cRet = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'PAWDGLOBALSETTINGS' )
				if IsNotError( cRet ) && IsDefined( cRet )
					if IsFeature( cRet, 'classCON' ) && IsDefined( cRet.classCON )
						classif = $Doctemplates.Util.GetClassifications( prgCtx, wkspNode, TRUE )
						if ( classif.ok )
							for cl in classif.data
								if ( cl.pID == cRet.classCON )
									isCON = TRUE
								end
							end
						end
					end
				end
			end
		end
		
		if ( isCON )
			// find CON parent
			//res = $otsapwksp.WorkspaceStructureInfo.ListParentNodes( prgCtx, wkspNode.pID, {} )
			res = $otsapwksp.Utils.ListRelationships( prgCtx, wkspNode.pID, {}, TRUE, FALSE )
			if ( res.ok ) &&  Length( res.Contents ) > 0
				for item in res.Contents
					parentNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, item.DataID )
					if IsNotError( parentNode ) && IsDefined( parentNode ) && $PAWDATTRIBUTES.Utils.isDocumentCOC ( prgCtx, parentNode )
					
						result = $LLIApi.AttrUtil.GetValuesForIndexing( prgCtx, parentNode.pID, parentNode.pVERSIONNUM, 'Attr' )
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
							for rec in result.records
								valueList = {}
								if ( rec.Name in attrs )
									if( rec.Value && rec.Value > 0 && IsDefined( wkspNode.pVERSIONNUM ) )
					 					String	sqlStr =	"select [RecID] from [PMEDocDictList] where DocID=" + Str.String( rec.Value ) + \
					 									" and CatID=" + Str.String( rec.CatID ) + \
					 									" and AttrID=" + Str.String( attrsID.( rec.Name ) ) + \
					 									" and Version=" + Str.String( versionNum )  + \// node.pVERSIONNUM
					 									" and [RecID] is not null and [RecID] != ''"
					 					Dynamic valData, dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
					 					if( dbRes.ok && Length( dbRes.data ) > 0 )
					 						for valData in dbRes.data 
					 							valueList = List.SetAdd( valueList, valData.RecID )
					 						end
					 					end
					 				end
					 				metaString += $IndexObject.IndexObjectUtils.MetaString( rec.Name + '_CON', rec.Value,  dataPkg )
					 				metaString += $IndexObject.IndexObjectUtils.MetaString( rec.Name + '_CON', valueList,  dataPkg )
								else
									metaString += $IndexObject.IndexObjectUtils.MetaString( rec.Name + '_CON', rec.Value,  dataPkg )
								end
								
							end
							break // no any processing
						end	
					end
				end
			end
		end
		
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.metaString = ''
		end
		
		return retVal
	end
	
	private function void _Test()
		Dynamic prgCtx = $Doctemplates.Util.getPrgCtx()
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, 1943925 )
		.Execute(prgCtx,node )
	end
end
