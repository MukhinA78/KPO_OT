package KPODICTIONARIES::NoAdminLLRequestHandler::Dict

public object UpdateAttrsValuesToDictionary inherits KPODICTIONARIES::NoAdminLLRequestHandler::NoAdminLLRequestHandler
	
	override	Boolean	fEnabled = true
	override	List	fPrototype
	
	override script Execute
		
		function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
			
			Object		prgCtx	= .PrgSession()
			boolean		isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
			if(!isAdmin)
				return .err(ctxOut, "You dont have permissions for this operation.")
			end
			
			Dynamic		dbResults, updatingData = Web.FromJSON(r.Value)
			String		sqlUpdateDataTmpl = " update PMEDocs_DictionariesAttrs SET %2 where DictId = " + r.DictID + " and InternalAttrName = N'%1'", \
						sqlUpdateData = "" ,\
						SETTmpl = ""
			
			SETTmpl =  " InternalDataType = N'"  + updatingData.AttrType + "'"
			
			if (IsFeature(updatingData, 'DisplayOrder') && updatingData.DisplayOrder != undefined && updatingData.DisplayOrder != 'null' && updatingData.DisplayOrder != '')
				SETTmpl += " ,DisplayOrder = "  + Str.ValueToString(updatingData.DisplayOrder) + " "
			end	
			if (IsFeature(updatingData, 'IsRequired') && updatingData.IsRequired != undefined && updatingData.IsRequired != 'null' && updatingData.IsRequired != '')
				SETTmpl += " ,IsRequired = "  + StringBooleanToInteger(updatingData.IsRequired) + " "
			end	
			if (IsFeature(updatingData, 'IsFiltering') && updatingData.IsFiltering != undefined && updatingData.IsFiltering != 'null' && updatingData.IsFiltering != '')
				SETTmpl += " ,IsFiltering = "  + StringBooleanToInteger(updatingData.IsFiltering) + " "
			end	
			if (IsFeature(updatingData, 'IsOrdering') && updatingData.IsOrdering != undefined && updatingData.IsOrdering != 'null' && updatingData.IsOrdering != '')
				SETTmpl += " ,IsOrdering = "  + StringBooleanToInteger(updatingData.IsOrdering) + " "
			end	
			if (IsFeature(updatingData, 'IsShowInAttribute') && updatingData.IsShowInAttribute != undefined && updatingData.IsShowInAttribute != 'null' && updatingData.IsShowInAttribute != '')
				SETTmpl += " ,IsShowInAttribute = "  + StringBooleanToInteger(updatingData.IsShowInAttribute) + " "
			end	
			if (IsFeature(updatingData, 'IsShowInChoice') && updatingData.IsShowInChoice != undefined && updatingData.IsShowInChoice != 'null' && updatingData.IsShowInChoice != '')
				SETTmpl += " ,IsShowInChoice = "  + StringBooleanToInteger(updatingData.IsShowInChoice) + " "
			end	
			if (IsFeature(updatingData, 'IsShowInTable') && updatingData.IsShowInTable != undefined && updatingData.IsShowInTable != 'null' && updatingData.IsShowInTable != '')
				SETTmpl += " ,IsShowInTable = "  + StringBooleanToInteger(updatingData.IsShowInTable) + " "
			end	
			if (IsFeature(updatingData, 'IsShowInFacet') && updatingData.IsShowInFacet != undefined && updatingData.IsShowInFacet != 'null' && updatingData.IsShowInFacet != '')
				SETTmpl += " ,IsShowInFacet = "  + StringBooleanToInteger(updatingData.IsShowInFacet) + " "
			end	
			
			//AttrValuesDivider AttrDisplayType
			
			if (IsFeature(updatingData, 'AttrDisplayType') && updatingData.AttrDisplayType != undefined && updatingData.AttrDisplayType != 'null' && updatingData.AttrDisplayType != '')
				SETTmpl += " ,AttrDisplayType = "  + Str.ValueToString(updatingData.AttrDisplayType) + " "
			end	
			if (	IsFeature(updatingData, 'AttrValuesDivider') && 
					updatingData.AttrValuesDivider != undefined && 
					updatingData.AttrValuesDivider != 'null')
				SETTmpl += " ,AttrValuesDivider = N'"  + updatingData.AttrValuesDivider + "' "
			end
			
			if (IsFeature(updatingData, 'refDictId') && updatingData.refDictId != undefined && updatingData.refDictId != 'null' && updatingData.refDictId != '')
				SETTmpl += " ,refDictId = "  + Str.ValueToString(updatingData.refDictId) + " "
			end	
			if (IsFeature(updatingData, 'refSubtypeId') && updatingData.refSubtypeId != undefined && updatingData.refSubtypeId != 'null' && updatingData.refSubtypeId != '')
				SETTmpl += " ,refSubtypeId = "  + Str.ValueToString(updatingData.refSubtypeId) + " "
			end	
			
			sqlUpdateData = Str.Format(sqlUpdateDataTmpl, updatingData.InternalAttrName, SETTmpl)
			
			dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlUpdateData)
			if(!dbResults.ok)
				return .err(ctxOut, 'Error updating date. SQl: ' + sqlUpdateData)
			end
			
			return .ok(ctxOut)
		end
		
		function String StringBooleanToInteger(Boolean Val)
			
			return (Val) ? '0' : '1'
		end
	endscript
end