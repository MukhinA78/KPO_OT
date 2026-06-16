package KPOINTEGRATIONS::Utils

public object ICUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	public script runICErrorsAgentNow
		function Assoc runICErrorsAgentNow(Object prgCtx)
			Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "value":"Agent executed, %1 messages sent"}
			Assoc res
			
			Assoc settings = .getICSettings(prgCtx)
			if !settings.ok
				return settings
			end
			Integer sentCount = 0
			//get errors
			String selectStmt = "select v.UserID, k.FirstName, k.LastName, k.MailAddress, dt.ParentID, v.DataID, dt.Name, v.IDate, v.ErrMsg from KPO_Warehouse_ICErrors v" + \
								" inner join KUAF k on k.ID = v.UserID" + \
								" inner join DTreeCore dt on dt.DataID = v.DataID " + \
								" where dt.Deleted = 0"
			if settings.main.SingleSend
				selectStmt += " and v.EmailSent = 0"
			end
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, selectStmt, true )
			
			if !res.ok
				return res
			end
			if Length(res.data) == 0
				retVal.value = Str.Format(retVal.value, sentCount)
				return retVal
			end
			//prepare data
			Assoc sendData = assoc{}
			Record dataRec
			for dataRec in res.data
				if !IsFeature(sendData, dataRec.UserID)
					sendData.(dataRec.UserID) = {}
				end
				sendData.(dataRec.UserID) = {@sendData.(dataRec.UserID), dataRec}
			end
			//get email template
			String templateStmt = "SELECT Subject, Message FROM SSEmailTemplates WHERE TemplateID = 'ICWarehouseErrors'"
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, templateStmt, true )
			if !res.ok
				return res
			end
			if Length(res.data) == 0
				retVal.ok = false
				retVal.errMsg = "Cannot get email template 'ICWarehouseErrors'"
				return retVal
			end
			String emailSubject = res.data[1].Subject
			String emailBodyTemplate = res.data[1].Message
			
			Integer UserID
			String	urlPrefix = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined ) 
			
			for UserID in Assoc.Keys(sendData)
				String table = _PrepareTable(urlPrefix, sendData.(UserID))
				String emailBodyFilled = Str.ReplaceAll(emailBodyTemplate, "%TABLE%", table)
				emailBodyFilled = Str.ReplaceAll(emailBodyFilled, "%USER%", \
						(IsDefined(sendData.(UserID)[1].FirstName) ? sendData.(UserID)[1].FirstName : '') + \
						" " + \
						(IsDefined(sendData.(UserID)[1].LastName) ? sendData.(UserID)[1].LastName : ''))
				List cc = {}
				String ccTmp
				for ccTmp in Str.Elements(settings.main.cc, ';')
					cc = {@cc, Str.Trim(ccTmp)}
				end
				res = $KPONOTIFICATIONS.Utils.sendMessage( \
								prgCtx, \
								{sendData.(UserID)[1].MailAddress}, \	// List	to
								cc, \									// List	cc
								"notifyAgent@kpo.kz", \					//from
								emailBodyFilled, \
								emailSubject )
				if !res.ok
					return res
				end
				sentCount += 1
				String updateEmailSent = Str.Format("update KPO_Warehouse_ICErrors set EmailSent = 1 where UserID = %1", UserID)
				$SSCOMMON.Utils.execSQL( prgCtx, this, updateEmailSent, true )
				
			end
			
			retVal.value = Str.Format(retVal.value, sentCount)
			return retVal
		end
		
		function String _PrepareTable(String urlPrefix, List data)
			String table = '<table style="border-collapse:collapse" border=0 cellspacing=0 cellpadding=0>' + Str.CRLF + \
							'<tr>' + Str.CRLF + \
								'<td style="font-weight:bold;border:solid black 1.0pt;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Date</td>' + Str.CRLF + \
								'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Document name</td>' + Str.CRLF + \
								'<td style="font-weight:bold;border:solid black 1.0pt;border-left:none;background:#C0E4FF;padding:3.75pt 7.5pt 3.75pt 7.5pt">Error message</td>' + Str.CRLF + \
							'</tr>' + Str.CRLF
			Record dataRow
			for dataRow in data
				String nextUrl = Web.EncodeForURL(Str.Format('/OTCS/livelink.exe?func=ll&objid=%1&objAction=browse', dataRow.ParentID))
				String nameAndLink = Str.Format("<a href='%1?func=ll&objId=%2&objAction=attrvaluesedit&version=1&nexturl=%3'>%4</a>", urlPrefix, dataRow.DataID, nextUrl, dataRow.Name)
				table += \
				'<tr>' + Str.CRLF + \
					Str.Format('<td style="border:solid black 1.0pt;padding:3.75pt 7.5pt 3.75pt 7.5pt">%1</td>', Date.DateToString(dataRow.IDate, '%d/%m/%Y %H:%M')) + Str.CRLF + \
					Str.Format('<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">%1</td>', nameAndLink) + Str.CRLF + \
					Str.Format('<td style="border:solid black 1.0pt;border-left:none;padding:3.75pt 7.5pt 3.75pt 7.5pt">%1</td>', dataRow.ErrMsg) + Str.CRLF + \
				'</tr>' + Str.CRLF	
			end
			table += '</table>'
			return table
		end
		
	endscript
	
	public script ProcessNewDocFromIC
		function Assoc ProcessNewDocFromIC(Object prgCtx, DAPINODE node, String mode = "create", Assoc settings = Undefined)
			Assoc retVal
			String errMsg
			Boolean		ok = TRUE, isMRR = FALSE
			Assoc res
			dapinode compoundNode
			
			if IsUndefined(settings)
				settings = .getICSettings(prgCtx)
				if !settings.ok
					.SaveICError(prgCtx, node.pID, settings.errMsg)
					return settings
				end
			end
			
			RecArray mappingSettings = settings.data
			Assoc mainSettings = settings.main
			
			Object llnode
			Assoc nodeData
			llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			nodeData = llnode.NodeCategoriesGet( node )
			dynamic attrData, defineDocCategories
			if( nodeData.OK )
				attrData = nodeData.AttrData
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
			else
				retVal.ok = false
				retVal.errMsg = Str.Format("(%1) %2 : Can't get attr data for node", node.pID, node.pName)
				.SaveICError(prgCtx, node.pID, retVal.errMsg)
				return retVal
			end
			
			List res1 = $SSCOMMON.Utils.GetAttributeValueFromCategory(attrData, settings.warehouseConstants.fWarehouseBufferCategoryId, settings.data[1].Attr_FromAttr) 
			
			if length(res1) > 0 && IsDefined(res1[1])
				isMRR = (res1[1] == "MRR") 
			end
			
			// add main warehouse category if not exists
			// we need save added category anyway, even if mapping from buffer category will be failed
			// so that the user can handle the error and manually fill in the category values
			List categoryDefinition, categoryDefinitionWithoutVers = {}
			for categoryDefinition in defineDocCategories
				categoryDefinitionWithoutVers = {@categoryDefinitionWithoutVers, categoryDefinition[1]}
			end		
			
			if !(settings.data[1].Attr_ToCategory in categoryDefinitionWithoutVers)
				res = attrData.AttrGroupAdd( settings.data[1].Attr_ToCategory )
				if( !res.ok )
					retVal.ok = false
					retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
					return retVal
				end
				
				// set initial m dict values
				.SetInitialMultiDictValues(prgCtx, attrData, settings.data[1].Attr_ToCategory)
				
				//first row in settings data (table KPO_Warehouse_ICMapping) must be Document Type
				if !( isMRR )
					res = ._CopyValueFromOneAttrToAnother(prgCtx, attrData, settings.data[1])
					if( !res.ok )
						if( res.skip == 1 )
							return assoc{ "ok" : true, "errMsg" : "" }
						end
						retVal.ok = false
						retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
						return retVal
					end
				end
				
			end
			
			
			// mapping and fill category values
			//CAPICONNECT	con = prgCtx.fDbConnect.fConnection
			//CAPI.StartTransaction( con )
			
			String errMsgs = ""
			
			if isMRR
				res1 = $SSCOMMON.Utils.GetAttributeValueFromCategory(attrData, settings.warehouseConstants.fWarehouseBufferCategoryId, settings.warehouseConstants.fSequenceNumberBufferAttributeID);
				if length(res1) == 0 || IsUndefined(res1[1])
					retVal.ok = false
					retVal.errMsg = Str.Format("Sequence Number is not found in node %1 definition", node.pID)
					.SaveICError(prgCtx, node.pID, retVal.errMsg)
					return retVal
				end
				res = $WAREHOUSEDOCS.UtilsNew.GetMRRCompoundBySequence(prgCtx, Str.String( res1[1] ))
				if !res.ok || IsUndefined( res.compound )
					retVal.ok = false
					retVal.errMsg = Str.Format("Compound with Sequence Number '%1' for node %2 not found", res1[1], node.pID)
					.SaveICError(prgCtx, node.pID, retVal.errMsg)
					return retVal
				end
				object compound = res.compound 
				//get data from compound doc
				compoundNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, compound.pID )
				Object llcompoundNode
				Assoc compoundNodeData
				llcompoundNode = $LLIAPI.LLNodeSubsystem.GetItem( compoundNode.pSubType )
				compoundNodeData = llcompoundNode.NodeCategoriesGet( compoundNode )
				Assoc compoundNodeDataCopy = $KPODICTIONARIES.MultyUtils.copyAttrData(prgCtx, compoundNodeData.AttrData.fData, compoundNodeData.AttrData.fDefinitions).data
				
				List cat
				for cat in Assoc.Keys( attrData.fDefinitions )
				 	if cat[1] == settings.warehouseConstants.fWarehouseCategoryIdNew
				 		Assoc attr
				 		List catCompoundCopy, cat1 
				 		for cat1 in Assoc.Keys( compoundNodeDataCopy )
				 			if cat1[1] == cat[1]
				 				catCompoundCopy = cat1
				 			end
						end
						if IsUndefined(catCompoundCopy)
							retVal.ok = false
							retVal.errMsg = Str.Format("Compound '%1' does not have Warehouse category", compound.pID)
							.SaveICError(prgCtx, node.pID, retVal.errMsg)
							return retVal
						end
				 		for attr in attrData.fDefinitions.(cat).Children
				 			if(attr.DisplayName == "#" )
				 				continue
							end
							
							if attr.ID in Assoc.Keys(compoundNodeDataCopy.(catCompoundCopy).Values[1])
								attrData.fData.(cat).Values[1].(attr.ID).Values = compoundNodeDataCopy.(catCompoundCopy).Values[1].(attr.ID).Values
							end		 
				 		end
				 		
				 	end
				 end	
							
			else
				Record settingRow
				for settingRow in mappingSettings
					res = ._CopyValueFromOneAttrToAnother(prgCtx, attrData, settingRow)
					if !res.ok
						if( res.skip == 0 )
							ok = false
							errMsgs += res.errMsg + " " + System.EOL()
						end
					end
				end
			end
					
			if ok //&& length(errMsgs) == 0
				//delete Buffer category
				boolean proceed = false
				if mainSettings.BufferCategoryDelete 
					List fromCatDef
					for fromCatDef in defineDocCategories
						if fromCatDef[1] == mappingSettings[1].Attr_FromCategory
							proceed = true
							break
						end
					end
					if ( proceed )
						res = attrData.AttrGroupDelete( fromCatDef[1], fromCatDef[2] )
						if( !res.ok )
							//CAPI.EndTransaction( con, CAPI.rollback )
							retVal.ok = false
							retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
							.SaveICError(prgCtx, node.pID, retVal.errMsg)
							return retVal
						end
					end
				end
			else
				if length( errMsgs ) > 0
					.SaveICError(prgCtx, node.pID, errMsgs )
				end
			end
			
			// save attrs
			res = llnode.NodeCategoriesUpdate( node, attrData )
			if( !res.ok )
				//CAPI.EndTransaction( con, CAPI.rollback )
				retVal.ok = false
				retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
				.SaveICError(prgCtx, node.pID, retVal.errMsg)
				return retVal
			end
			
			if isMRR // Move
				DAPINODE dNode = DAPI.GetNode( node.pName, compoundNode )
				if !( IsError( dNode ) || dNode.pID == node.pID )
					string newName = node.pName + "_" + Str.String( node.pID )
					res = llnode.NodeRename( node, newName )
					if( !res.ok )
						return assoc{ "ok": false, "errMsg" : [TLDOCNUMBERING_ERRMSG.CouldNotRenameNode] }
					end
				end
				
				
				
				res = llNode.NodeMove( node, compoundNode )
				if( !res.ok )
					//CAPI.EndTransaction( con, CAPI.rollback )
					retVal.ok = false
					retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
					.SaveICError(prgCtx, node.pID, retVal.errMsg)
					return retVal
				end
			end 
			
			// Inherit permissions from parent
			res = $DistributedAgent.MapReducePkg.Map( prgCtx, "KPOINTEGRATIONS_InheritPermissionsFromParent", Assoc{"DataID" : node.pID } )
			If !res.OK
				.SaveICError(prgCtx, node.pID, res.errMsg)
			end
			
			if ok //&& length(errMsgs) == 0
				//remove info about errors if exists
				res = .ClearICError(prgCtx, node.pID)
				if( !res.ok )
					//CAPI.EndTransaction( con, CAPI.rollback )
					retVal.ok = false
					retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
					.SaveICError(prgCtx, node.pID, retVal.errMsg)
					return retVal
				end
			end
			
			//CAPI.EndTransaction( con, CAPI.COMMIT )
			retVal.ok = ok
			retVal.errMsg = errMsg
			return retVal
		end
	
	endscript
	
	public function Assoc SaveICError(Object prgCtx, Integer nodeID, String errMsg)
		Assoc retVal = assoc{"ok":true, "errMsg": Undefined}
		
		String stmt = "merge KPO_Warehouse_ICErrors as target" + \
						" using (select %1 as DataID) as source" + \
						" on target.DataID = source.DataID" + \
						" WHEN MATCHED THEN UPDATE SET UserID = %2, IDate = :A1, ErrMsg = :A2" + \
						" WHEN NOT MATCHED THEN INSERT ( DataID, UserID, ErrMsg ) VALUES ( %1, %2, :A3);"
		stmt = str.format( stmt, nodeId, prgCtx.fUserID )
		
		$SSCOMMON.Utils.execSQL( prgCtx, this, stmt, true, { Date.Now(), errMsg, errMsg } )
		return retVal
	end
	
	public function Assoc ClearICError(prgCtx, Integer nodeID)
		
		String stmt = "delete from KPO_Warehouse_ICErrors" + \
						" where DataID = %1"
		stmt = str.format( stmt, nodeId)
		
		return $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, true )
	end
	
	public function Assoc SaveICErrorInExtendedData(object prgCtx, DAPINODE node, String errMsg)
		// *********** not used now *************
		//---------------------------------------
		Assoc retVal = assoc{"ok":true, "errMsg": Undefined}
		Assoc res
		Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		// we need copy pExtendedData to another variable, because DAPINODE propeties are readonly
		Assoc newExtData = node.pExtendedData
		
		if IsUndefined(newExtData)
			newExtData = assoc{"ProcessNewDocFromIC":assoc{"ok":false, "errMsg":errMsg}}
		elseif Type(newExtData) == Assoc.AssocType
			newExtData.ProcessNewDocFromIC = assoc{"ok":false, "errMsg":errMsg}
		end
		
		node.pExtendedData = newExtData
		res = llnode.NodeUpdate(node)
		if( !res.ok )
			retVal.ok = false
			retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
			return retVal
		end
		return retVal
	end
	
	public function Assoc ClearICErrorInExtendedData(object prgCtx, DAPINODE node)
		// *********** not used now *************
		//---------------------------------------
		Assoc retVal = assoc{"ok":true, "errMsg": Undefined}
		Assoc res
		Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		if IsDefined(node.pExtendedData) && Type(node.pExtendedData) == Assoc.AssocType && IsFeature(node.pExtendedData, "ProcessNewDocFromIC")
			if length(Assoc.Keys(node.pExtendedData)) == 1
				node.pExtendedData = Undefined
			else
				// we need copy pExtendedData to another variable, because DAPINODE propeties are readonly
				Assoc newExtData = node.pExtendedData
				Assoc.Delete(newExtData, "ProcessNewDocFromIC")
				node.pExtendedData = newExtData	
			end		
			res = llnode.NodeUpdate(node)
			if !res.ok
				retVal.ok = false
				retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
				return retVal
			end
		end
		return retVal
	end
	 
	public function Assoc getICSettings(Object prgCtx)
		String settingsStmt = "select Attr_FromCategory, Attr_FromAttr, Attr_ToCategory, Attr_ToAttr, Attr_ToFieldName, Attr_Delimiter, optional" + \
								" from KPO_Warehouse_ICMapping"
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, settingsStmt, false)
		if !res.ok
			return res
		end
		if Length(res.data) == 0
			return assoc{"ok":false, "errMsg": "Empty mapping settings in table KPO_Warehouse_ICMapping"}
		end
		
		Assoc res2 = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'ICSettings' )
		if Length(res2.data) == 0
			return assoc{"ok":false, "errMsg": "ICSettings error"}
		end
		res.main = res2
		// res2 = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'ConstantsSettings' )
		res2 = $WAREHOUSEDOCS.SettingsUtils.getConstantsSettings( prgCtx )
		if Length(res2.data) == 0
			return assoc{"ok":false, "errMsg": "WAREHOUSEDOCS ConstantsSettings error"}
		end
		res.warehouseConstants = res2
		
		// res2 = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'MRR' )
		res2 = $WAREHOUSEDOCS.SettingsUtils.getMRRSettings( prgCtx )
		if Length(res2.data) == 0
			return assoc{"ok":false, "errMsg": "WAREHOUSEDOCS MRR settings error"}
		end
		res.warehouseMRR = res2
		
		return res
	end
	
	public function boolean checkDocPath(Object prgCtx, Integer ParentID, Assoc settings = Undefined)
		//RecArray check = NICKNAME::NicknameUtils.GetNicknameSQL(prgCtx, 'FromIC')
		
		Assoc res 
		
		if IsUndefined(settings)
			settings = .getICSettings(prgCtx)
			if !settings.ok
				return false
			end
		end
		if !(IsFeature(settings, "main") && IsFeature(settings.main, "rootfolder_ID"))
			return false
		end
		
		
		String stmt = Str.Format("select top 1 * from DTreeAncestors a" + \
						" where a.DataID = %1 and a.AncestorID = %2", ParentID, settings.main.rootfolder_ID)
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false)
		if !res.ok 
			return false
		end
		if length(res.data) == 0
			return false
		end
		return true
	end
	
	function Assoc _CopyValueFromOneAttrToAnother(Object prgCtx, dynamic attrData, Record settingRow)
		
		Assoc fromAttrs = $SSCOMMON.Utils.GetAttrDefAndValues(attrData, settingRow.Attr_FromCategory)
		Assoc toAttrs = $SSCOMMON.Utils.GetAttrDefAndValues(attrData, settingRow.Attr_ToCategory)
		
		if length(Assoc.Keys(fromAttrs)) == 0
			return assoc{	"ok":false, 
							"skip":settingRow.optional,
							"errMsg": "Not found source category of node"}
		end
		if length(Assoc.Keys(toAttrs)) == 0
			return assoc{	"ok":false,
							"skip":settingRow.optional,
							"errMsg": "Not found target category of node"}
		end
		
		Assoc fromAttr = fromAttrs.(settingRow.Attr_FromAttr)
		Assoc toAttr
		
		if !isFeature( toAttrs, settingRow.Attr_ToAttr )
			return assoc{"ok":false, "skip":settingRow.optional, "errMsg": "Incorrect mapping settings."}
		end
		toAttr = toAttrs.(settingRow.Attr_ToAttr)
		
		if IsUndefined(fromAttr.values[1])
			return assoc{"ok":true, "errMsg": Undefined}
		end
		
		if Type(fromAttr.values[1]) == IntegerType && ( IsUndefined(fromAttr.values[1]) || fromAttr.values[1] == 0)
			return assoc{"ok":true, "skip":settingRow.optional, "errMsg": Undefined}
		elseif Type(fromAttr.values[1]) == StringType && length(Str.Trim(fromAttr.values[1])) == 0
			return assoc{"ok":true, "skip":settingRow.optional, "errMsg": Undefined}
		end
		
		Assoc res
		if fromAttr.Type in {-1, 11, 650, 651} //text, multiline, pawd text, pawd multilime
			if IsDefined(settingRow.Attr_Delimiter) && length(settingRow.Attr_Delimiter) > 0
				//multi values (in this case - only multidictionary)
				if IsUndefined(toAttr.values[1])
					toAttr.values[1] = $KPODICTIONARIES.Utils.generateUniqueMValue()
					$SSCOMMON.Utils.SetAttrValue(
								attrData,
								settingRow.Attr_ToCategory,
								settingRow.Attr_ToAttr,
								toAttr.values[1])
				end
				List mValues = Str.Elements(fromAttr.values[1], settingRow.Attr_Delimiter)
				String mValue
				res = $KPODICTIONARIES.Utils.deleteAllAttrMultiValue( 
					prgCtx,
					toAttr.DictionaryID,
					toAttr.values[1],
					'')
				if !res.ok
					return assoc{
							"ok":false,
							"skip":settingRow.optional, 
							"errMsg": Str.Format("Cannot copy '%1' to '%2': %3.", 
										fromAttr.DisplayName, toAttr.DisplayName, res.errMsg)}
				end
				for mValue in mValues
					res = ._getDictionaryValue(prgCtx, toAttr.DictionaryTableName, toAttr.CurrentPrimaryKey, settingRow.Attr_ToFieldName, Str.Trim(mValue))
					if !res.ok
						continue;
						/*
						return assoc{
							"ok":false,
							"skip":0,
							"errMsg": Str.Format("Cannot copy '%1' to '%2': %3.", 
										fromAttr.DisplayName, toAttr.DisplayName, res.errMsg ) }
						*/
					end
					
					Integer mRecordIDVal = res.data[1].(toAttr.CurrentPrimaryKey)
					res = $KPODICTIONARIES.Utils.putValuesToMultiDictAttribute(
							prgCtx,
							toAttr.DictionaryID,
							//settingRow.Attr_ToCategory,
							//settingRow.Attr_ToAttr,
							toAttr.values[1],
							{mRecordIDVal}//, 1, undefined, undefined, 0
					)
					if !res.ok
						continue
						/*
						return assoc{
							"ok":false,
							"skip":0,
							"errMsg": Str.Format("Cannot copy '%1' to '%2': %3.", 
										fromAttr.DisplayName, toAttr.DisplayName, res.errMsg)}
						
						*/
					end
					$KPODICTIONARIES.MultyUtils.updateDisplayValue(
							prgCtx, \
							toAttr.DictionaryID, \
							toAttr.values[1] )
				end
			else
				//single value
				if toAttr.Type in {-1, 11, 650} //text, multiline, pawd text
					$SSCOMMON.Utils.SetAttrValue(
								attrData,
								settingRow.Attr_ToCategory,
								settingRow.Attr_ToAttr,
								Str.Trim(fromAttr.values[1]))
				elseif toAttr.Type in {600, 601} //dictionary, cascading dictionary
					res = ._getDictionaryValue(prgCtx, toAttr.DictionaryTableName, toAttr.CurrentPrimaryKey, settingRow.Attr_ToFieldName, Str.Trim(fromAttr.values[1]))
					if !res.ok
						return assoc{
							"ok":false,
							"skip":settingRow.optional,
							"errMsg": Str.Format("Cannot copy '%1' to '%2': %3.", 
										fromAttr.DisplayName, toAttr.DisplayName, res.errMsg)}
					end
					dynamic _val = res.data[1].(toAttr.CurrentPrimaryKey)
					integer iVal = _val
					$SSCOMMON.Utils.SetAttrValue(
								attrData,
								settingRow.Attr_ToCategory,
								settingRow.Attr_ToAttr,
								iVal )
				elseif toAttr.Type in {10, 616} //Text: Popup, PAWD ( String popup ) 
					if Str.Trim(fromAttr.values[1]) in toAttr.ValidValues
						$SSCOMMON.Utils.SetAttrValue(
								attrData,
								settingRow.Attr_ToCategory,
								settingRow.Attr_ToAttr,
								Str.Trim(fromAttr.values[1]))
					else
						return assoc{
							"ok":false,
							"skip":settingRow.optional,
							"errMsg": Str.Format("Cannot copy '%1' to '%2': value '%3' is not in the available options", 
										fromAttr.DisplayName, toAttr.DisplayName, fromAttr.values[1])}
					end
				elseif toAttr.Type in {2} //Integer: Field
					//TODO
				end
			end
		end
		
		return assoc{ "ok":true, "errMsg": Undefined }
	end
	
	function Assoc _getDictionaryValue(Object prgCtx, String DictionaryTableName, String PrimaryKey, String FieldName, String value)
		
		String stmt = Str.Format("select %1 from %2 where %3 = N'%4'", PrimaryKey, DictionaryTableName, FieldName, value)
		Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false)
		if !res.ok
			return res
		end
		if Length(res.data) == 0
			return assoc{"ok":false, "errMsg": Str.Format("value '%1' not found in dictionary '%2'", value, DictionaryTableName)}
		end
		return res
	end
	
	function void SetInitialMultiDictValues(object prgCtx, Dynamic attrData, Integer categoryID)
		Assoc res = $SSCOMMON.Utils.GetAttrDefAndValues(attrData, categoryID)
		Integer key
		for key in Assoc.Keys(res)
			if ( res.(key).Type == 620 || res.(key).Type == 621 ) && IsUndefined(res.(key).values[1] )
				$SSCOMMON.Utils.SetAttrValue(
								attrData,
								categoryID,
								key,
								$KPODICTIONARIES.Utils.generateUniqueMValue())
			end
		end
	end
	
	function Assoc InheritPermissionsFromParent(Object prgCtx, DAPINODE node)
		object admPrgCtx = $sscommon.Utils.getAdminPrgCtx()
		Assoc res = $PMEDOCATTACHMENTS.Utils.CopyPermissions( admPrgCtx, node.pID, node.pParentID )
		If !res.OK
			Assoc retVal
			retVal.ok = false
			retVal.errMsg = Str.Format("(%1) %2 : %3", node.pID, node.pName, res.errMsg)
			.SaveICError(prgCtx, node.pID, retVal.errMsg)
			return retVal
		end
		return assoc{ "ok" : true, "errMsg" : "" } 
	end
	
	/*function void HideAndRename(object prgCtx, DAPINODE node, dynamic attrData, integer bufferCat)
		String docType = "Undefined Doc"
		List catList, cat
		
		catList = Assoc.Keys( attrData.fDefinitions )
		for cat in catList
		 	if cat[1] == bufferCat
		 		Assoc r, r1
		 		for r in attrData.fDefinitions.(cat).Children
		 			if(r.DisplayName == "Document Type" )
		 				for r1 in attrData.fData.(cat).Values[1]
		 					if r1.ID  == r.ID 
		 						docType = r1.Values[1]
		 					end
		 				end	 
					end
		 		end
		 		
		 	end
		end
		if docType != "MRR"
			String tempName = Str.Format("%1 not processed %2", docType, node.pID ) 
			$TLDOCNUMBERING.Utils.RenameNode(prgCtx, node.pPARENTID, node, tempName )
			$SAPDMUTILS.AccessUtils.PermissionsClearAll( prgCtx, node, { prgCtx.fUserID } )
		end
	end*/
	
	/*function Assoc CopyPermission( DAPINode node, DAPINode copyTo, Boolean setPermIdToUndefined = FALSE )
		Assoc		retVal
		String		errMsg
		Dynamic		apiError
		Integer		status
		Object 		dapiCtx
		Object		uapiCtx
		Object		prgCtx
					
		Boolean		ok = TRUE

		DAPINODE	parent
		Object		usersPkg = $LLIApi.UsersPkg
					
		Assoc	result = $LLIApi.NodeUtil.FindDapiCtx( node )

		if !result.OK
			ok = FALSE
			retVal = result
		else
			dapiCtx = result.DapiCtx
			prgCtx	= dapiCtx.fPrgCtx
			uapiCtx = dapiCtx.fPrgCtx.USession()
			if ok
				parent = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, node.pParentId )
				if IsError( parent )
					ok = FALSE
								retVal.errMsg = [KPOINTEGRATIONS_ERROR.CouldNotGetThisNodeVolume]
							end
						end
					end
					
					
					
					// clear up target node acls
					RecArray	copyToACLs = DAPI.GetNodeRights( copyTo )
					if IsError( copyToACLs )
						ok = FALSE
						errMsg = [KPOINTEGRATIONS_ERROR.CouldNotGetACLs]
						apiError = copyToACLs
					else
						Record 	copyToACL
						for copyToACL in copyToACLs
							status = DAPI.DeleteNodeRight( copyTo, copyToACL.RIGHTID )
							if ( IsError( status ) )
								ok = FALSE
								errMsg = [KPOINTEGRATIONS_ERROR.CouldNotAddRights]
								apiError = status
								break
							end
						end
					end
				
					// add node ACL List to the target node acl
					RecArray nodeACLs
					if ok
						nodeACLs = DAPI.GetNodeRights( node )
						if IsError( nodeACLs )
							ok = FALSE
							errMsg = [KPOINTEGRATIONS_ERROR.CouldNotGetACLs]
							apiError = nodeACLs
						end
						if ok && Length( nodeACLs )
						
							Record acl
							for acl in nodeACLs
								//if ( acl.RightID != dapiCtx.fUserID ) && ( acl.RightID != parent.pUserID ) && ( acl.RightID != parent.pGroupID )
									//	Only if the acl user or group is not deleted.
									result = usersPkg.IsDeleted( uapiCtx, acl.RightID )
									if !result.OK
										ok = FALSE
										retVal = result
										break
									elseif !result.Deleted
										status = DAPI.GetNodeRight( copyTo, acl.RightID )
										if IsError( status )
											// it is new right
											status = DAPI.AddNodeRight(  copyTo, acl.RightID, acl.Permissions )	
										else
											// it is editing
											status = DAPI.UpdateNodeRight(  copyTo, acl.RightID, acl.Permissions )
										end
										if IsError( status )
											ok = FALSE
											errMsg = [KPOINTEGRATIONS_ERROR.CouldNotAddRights]
											apiError = status
											break
										end
									end
								//end
							end
						
						end
					
					end
					
					if ok
						// up the JOURNALVOL to have acl based permissions (rather than PermID based on the JOURNAL node)
						if IsDefined( setPermIdToUndefined ) && setPermIdToUndefined
							copyTo.pPermID = undefined
							// node's userId is always same volume's user
							//copyTo.pUserID = node.pUserID
							
						end
						
						// need sync groupId, so guy above can delete the whole thing.
						copyTo.pGroupID = node.pGroupID
							
						// copy perm from node
						copyTo.pUserPerm = node.pUserPerm
						copyTo.pGroupPerm = node.pGroupPerm
						copyTo.pWorldPerm = node.pWorldPerm
						
						status = DAPI.UpdateNode( copyTo )
						if IsError( status )
							ok = FALSE
							errMsg = [KPOINTEGRATIONS_ERROR.CouldNotUpdatePerm]
							apiError = status
						else
							if ok
								$Comments.Utils.SyncACLCount( dapiCtx, copyTo )
							end
						end
					end
					
					if IsUndefined( retVal.OK )
						retVal.OK = ok
						retVal.ErrMsg = errMsg
						retVal.ApiError = apiError
					end
				
					return( retVal )
					
				end*/
		
end