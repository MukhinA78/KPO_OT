package KPODICTIONARIES::MetaDataCallback

// Indexing of "Multiple choice dictionaries" attributes
public object MDictAttributeMetadataCallback inherits INDEXLIBRARY::MetaDataCallback
	
	override	Boolean	fEnabled = true
	public 		String	fLogFile = "C:\OPENTEXT\logs\IndexingMultiDictAttr\"
	
	override function Assoc Execute(Object prgCtx, DAPINODE node, DAPIVERSION version = Undefined, Assoc dataPkg = Undefined)
		
		Assoc		retVal, result, mCats, curCatDef, attrsID
		Integer		versionNum
		Dynamic		apiError, cat, rec, attr
		String		errMsg, attrName
		List		allCats, attrs, valueList
		
		Boolean		ok = TRUE
		
		retVal.metaString = ''
		attrsID = Assoc.CreateAssoc();
		String logFile = .fLogFile + 'UserID_' + Str.String(prgCtx.GetUserID()) + '.txt'
		//
		Boolean logingIsEnable = false
		//
		if (IsNotError(version) && IsDefined(version))
			versionNum = version.pNumber
		else
			versionNum = node.pVersionNum
		end
		
		result = $LLIApi.AttrUtil.GetValuesForIndexing(prgCtx, node.pID, versionNum, 'Attr')
		if (result.ok)
			allCats = Assoc.Keys(result.Categories)
			ok = false
			for cat in allCats
				
				for rec in result.records
					
					if (rec.CatID == cat)
						mCats.(cat) = Assoc.CreateAssoc()
						mCats.(cat).CatID = cat
						mCats.(cat).CatVer = rec.CatVerNum
						break
					end
				end
				if !IsFeature(mCats, cat)
					continue
				end
				curCatDef = $LLIApi.AttrUtil.AttrDefGet(prgCtx, mCats.(cat).CatID, mCats.(cat).CatVer)
				if (curCatDef.ok)
					for attr in curCatDef.Definition.Children
						
						if (attr.Type == 620 || attr.Type == 621)
							
							attrName = 'Attr_' + Str.String(mCats.(cat).CatID) + '_' + Str.String(attr.ID)
							attrs = List.SetAdd(attrs, attrName)
							attrsID.(attrName) = attr.ID
						end
					end
				end
			end
			if (Length(attrs) > 0)
				for rec in result.records
					
					if (rec.Name in attrs)
						
						if (logingIsEnable)
							
							$KPODICTIONARIES.Utils.LogToFile(str.format(" >>>> Stat indexing for node (ID=%1, AttrID=%2, CatID=%3)", node.pID, attrsID.(rec.Name), rec.CatID), logFile)
						end
						if (rec.Value && rec.Value > 0 && IsDefined(node.pVERSIONNUM))
							List	keys
							String	sqlStr, innerTableName
							Dynamic MultiDictRegionsIndexingSettings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PMEDOCSDICTIONARYS', 'MultiDictRegionsIndexingSettings')
							Dynamic attrIndexSetting
							
							// Here there is a test of the availability 
							// of the ability to build additional search regions 
							// for specific fields of the table that serves as 
							// a data source for an attribute.
							
							if (MultiDictRegionsIndexingSettings && 
								isFeature(MultiDictRegionsIndexingSettings, rec.CatID) &&
								isFeature(MultiDictRegionsIndexingSettings.(rec.CatID), attrsID.(rec.Name)))
								keys = Assoc.keys(MultiDictRegionsIndexingSettings.(rec.CatID).(attrsID.(rec.Name)))
								innerTableName = MultiDictRegionsIndexingSettings.(rec.CatID).(attrsID.(rec.Name)).(keys[1]).tableName
								attrIndexSetting = MultiDictRegionsIndexingSettings.(rec.CatID).(attrsID.(rec.Name))
							end
							
							if (Length(keys) > 0 && innerTableName)
								string itPK = MultiDictRegionsIndexingSettings.(rec.CatID).(attrsID.(rec.Name)).(keys[1]).tablePK
								sqlStr = "select dl.[RecordID] RecID, it.* from [KPO_MDicts_Values] dl " + \
								"inner join " + innerTableName + " it on it." + itPK + " = dl.RecordID " + \
								"where dl.[Value]=" + Str.String(rec.Value) + \
									" and dl.[RecordID] is not null and dl.[RecordID] != ''"
							else 
								sqlStr = "select dl.[RecordID] RecID from [KPO_MDicts_Values] dl " + \
								"where dl.[Value]=" + Str.String(rec.Value) + \
									" and dl.[RecordID] is not null and dl.[RecordID] != ''"
							end
							
							Dynamic valData, dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
							Dynamic metaStr
							Integer t, k
							Assoc	keysData
							if (dbRes.ok)
								valueList = {}
								t = 1
								for valData in dbRes.data 
									valueList = List.SetAdd(valueList, valData.RecID)
									for(k = 1; k<=Length(keys); k+=1)
										if (innerTableName)
											if (!isFeature(keysData, keys[k]))
												keysData.(keys[k]) = {}
											end
											keysData.(keys[k]) = list.setAdd(keysData.(keys[k]), valData.(keys[k]))
										end
									end
								end
								// We replace the standard region (in any case), since it stores the identifier in the service table
								if (logingIsEnable) 
									
									$KPODICTIONARIES.Utils.LogToFile(str.format("Try insert new value to region  (value = %1) for node (ID=%2, AttrID=%3, CatID=%4)", str.string(valueList), node.pID, attrsID.(rec.Name), rec.CatID), logFile)
								end
								
								if (Length(keys) > 0 && innerTableName)
									for(k = 1; k<=Length(keys); k+=1) 
										string newRegName = rec.Name + "_" +attrIndexSetting.(keys[k]).postfix
										Dynamic newRegValues = keysData.(keys[k])
										$IndexObject.IndexObjectUtils.MetaString(newRegName, newRegValues, dataPkg)
									end
								end
								//$IndexObject.IndexObjectUtils.MetaString(rec.Name, rec.Value, dataPkg)
								
								for metaStr in $IndexObject.fMetaStringList
									/*
									 * from Understanding Search Engine 16.2 doc:
									 * Region Size Attribute
									 * There is a reserved region attribute that can be used to specify the size 
									 * of a region in bytes, the otb (OpenText Bytes) region. 
									 * This attribute can be supplied on any region, and is used to prevent forgery 
									 * or corruption of region data. If this attribute is present, 
									 * then the Index Engine requires that the size of the region must match 
									 * the provided otb value, measured in bytes (not UTF8 characters).
									 * Content Server first began using otb protection for regions 
									 * generated by Document Conversion Server in September 2016, 
									 * and for regions provided by Content Server metadata in December 2016.
									 * The otb attribute is never stored in the index. 
									 * There is a search.ini setting that will disable this capability,
									 * which will ignore the otb value. In the [Dataflow_] section: IgnoreOTBAttribute=true
									 */
									Integer byteLength = Str.ByteLength(Str.String($IndexObject.fMetaStringList[t+1]))
									String byteAttribute = Str.Format(' otb="%1"', byteLength)
									String multiAttrMetaTag = Str.Format("<%1%2>", rec.Name, byteAttribute)
									
									if (metaStr == multiAttrMetaTag)
										
										String regionValue = ""
										if (Length(valueList) > 0)
											regionValue = Str.Format("[%1]", Str.Join(valueList, " "))
										end
										
										$IndexObject.fMetaStringList[t+1] = regionValue
										
										byteLength = Str.ByteLength(regionValue)
										byteAttribute = Str.Format(' otb="%1"', byteLength)
										$IndexObject.fMetaStringList[t] = Str.Format("<%1%2>", rec.Name, byteAttribute)
										
										if (IsDefined(dataPkg) && IsDefined(dataPkg.regionData) && IsFeature(dataPkg.regionData, rec.Name))
											dataPkg.regionData.(rec.Name) = valueList
											if (logingIsEnable)
												
												$KPODICTIONARIES.Utils.LogToFile(str.format("value(%1) successfuly added to region [%2], regionValue=(%3) for node (ID=%4, AttrID=%5, CatID=%6)", str.string(valueList), rec.Name, regionValue, node.pID, attrsID.(rec.Name), rec.CatID), logFile)
											end
										end
										break
									end
									t += 1
								end
							else
								if (logingIsEnable)
									
									$KPODICTIONARIES.Utils.LogToFile(dbRes.errMsg, logFile)
								end
							end
						end
						if (logingIsEnable)
							
							$KPODICTIONARIES.Utils.LogToFile(str.format(" <<<< End indexing for node (ID=%1, AttrID=%2, CatID=%3)", node.pID, attrsID.(rec.Name), rec.CatID), logFile)
						end	
					end
				end
			end
		end
		
		if (IsUndefined(retVal.ok))
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
		end
		
		return retVal
	end
	
	private function void _Test()
		Dynamic prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		DAPINODE node = DAPI.GetNodeByID(prgCtx.DSession().fSession, 9711189)
		DAPI.TouchNode(node)
	end
	
	override function Assoc Registration()
		
		Assoc	a
		a.include = TRUE
		a.applTypes = {}
		a.nodetypes = {848, 144, 136, 0, 31066}
		
		if isDefined($ELSEARCH)
			
			a = .ExcludeELTypes(a)
		end
		return a
	end
end