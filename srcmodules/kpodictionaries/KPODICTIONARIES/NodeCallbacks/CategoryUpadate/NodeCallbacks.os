package KPODICTIONARIES::NodeCallbacks::CategoryUpadate

public object NodeCallbacks inherits LLIAPI::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144, 136, 848, 0, 1, 31066, 128, 749, 751, 800100}
	
	// We have next the goals
	// 1.) Fill the historical data table
	override function Assoc CBCategoriesUpdatePost(\
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		updateInfo, \
		Dynamic		context)
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		
		Boolean		ok = TRUE
		
		dynamic		llnode, attrData, attrDefData, cat, attrDef
		list		defineDocCategories
		llnode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
		if (IsError(llnode))
			
			return rtnVal
		end
		assoc nodeData = llnode.NodeCategoriesGet(node)
		if (nodeData.OK)
			
			attrData = nodeData.AttrData.fData
			attrDefData = nodeData.AttrData.fDefinitions
			defineDocCategories  = nodeData.AttrData.AttrGroupList()
		else
			
			return rtnVal
		end
		
		dynamic v
		
		for cat in defineDocCategories
			
			Dynamic	_children = attrDefData.(cat).Children
			for attrDef in  _children
				
				v = attrData.(cat).Values[1].(attrDef.ID).Values[1]
				if (isDefined(v) && (attrDef.Type in {$PME_DocsDictionaryMAttr, $PME_DocsDictionaryMCascadeAttr}))
					
					string clearHistSql = "delete from [KPO_MDicts_HistValues] where [Value]=%1"
					clearHistSql = str.format(clearHistSql, v)
					$SSCOMMON.Utils.execSQL(dapiCtx.fPrgCtx, this, clearHistSql, true)
					string fillHistSql = "insert into [KPO_MDicts_HistValues] ([Value], [RecordID]) "
					fillHistSql += "(select [Value], [RecordID] from [KPO_MDicts_Values] where [Value]=%1)" 
					if (v)
						
						fillHistSql = str.format(fillHistSql, v)
						$SSCOMMON.Utils.execSQL(dapiCtx.fPrgCtx, this, fillHistSql, true)
						$KPODICTIONARIES.MultyUtils.updateDisplayValue(
									dapiCtx.fPrgCtx, \
									attrDef.dictionaryID, \
									v)
					end
				end
			end 
		end
		
		if IsUndefined(rtnVal.OK)
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
		end
		
		return rtnVal
	end
	
	// We have next the goals
	// 1.) Regenerate unique value if value alreaty specified other node. (for example create document by template) 
	// 2.) Mark generated MDictAttrValue as [Binded]
	// 3.) Fill the historical data table
	override function Assoc CBCreate(\
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context)
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		
		Boolean		ok = TRUE
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		
		dynamic		llnode, attrData, attrDefData, cat, attrDef, res
		list		defineDocCategories
		boolean		attrsIsFind = false
		llnode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
		if (IsError(llnode))
			
			return rtnVal
		end
		assoc nodeData = llnode.NodeCategoriesGet(node)
		if (nodeData.OK)
			
			attrData = nodeData.AttrData.fData; 
			attrDefData = nodeData.AttrData.fDefinitions;
			defineDocCategories  = nodeData.AttrData.AttrGroupList();
			attrsIsFind = true;
		else
			
			return rtnVal
		end
		list values // list of lists created values
		boolean needUpdate = false
		if (attrsIsFind)
			
			for cat in defineDocCategories
				
				for attrDef in  attrDefData.(cat).Children
					
					if (attrDef.Type != $PME_DocsDictionaryMAttr && attrDef.Type != $PME_DocsDictionaryMCascadeAttr)
						
						continue
					end
					
					integer dictionaryID = attrDef.DictionaryID
					list _values = attrData.(cat).Values[1].(attrDef.ID).Values
					// checking the need for regeneration
					integer nodeID = node.pID
					string chSql = "select top 1 * from LLAttrData where abs(ID) <> abs(%1) and AttrType in (620, 621) and ValInt = %2"   +
									" and DefID = %3 and AttrID = %4"
					integer existValue = attrData.(cat).Values[1].(attrDef.ID).Values[1]
					if!(existValue)
						
						existValue = -1000
	 				end
					chSql = str.format(chSql, nodeID, existValue, cat[1],  attrDef.ID)
					res = $SSCOMMON.Utils.execSQL(dapiCtx.fPrgCtx, this, chSql, true)
					if (res.ok && length(res.data) > 0 || existValue == -1000)
						
						_values = {$KPODICTIONARIES.Utils.generateUniqueMValue()}
						nodeData.AttrData.fData.(cat).Values[1].(attrDef.ID).Values = _values
						// Binding data to new Value 
						res = $KPODICTIONARIES.MultyUtils.setValueByValue(dapiCtx.fPrgCtx, _values[1], existValue, dictionaryID)
						if (res.ok)
							
							res = $KPODICTIONARIES.MultyUtils.setHistoryValueByValue(dapiCtx.fPrgCtx, _values[1], existValue)
						end
						
						needUpdate = true
						
						$KPODICTIONARIES.MultyUtils.updateDisplayValue(
							dapiCtx.fPrgCtx, \
							dictionaryID, \
							_values[1])
					end
					
					values = list.setAdd(values, _values)
				end
			end
		end
		
		if (needUpdate)
			
			res = llnode.NodeCategoriesUpdate(node, nodeData.AttrData)
			if !res.ok
				
				return res
			end
		end
		integer i = 1, j = 1
		for (i = 1; i <= Length(values); i+=1)
			
			list d_values = values[ i ]
			for (j = 1; j <= Length(d_values); j+=1)
				
				// second goal 2.) Mark generated MDictAttrValue as [Binded]
				dynamic v = d_values[ j ]
				res = $KPODICTIONARIES.MultyUtils.markMValueAsBinded(dapiCtx.fPrgCtx, v)
				// third goal 3.) Fill the historical data table
				res = $KPODICTIONARIES.MultyUtils.setHistoryValue(dapiCtx.fPrgCtx, v)
			end
		end
		return rtnVal
	end
	
	// We have next the goals
	// 1.) For new schema
	// 1.1) First and mainist goal is generate new value for created version
	// 1.2) We need generate new data inherited previously specified value
	// 1.3) We need generate new historical data inherited by previously specified value
	// 1.4) We need do return data for previously version which are of historical data for previously version
	override function Assoc CBAddVersionPost(
		Object			dapiCtx,
		DAPINODE		node,
		Dynamic			addVerInfo,
		Dynamic			context = undefined)
		
		Assoc		rtnVal	
		Dynamic		apiError
		String		errMsg	
		
		Boolean		ok		 = true
		
		if (addVerInfo.isFirstVersion)
		//
		// The first version of the object is being added 
		//
		else
			Dynamic		cat,  llnode, 
						attrData, defineDocCategories, attrDefData, attrDef
			Assoc		nodeData
			
			llnode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
			if (IsError(llnode))
				
				return rtnVal
			end
			
			nodeData = llnode.NodeCategoriesGet(node)
			if (!nodeData.OK)
				
				return rtnVal
			end
			
			if (isFeature( nodeData.AttrData, "fDefinitions"))
				attrData = nodeData.AttrData;
				attrDefData = nodeData.AttrData.fDefinitions;
				attrData = attrData.fData;
				defineDocCategories  = nodeData.AttrData.AttrGroupList();
			end
			
			boolean isNewSchemaAttrs = false
			for cat in defineDocCategories
				
				for attrDef in  attrDefData.(cat).Children
					
					if (attrDef.Type != $PME_DocsDictionaryMAttr)
						continue
					end
					
					integer dictionaryID = attrDef.DictionaryID
					list v = attrData.(cat).Values[1].(attrDef.ID).Values
					
					isNewSchemaAttrs = true 
					integer oldValue = v[1]
					integer newValue = $KPODICTIONARIES.Utils.generateUniqueMValue()
					
					attrData.(cat).Values[1].(attrDef.ID).Values = {newValue}
					
					assoc res
					res = $KPODICTIONARIES.MultyUtils.deleteMValues(dapiCtx.fPrgCtx, newValue)
					if (res.ok)
						res = $KPODICTIONARIES.MultyUtils.setValueByValue(dapiCtx.fPrgCtx, newValue, oldValue, dictionaryID)
					end
					if (res.ok)
						res = $KPODICTIONARIES.MultyUtils.setHistoryValueByValue(dapiCtx.fPrgCtx, newValue, oldValue)
					end
					// refurn data for previously version
					//if (res.ok)
						//res = $KPODICTIONARIES.MultyUtils.deleteMValues(dapiCtx.fPrgCtx, oldValue)
					//end
					//if (res.ok)
						//res = $KPODICTIONARIES.MultyUtils.returnValueOfHistory(dapiCtx.fPrgCtx, oldValue, dictionaryID)
					//end
					$KPODICTIONARIES.MultyUtils.updateDisplayValue(
						dapiCtx.fPrgCtx, \
						dictionaryID, \
						newValue)
				end
			end
			
			if (isNewSchemaAttrs)
				llnode.NodeCategoriesUpdate (node, nodeData.AttrData)
			end
		end
		
		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.apiError = apiError
		
		return rtnVal
	end
	
	override function Assoc CBCopyPost(Object dapiCtx, DAPINODE node, Assoc copyInfo, Dynamic context)
	
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok	= true
		rtnval.OK = ok
		rtnval.ErrMsg = errMsg
		rtnval.ApiError = apiError
		
		DAPINODE	newNode = copyInfo.NewNode
		
		object llnode = $LLIApi.LLNodeSubsystem.GetItem(newNode.pSubType)
		dynamic nodeData = llnode.NodeCategoriesGet(newNode)
		dynamic attrDataObj = nodeData.attrData
		
		assoc res = $KPODICTIONARIES.MultyUtils.copyAttrData(dapiCtx.fPrgCtx, attrDataObj.fData, attrDataObj.fDefinitions)
		if (res.ok)
			
			attrDataObj.fData = res.data
			attrDataObj.DBPut()
		end
		
		return rtnval
	end
end