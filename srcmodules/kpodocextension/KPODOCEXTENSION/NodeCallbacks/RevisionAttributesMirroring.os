package KPODOCEXTENSION::NodeCallbacks

public object RevisionAttributesMirroring inherits KPODOCEXTENSION::NodeCallbacks::NodeCallbacks
	
	override boolean fEnabled = true
	override list fSubTypes = {136, 138}
	
	override function assoc CBCreate(object dapiCtx, DAPINODE node, assoc createInfo, dynamic context)
		
		object prgCtx = dapiCtx.fPrgCtx
		object dbconnect = prgCtx.fDBConnect
		object connect = dbconnect.fConnection
		
		integer major = node.pMajor ? node.pMajor : 0
		integer minor = node.pMinor ? node.pMinor : 0
		
		assoc rtnVal
		assoc res = $CMBase.NodeUtils.GetVolumeNode(prgCtx, node)
		if !res.OK or res.volumeNode.pSubtype == $ApplTypeDocumentTemplateVolume
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		if node.pSubType != 138
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		
		dynamic fData
		if node.pSubType == 138
			list subNodes = DAPI.ListSubNodes(node)
			node = subNodes[1]
			assoc cat = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubtype).NodeCategoriesGet(node)
			fData = cat.AttrData.fData
		elseif isFeature(createInfo.request, 'categoryFrame')
			fData = createInfo.request.categoryFrame.fData
		end
		
		res = KPODOCEXTENSION::Utils::SysUtils.isControlledByType(prgCtx, node.pID, {"CON1", "VEN"})
		if res.ok and res.value
			string docType = "CON1"
			string tName = "EDPM_ATTRS_" + docType
			/*
			assoc docTypeInfo = KPODOCEXTENSION::Utils::DocUtils.getDocInfoByDocCode(prgCtx, docType, false, false)
			if !docTypeInfo.ok
				rtnVal.ok = false
				rtnVal.errMsg = 'Failed revision attributes mirroring'
				return rtnVal
			end
			assoc docTypeAttrMap = docTypeInfo.docTypeAttrMap */
			string p1 = tName
			string p2 = "OWNERID, PARENTID, DATAID, MAJOR, MINOR"
			string p3 = ':p, :p, :p, :p, :p'
			list params = {node.pVolumeID, node.pParentID, node.pID, major, minor}
			list cat
			for cat in Assoc.Keys(fData)
				dynamic docAttrs = fData.(cat).Values[1]
				dynamic catAttrs = KPODOCEXTENSION::Utils::SysUtils.getCatAttrs(connect, cat[1])
				dynamic recAttr
				for recAttr in catAttrs
					p2 += ', "' + recAttr.ATTRNAME + '"'
					p3 += ", :p"
					if recAttr.ATTRTYPE in {-7, 13, 10058, 630}
						// Date attribute
						date qwDate = docAttrs.(recAttr.ATTRID).Values[1]
						if isDefined(qwDate)
							params = {@params, Date.DateToString(qwDate, "%Y-%m-%d")}
						else
							params = {@params, undefined}
						end
					elseif recAttr.ATTRTYPE == 600
						// Dictionary attribute
						integer qwRecID = docAttrs.(recAttr.ATTRID).Values[1]
						if IsDefined(qwRecID) and Type(qwRecID) == IntegerType
							/*
							if IsFeature(docTypeAttrMap, recAttr.RAW_ATTRNAME)
								assoc dicDef = docTypeAttrMap.(recAttr.RAW_ATTRNAME).AttrDef
								res = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDisplayValue(
									prgCtx, 
									dicDef.DictionaryID,
									dicDef.DictionaryTableName, 
									dicDef.CurrentPrimaryKey, 
									qwRecID
								)
								if res.ok
									params = {@params, (Length(res.value) >= 255) ? res.value[:255] : res.value}
								else
									params = {@params, undefined}
								end
							else
								params = {@params, undefined}
							end */
							params = {@params, qwRecID}
						else
							params = {@params, undefined}
						end
					else
						// Other attributes convert to string
						dynamic qwStr = docAttrs.(recAttr.ATTRID).Values[1]
						if IsDefined(qwStr) and Type(qwStr) != StringType
							qwStr = Str.ValueToString(qwStr)
						end
						params = {@params, qwStr}
					end
				end
			end
			dynamic dbr
			string query = Str.Format("INSERT INTO %1 (%2) VALUES (%3)", p1, p2, p3)
			if dbconnect.StartTrans()
				dbr = CAPI.Exec(connect, query, params)
				dbconnect.EndTrans(IsNotError(dbr))
			end
			if IsError(dbr)
				rtnVal.ok = false
				rtnVal.errMsg = "Error executing an Sql statement for " + p1
				return rtnVal
			end
		end
		
		rtnVal.ok = true
		rtnVal.errMsg = ''
		rtnVal.apiError = undefined
		return rtnVal
	end
	
	override function assoc CBCategoriesUpdatePost(object dapiCtx, DAPINODE node, assoc updateInfo, dynamic context)
		
		dynamic prgCtx = dapiCtx.fPrgCtx
		object dbconnect = prgCtx.fDBConnect
		object connect = dbconnect.fConnection
		
		assoc rtnVal
		if IsUndefined(node.pExAtt1) or (IsDefined(node.pExAtt1) and node.pExAtt1 != 'R')
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		
		assoc res = $CMBase.NodeUtils.GetVolumeNode(prgCtx, node)
		if !res.OK or res.volumeNode.pSubtype == $ApplTypeDocumentTemplateVolume
			rtnVal.ok = true
			rtnVal.errMsg = ''
			rtnVal.apiError = undefined
			return rtnVal
		end
		
		dynamic fData = updateInfo.attrData.fData
		res = KPODOCEXTENSION::Utils::SysUtils.isControlledByType(prgCtx, node.pID, {"CON1", "VEN"})
		if res.ok and res.value
			string docType = "CON1"
			string tName = "EDPM_ATTRS_" + docType
			integer intOwnerID, intParentID, intDataID
			integer intMajor, intMinor
			if IsDefined(node.pExAtt1) and node.pExAtt1 == 'R'
				dynamic nRev = DAPI.GetNodeById(prgCtx.DSession().fSession, node.pParentId)
				intMajor = nRev.pMAJOR
				intMinor = nRev.pMINOR
				intOwnerID = node.pVolumeID
				intParentID = node.pParentID
				intDataID = node.pID
			else
				intMajor = 0
				intMinor = 0
				intOwnerID = node.pID
				intParentID = node.pID
				intDataID = node.pID
			end
			/*
			assoc docTypeInfo = KPODOCEXTENSION::Utils::DocUtils.getDocInfoByDocCode(prgCtx, docType, false, false)
			if !docTypeInfo.ok
				rtnVal.ok = false
				rtnVal.errMsg = 'Failed revision attributes mirroring'
				return rtnVal
			end
			assoc docTypeAttrMap = docTypeInfo.docTypeAttrMap */
			string p1 = '"OWNERID", "PARENTID", "DATAID", "MAJOR", "MINOR"'
			string p2 = ':p, :p, :p, :p, :p'
			string p3
			list params = {intOwnerID, intParentID, intDataID, intMajor, intMinor}
			list cat
			for cat in Assoc.Keys(fData)
				dynamic docAttrs = fData.(cat).Values[1]
				dynamic catAttrs = KPODOCEXTENSION::Utils::SysUtils.getCatAttrs(connect, cat[1])
				dynamic recAttr
				string strVal
				for recAttr in catAttrs
					if not IsFeature(docAttrs, recAttr.ATTRID)
						continue
					end
					p1 += ', "' + recAttr.ATTRNAME + '"'
					p2 += ', :p'
					if recAttr.ATTRTYPE in {-7, 13, 10058, 630}
						// Date attribute
						date qwDate = docAttrs.(recAttr.ATTRID).Values[1]
						if isDefined(qwDate)
							strVal = Date.DateToString(qwDate, "%Y-%m-%d")
							params = {@params, strVal}
							p3 += ', "' + recAttr.ATTRNAME + '" = ' + Str.SQLString(strVal)
						else
							params = {@params, undefined}
						end
					elseif recAttr.ATTRTYPE == 600
						// Dictionary attribute
						integer qwRecID = docAttrs.(recAttr.ATTRID).Values[1]
						if IsDefined(qwRecID) and Type(qwRecID) == IntegerType
							/*
							if IsFeature(docTypeAttrMap, recAttr.RAW_ATTRNAME)
								assoc dicDef = docTypeAttrMap.(recAttr.RAW_ATTRNAME).AttrDef
								res = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDisplayValue(
									prgCtx, 
									dicDef.DictionaryID,
									dicDef.DictionaryTableName, 
									dicDef.CurrentPrimaryKey, 
									qwRecID
								)
								if res.ok
									params = {@params, (Length(res.value) >= 255) ? res.value[:255] : res.value}
								else
									params = {@params, undefined}
								end
							else
								params = {@params, undefined}
							end */
							params = {@params, qwRecID}
							p3 += ', "' + recAttr.ATTRNAME + '" = ' + Str.SQLString(qwRecID)
						else
							params = {@params, undefined}
						end
					else
						// Other attributes convert to string
						dynamic qwStr = docAttrs.(recAttr.ATTRID).Values[1]
						if IsDefined(qwStr)
							if Type(qwStr) != StringType
								qwStr = Str.ValueToString(qwStr)
							end
							params = {@params, qwStr}
							p3 += ', "' + recAttr.ATTRNAME + '" = ' + Str.SQLString(qwStr)
						else
							params = {@params, undefined}
						end
					end
				end
			end
			dynamic dbr
			string query = Str.Format(
				"merge into %1 bs " + 
				"using (select %5 as OWNERID, %6 as PARENTID, %7 as DATAID, %8 as MAJOR, %9 as MINOR) src " + 
				"on src.OWNERID = bs.OWNERID " + 
				"and src.PARENTID = bs.PARENTID " + 
				"and src.DATAID = bs.DATAID " + 
				"and src.MAJOR = bs.MAJOR " + 
				"and src.MINOR = bs.MINOR " + 
				"when matched then update set %4 " + 
				"when not matched then insert (%2) values (%3) ; ", tName, p1, p2, p3[3:], intOwnerID, intParentID, intDataID, intMajor, intMinor
			)
			if dbconnect.StartTrans()
				dbr = CAPI.Exec(connect, query, params)
				dbconnect.EndTrans(IsNotError(dbr))
			end
			if IsError(dbr)
				rtnVal.ok = false
				rtnVal.errMsg = "Error executing an Sql statement for " + tName
				return rtnVal
			end
		end
		
		rtnVal.ok = true
		rtnVal.errMsg = ''
		rtnVal.apiError = undefined
		return rtnVal
	end
	
	/*
	override function assoc CBDeletePre(DAPINODE node, dynamic deleteInfo = UNDEFINED, dynamic context = UNDEFINED)
		
		assoc rtnVal
		dynamic apiError
		string errMsg

		integer status = DAPI.OK
		boolean ok = TRUE
		boolean reallyDelete = TRUE
		
		if IsUndefined(rtnVal.OK)
			rtnVal.OK = ok
			rtnVal.ReallyDelete = reallyDelete
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			rtnVal.Status = status
		end
		
		return rtnVal
	end */
	
	override function assoc CBDelete(object dapiCtx, recarray nodeVals, integer options, dynamic context)
		
		assoc rtnVal
		dynamic apiError
		string errMsg
		
		integer status = DAPI.OK
		boolean ok = TRUE
		
		dynamic prgCtx = dapiCtx.fPrgCtx
		dynamic dbconnect = prgCtx.fDBConnect
		dynamic connect = dbconnect.fConnection
		dynamic dbr
		string query
		
		list customAttrTables = {
			'EDPM_ATTRS_CON1'
		}
		
		record nodeRec
		for nodeRec in nodeVals
			string attrTable
			for attrTable in customAttrTables
				if nodeRec.SubType == 136
					query = Str.Format(
						"DELETE FROM " + attrTable + 
						" WHERE DATAID = %1 and PARENTID = %2 and OWNERID = %3", nodeRec.DATAID, nodeRec.PARENTID, nodeRec.OWNERID
					)
					if dbconnect.StartTrans()
						dbr = CAPI.Exec(connect, query)
						dbconnect.EndTrans(IsNotError(dbr))
					end
				end
			end
		end
		
		if IsUndefined(rtnVal.OK)
			rtnVal.OK = ok
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			rtnVal.Status = status
		end
		return rtnVal
	end
	
end
