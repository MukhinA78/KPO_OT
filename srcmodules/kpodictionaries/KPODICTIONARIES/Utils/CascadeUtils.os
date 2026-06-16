package KPODICTIONARIES::Utils

public object CascadeUtils inherits KPODICTIONARIES::Root
	
	public function assoc getPrimaryDicts(object prgCtx = $SSCOMMON.Utils.getAdminPrgCtx(), integer DictID = 16)
		
		string sqlStm = str.format("select * from [KPO_MainDictsForFilters] where [SecondaryDictID]=%1 order by [Order] asc", DictID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm, true)
		return res
	end
	
	public function assoc getSecondaryDicts(object prgCtx = $SSCOMMON.Utils.getAdminPrgCtx(), integer DictID = 17)
		
		string sqlStm = str.format("select * from [KPO_MainDictsForFilters] where [PrimaryDictID]=%1 order by [Order] asc", DictID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm, true)
		return res
	end
	
	public function	assoc getSecondaryDictsHeaderData(Object prgCtx, integer primaryDictID)
		
		string currentLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		string sqlStm =	"select distinct md.SecondaryDictID ID, n1.DictName Name from [KPO_MainDictsForFilters] md " +
						" inner join PMEDocs_DictNames n on n.ID = md.PrimaryDictID and n.languageCode=N'%2' " +
						" left join PMEDocs_DictNames n1 on n1.ID = md.SecondaryDictID" +
						" where md.PrimaryDictID = %1"
		sqlStm = str.format(sqlStm, primaryDictID, currentLocale)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm, true)
		return res
	end
	
	public function	assoc GetCascadeClearAttrSQL(Object prgCtx, Dynamic cascadeAttrsParemeters)
		
		string sqlStm = "", whereStrRes = "", currentLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		dynamic p
		integer m, i, j, k
		string _type
		integer lengthParameters = Length(cascadeAttrsParemeters)
		for (m = 1; m <= lengthParameters; m+=1)
			p = cascadeAttrsParemeters[ m ]
			if (!p.primaryValueData.value)
				
				continue
			end
			
			_type = p.primaryValueData.type
			
			assoc	prAttrsData = $KPODICTIONARIES.Utils.GetCurrentDictionaryAttrs(prgCtx, p.primaryDictID),
			seAttrsData = $KPODICTIONARIES.Utils.GetCurrentDictionaryAttrs(prgCtx, p.secondaryDictID),
			filtersData = .GetFiltersForPrimary(prgCtx, p.primaryDictID),
			prDictHeader = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, p.primaryDictID),
			seDictHeader = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, p.secondaryDictID)
			
			if (!prAttrsData.ok)
				
				return prAttrsData
			end
			if (!seAttrsData.ok)
				
				return seAttrsData
			end
			if (!filtersData.ok)
				
				return filtersData
			end
			if (!prDictHeader.ok)
				
				return prDictHeader
			end
			if (!seDictHeader.ok)
				
				return seDictHeader
			end
			
			string	prTableName = prDictHeader.dictHeader.(currentLocale).TableName,
					prPk = prDictHeader.dictHeader.(currentLocale).pK,
					seTableName = seDictHeader.dictHeader.(currentLocale).TableName,
					sePk = seDictHeader.dictHeader.(currentLocale).pK,
					whereStr,
					sqlGetPrRecords
			if (_type == 'cascadeAttribute')
				
				sqlGetPrRecords = str.format("select * from [%1] where [%2] = %3", prTableName, prPk, p.primaryValueData.value)
			else
				
				sqlGetPrRecords = str.format(
					"select * from [%1] t " +
					"inner join [KPO_MDicts_Values] v on v.[RecordID] = t.[%2] and v.Value = %3 ",
					prTableName, prPk, p.primaryValueData.value)
			end
			
			if (sqlStm == "")
				
				sqlStm = str.format("select se.[%2] from [%1] se ", seTableName, sePk)
			end
			
			assoc prRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetPrRecords, false)
			if (!prRes.ok)
				
				return prRes
			end
			integer r
			string whereStr_p2 = ""
			for (r = 1; r<=length(prRes.data); r+=1)
				
				record prValueRecord = prRes.data[ r ]
				string whereStr_p1 = ""
				for (i = 1; i<=length(filtersData.data); i+=1)
					
					record filter = filtersData.data[ i ]
					for (j = 1; j<=length(prAttrsData.value); j+=1)
						record prAttr = prAttrsData.value[ j ]
						if (filter.PrimaryAttributeID != prAttr.ID)
							
							continue
						end
						for  (k = 1; k<=length(seAttrsData.value); k+=1)
							
							record seAttr = seAttrsData.value[ k ]
							if (filter.SecondaryAttributeID != seAttr.ID)
								continue
							end
							string condition = ""
							switch filter.condition
								case "equal"
									condition = " = "
								end
								case "noequal"
									condition = " != "
								end
								case "more"
									condition = " > "
								end
								case "less"
									condition = " < "
								end
								case "moreOrEqual"
									condition = " >= "
								end
								case "lessOrEqual"
									condition = " <= "
								end
								case "like"
									condition = "like"
								end
							end
							
							if (condition == "like")
								
								whereStr_p1 += str.format(" se.[%1] %2(N'%%%3%%') ", seAttr.InternalAttrName, condition, prValueRecord.(prAttr.InternalAttrName))
							else
								if (prAttr.AttrType == 'Integer')
									
									whereStr_p1 += str.format(" se.[%1] %2 %3 ", seAttr.InternalAttrName, condition, prValueRecord.(prAttr.InternalAttrName))
								else
									
									whereStr_p1 += str.format(" se.[%1] %2 N'%3' ", seAttr.InternalAttrName, condition, prValueRecord.(prAttr.InternalAttrName))
								end
							end
							
							if (filter.AndOr && i < length(filtersData.data))
								if (filtersData.data[ i ].SecondaryDictID == filtersData.data[ i + 1 ].SecondaryDictID)
									whereStr_p1 = whereStr_p1  + str.format(" %1 ", filter.AndOr)
								end
							end
						end
					end
				end
				if (whereStr_p1 != "")
					
					if (whereStr_p2 != "")
						
						whereStr_p2 = whereStr_p2 + " or (" + whereStr_p1 + ")"
					else
						
						whereStr_p2 = whereStr_p2 + " (" + whereStr_p1 + ")"
					end
				end
			end // for r //records
			
			if (whereStr == "")
				
				whereStr = whereStr + whereStr_p2
			else
				
				whereStr = whereStr + " or " + whereStr_p2
			end
			if (whereStr == "")
				
				whereStr = " 1=1 "
			end
			if (whereStrRes != "")
				
				whereStrRes = whereStrRes + ' ' + cascadeAttrsParemeters[ m - 1 ].AndOr + ' ' + '(' + whereStr + ')'
			else
				whereStrRes = whereStrRes + '(' + whereStr + ')'
			end
			
			//if (m < Length(cascadeAttrsParemeters))
			//	whereStrRes = whereStrRes + ' ' + p.AndOr + ' '
			//end
			
		end
		if (whereStrRes != "")
			
			sqlStm = sqlStm + " where " + whereStrRes
		end
		
		return assoc{"ok":true, "data":sqlStm}
	end
	
	public function	assoc GetCascadeAttrSQL(Object prgCtx, list cascadeAttrsParemeters)
		
		string sqlStm = "", whereStrRes = "", currentLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		dynamic p
		integer m, i, j, k
		string _type
		for p in cascadeAttrsParemeters
			
			if (!p.primaryValueData.value)
				
				continue
			end
			_type = p.primaryValueData.type
			
			assoc	prAttrsData = $KPODICTIONARIES.Utils.GetCurrentDictionaryAttrs(prgCtx, p.primaryDictID),
			seAttrsData = $KPODICTIONARIES.Utils.GetCurrentDictionaryAttrs(prgCtx, p.secondaryDictID),
			filtersData = .GetFiltersForPrimary(prgCtx, p.primaryDictID),
			prDictHeader = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, p.primaryDictID),
			seDictHeader = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, p.secondaryDictID)
			if (!prAttrsData.ok)
				
				return prAttrsData
			end
			if (!seAttrsData.ok)
				
				return seAttrsData
			end
			if (!filtersData.ok)
				
				return filtersData
			end
			if (!prDictHeader.ok)
				
				return prDictHeader
			end
			if (!seDictHeader.ok)
				
				return seDictHeader
			end
			
			string	prTableName = prDictHeader.dictHeader.(currentLocale).TableName,
					prPk = prDictHeader.dictHeader.(currentLocale).pK,
					seTableName = seDictHeader.dictHeader.(currentLocale).TableName,
					//sePk = seDictHeader.dictHeader.(currentLocale).pK,
					whereStr,
					sqlGetPrRecords
			if (_type == 'cascadeAttribute')
				
				sqlGetPrRecords = str.format("select * from [%1] where [%2] = %3", prTableName, prPk, p.primaryValueData.value)
			else
				sqlGetPrRecords = str.format(
					"select * from [%1] t " +
					"inner join [KPO_MDicts_Values] v on v.[RecordID] = t.[%2] and v.Value = %3 ",
					prTableName, prPk, p.primaryValueData.value)
			end
			
			if (sqlStm == "")
				
				sqlStm = str.format("select se.* from [%1] se ", seTableName)
			end
			
			assoc prRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetPrRecords, false)
			if (!prRes.ok)
				
				return prRes
			end
			integer r
			string whereStr_p2 = ""
			// Go throught all main dictionaries
			for (r = 1; r<=length(prRes.data); r+=1)
				
				record prValueRecord = prRes.data[ r ]
				string whereStr_p1 = ""
				integer iter = 1
				for(i = 1; i<=length(filtersData.data); i+=1)
					
					record filter = filtersData.data[ i ]
					for(j = 1; j<=length(prAttrsData.value); j+=1)
						
						record prAttr = prAttrsData.value[ j ]
						if (filter.PrimaryAttributeID != prAttr.ID)
							
							continue
						end
						
						for(k = 1; k<=length(seAttrsData.value); k+=1)
							
							record seAttr = seAttrsData.value[ k ]
							if (filter.SecondaryAttributeID != seAttr.ID)
								
								continue
							end
							string condition = ""
							switch filter.condition
								case "equal"
									condition = " = "
								end
								case "noequal"
									condition = " != "
								end
								case "more"
									condition = " > "
								end
								case "less"
									condition = " < "
								end
								case "moreOrEqual"
									condition = " >= "
								end
								case "lessOrEqual"
									condition = " <= "
								end
								case "like"
									condition = "like"
								end
							end
							
							if (condition == "like")
								
								whereStr_p1 += str.format(" se.[%1] %2(N'%%%3%%') ", seAttr.InternalAttrName, condition, prValueRecord.(prAttr.InternalAttrName))
							else
								
								if (seAttr.InternalDataType == 'DictRef')
									
									whereStr_p1 += str.format(" se.[%1] %2 %3 ", seAttr.InternalAttrName, condition, prValueRecord.(prPk))
								else
									if (prAttr.AttrType == 'Integer')
										
										whereStr_p1 += str.format(" se.[%1] %2 %3 ", seAttr.InternalAttrName, condition, prValueRecord.(prAttr.InternalAttrName))
									else
										
										whereStr_p1 += str.format(" se.[%1] %2 N'%3' ", seAttr.InternalAttrName, condition, prValueRecord.(prAttr.InternalAttrName))
									end
								end
							end
							
							if (filter.AndOr && i < length(filtersData.data))
								
								whereStr_p1 = whereStr_p1  + str.format(" %1 ", filter.AndOr)
							end
							
							iter += 1
						end
					end
				end
				
				if (whereStr_p2 != "")
					
					whereStr_p2 = whereStr_p2 + " or (" + whereStr_p1 + ")"
				else
					
					whereStr_p2 = whereStr_p2 + " (" + whereStr_p1 + ")"
				end
				
			end // for r //records
			
			if (whereStr == "")
				
				whereStr = whereStr + whereStr_p2
			else
				
				whereStr = whereStr + " or " + whereStr_p2
			end
			if (whereStr == "")
				
				whereStr = " 1=1 "
			end
			if (whereStrRes != "")
				
				whereStrRes = whereStrRes + ' ' + cascadeAttrsParemeters[ m - 1 ].AndOr + ' ' + '(' + whereStr + ')'
			else
				
				whereStrRes = whereStrRes + '(' + whereStr + ')'
			end
			
		end
		if (whereStrRes != "")
			sqlStm = sqlStm + " where " + whereStrRes
		end
		
		return assoc{ "ok":true, "data":sqlStm }
	end
	
	public function	assoc GetCascadeSQL(object prgCtx, integer primaryDictionaryID, integer secondaryDictionaryID, integer primaryRecordID)
		string	currentLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		assoc	prAttrsData = $KPODICTIONARIES.Utils.GetCurrentDictionaryAttrs(prgCtx, primaryDictionaryID),
				seAttrsData = $KPODICTIONARIES.Utils.GetCurrentDictionaryAttrs(prgCtx, secondaryDictionaryID),
				filtersData = .GetFiltersForPrimary(prgCtx, primaryDictionaryID),
				prDictHeader = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, primaryDictionaryID),
				seDictHeader = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, secondaryDictionaryID)
		
		if (!prAttrsData.ok)
			
			return prAttrsData
		end
		if (!seAttrsData.ok)
			
			return seAttrsData
		end
		if (!filtersData.ok)
			
			return filtersData
		end
		if (!prDictHeader.ok)
			
			return prDictHeader
		end
		if (!seDictHeader.ok)
			
			return seDictHeader
		end
		string	prTableName = prDictHeader.dictHeader.(currentLocale).TableName,
				prPk = prDictHeader.dictHeader.(currentLocale).pK,
				seTableName = seDictHeader.dictHeader.(currentLocale).TableName,
				//sePk = seDictHeader.dictHeader.(currentLocale).pK,
				sqlStm = str.format("select se.* from [%1] se ", seTableName),
				whereStr = " where ",
				sqlGetPrRecord = str.format("select * from [%1] where [%2] = %3", prTableName, prPk, primaryRecordID)
		assoc prRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetPrRecord, false)
		if (!prRes.ok)
			
			return prRes
		end
		
		record prValueRecord = prRes.data[ 1 ]
		integer i, j, k
		for(i = 1; i<=length(filtersData.data); i+=1)
			record filter = filtersData.data[ i ]
			for(j = 1; j<=length(prAttrsData.value); j+=1)
				
				record prAttr = prAttrsData.value[ j ]
				if (filter.PrimaryAttributeID != prAttr.ID)
					continue
				end
				for (k = 1; k<=length(seAttrsData.value); k+=1)
					record seAttr = seAttrsData.value[ k ]
					if (filter.SecondaryAttributeID != seAttr.ID)
						continue
					end
					string condition = "" 
					switch filter.condition
						case "equal"
							condition = " = "
						end
						case "noequal"
							condition = " != "
						end
						case "more"
							condition = " > "
						end
						case "less"
							condition = " < "
						end
						case "moreOrEqual"
							condition = " >= "
						end
						case "lessOrEqual"
							condition = " <= "
						end
						case "like"
							condition = "like"
						end
					end
					
					if (condition == "like")
						
						whereStr += str.format(" se.[%1] %2(N'%%%3%%') ", seAttr.InternalAttrName, condition, prValueRecord.(prAttr.InternalAttrName))
					else
						if (prAttr.AttrType == 'Integer')
							
							whereStr += str.format(" se.[%1] %2 %3 ", seAttr.InternalAttrName, condition, prValueRecord.(prAttr.InternalAttrName))
						else
							
							whereStr += str.format(" se.[%1] %2 N'%3' ", seAttr.InternalAttrName, condition, prValueRecord.(prAttr.InternalAttrName))
						end
					end
					
					if (i < length(filtersData.data) - 1)
						
						whereStr += str.format(" %1 ", filter.AndOr)
					end
					
				end
			end
		end
		
		sqlStm = sqlStm + whereStr
		
		return assoc{"ok":true, "data":sqlStm}
	end
	
	public function	assoc GetFiltersForPrimary(object prgCtx, integer primaryDictionaryID)
		
		string sqlStm = " select * from [KPO_DictsFilters] where [PrimaryDictID] = %1 order by [Order] asc"
		sqlStm = str.format(sqlStm, primaryDictionaryID)
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStm, true)
		return res
	end
end