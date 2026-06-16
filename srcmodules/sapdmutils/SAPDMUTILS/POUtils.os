package SAPDMUTILS

public object POUtils inherits SAPDMUTILS::SapdmutilsRoot

	
	
	
	public function Boolean AddToBoxFromRequest( Object PrgCtx, DAPINODE node, Record request )
	
		Boolean 	result =false
		Assoc 		boxInfo = Assoc.CreateAssoc()
					boxInfo.updateRSI = FALSE
					boxInfo.updateStatus = FALSE
					boxInfo.updateLocation = FALSE
					boxInfo.bSynchDates = FALSE
		
		boxInfo.BoxID =( isFeature(request,'box_id') && length(request.box_id)>0 ) ?Str.StringToInteger(request.box_id) :undefined
		boxInfo.BoxName =( isFeature(request,'box_name') && length(request.box_name)>0 ) ?request.box_name :undefined
		
		List fieldValues = Assoc.Items( boxInfo )
		if !(undefined in fieldValues)
			Assoc retVal =  $Physicalobjects.Utils.AddToBox( prgCtx, boxInfo, node.pID, { Str.ValueToString(node.pID) } )
			if retVal.ok
				result = true
			end
		end
	
		return result
	end

	public function Assoc AdjustPOFields(Object prgCtx,Integer subtype,Dynamic mtProperies)
		String  paramRMFieldsToShow =  $sapdmutils.utils.getParam(prgCtx,'physobj_pofields_to_show')
		List settingsList = Str.StringToValue(paramRMFieldsToShow)
		List pair
		List pair2
		List rmFieldsToShow  
		Dynamic theField
		
		String fieldName
	 
	 
		Assoc sapPOExtras = Assoc.CreateAssoc()
		Integer cnt = 1
		Assoc extra
		
		for theField in mtProperies
			boolean found = false
			for pair in settingsList
				if (pair[1]==subtype)
					rmFieldsToShow = pair[2]
					
					for pair2 in rmFieldsToShow
						fieldName = pair2[1]
						if (Str.Cmp(theField.FIELDNAME,fieldName)==0)
							if (pair2[2]!='')
									theField.fieldDisplay=pair2[2]
							end		
							extra = Assoc.CreateAssoc()
							extra.readOnly = pair2[3]
							extra.hidden = pair2[4]
							sapPOExtras.(fieldName) = extra
							cnt += 1
							found = true 
						end	
						 
					end
					
				end
			end
			if (!found)
						extra = Assoc.CreateAssoc()
						extra.readOnly = false
						extra.hidden = false
						sapPOExtras.(theField.FIELDNAME) = extra
			end
		end
		return sapPOExtras
	end

	/*
		"docDate"
	 "recordType"
	"fileStatus"
	"statusDate"
	"rimsReceivedDate"
	"essential"
	"vitalRecordCycle"
	"nextReviewDate"
	"official"
	"storage"
	"rimsAccession"
	"rimssubject"
	"rsi"
	"rimsOriginator"
	"rimsAddressee"
	"rimsSentTo"
	"rimsEstablishment"
	*/
	public function List AdjustRMFields(Object prgCtx,Integer subtype,Assoc fieldsToShow,Assoc fieldsOrder)
		String  paramRMFieldsToShow =  $sapdmutils.utils.getParam(prgCtx,'physobj_rmfields_to_show')
		List settingsList = Str.StringToValue(paramRMFieldsToShow)
		List pair
		List pair2
		List rmFieldsToShow 
		
		
		String fieldName
		Integer ii
		Assoc theField
		List sapRMFieldsOrder = List.Allocate(0)
		Integer cnt = 1
		
		for pair in settingsList
			if (pair[1]==subtype)
				rmFieldsToShow = pair[2]
				for pair2 in rmFieldsToShow
					fieldName = pair2[1]
					if (IsFeature(fieldsOrder,fieldName))
						ii = fieldsOrder.(fieldName)
						theField = fieldsToShow.(ii)
						theField.Add = true
						if (pair2[2]!='')
								theField.Label=pair2[2]
						end		
						theField.AddReq=pair2[3]
						theField.Disabled=pair2[4]
						sapRMFieldsOrder = List.setAdd(sapRMFieldsOrder, ii)
						cnt += 1
					end
				end
			end
		end
		return sapRMFieldsOrder
	end

	
	
	
	public function Boolean AssignLocatorFromRequest( Object PrgCtx, DAPINODE node, Dynamic request )
	
		Boolean 	result = false
		Assoc 		locationInfo
		
		locationInfo.area =( isFeature(request,'locator_area') && length(request.locator_area)>0 ) ?request.locator_area :undefined
		locationInfo.facility =( isFeature(request,'locator_facility') && length(request.locator_facility)>0 ) ?request.locator_facility :undefined
		locationInfo.Locator =( isFeature(request,'locator_locator') && length(request.locator_locator)>0 ) ?request.locator_locator :undefined
		
		List fieldValues = Assoc.Items( locationInfo )
		if !(undefined in fieldValues)
			locationInfo.BoxID = node.pID
			Assoc retVal = $Physicalobjects.Utils.AssignLocator( prgCtx, locationInfo )
			if retVal.ok
				result = true
			end
		end
		
		return result
	end

	
	
	
	public function Boolean BorrowFromRequest( Object PrgCtx, DAPINODE node, Record request )
		
		Boolean		result =false
		
		List 		itemtoaction = {Str.ValueToString(node.pID)}
		Record 		borrowInfo = RecArray.CreateRecord( {'BorrowDate','recallDate','user_ID','user_name', \
													     'obtainedBy_ID','obtainedBy_Name','comment','location'} )
		
		borrowInfo.BorrowDate =( isFeature(request,'borrowDate') && length(request.borrowDate)>0 ) ?request.borrowDate :undefined
		borrowInfo.recallDate =( isFeature(request,'recallDate') && length(request.recallDate)>0 ) ?request.recallDate :undefined
		borrowInfo.user_ID =( isFeature(request,'user_ID') && request.user_ID!='0' ) ?request.user_ID :undefined
		borrowInfo.user_name =( isFeature(request,'user_name') ) ?request.user_name :undefined
		borrowInfo.obtainedBy_ID =( isFeature(request,'obtainedBy_ID') ) ?request.obtainedBy_ID :undefined
		borrowInfo.obtainedBy_Name =( isFeature(request,'obtainedBy_Name') ) ?request.obtainedBy_Name :undefined
		borrowInfo.comment =( isFeature(request,'comment') ) ?request.comment :undefined
		borrowInfo.location =( isFeature(request,'location') ) ?request.location :undefined
		
		List fieldValues = RecArray.GetRecord( borrowInfo )
		if !(undefined in fieldValues)
			Assoc retval = $Sapdmcreatescreenpo.BorrowOnCreate.ActionItems( prgCtx, borrowInfo, itemtoaction )
			if retVal.ok
				result = true
			end
		end
		return result
	end

	/*
	Author: Oleg Khripko
	Purpose: ???????????? ???????????? ???? ?? ???????
	*/
	
	public function Assoc GenerateFileName( Object prgCtx, DAPINODE term )
		//**Class References Declaration
		Object	RM = $SAPDMUTILS.RMUtils	
		//Object	PARAM = $SAPDMUTILS.ParamUtils
		//**???????????? ????????
		Assoc	retVal = Assoc.CreateAssoc()
				retVal.ok = true
				retVal.errMsg = ""
				retVal.name = ""
		//**???????? ?????? ????
		String 	xECMFileIndex = RM.GetFileIndex( prgCtx, term.pId )
		if !isDefined(xECMFileIndex) || length(xECMFileIndex) <=0
			retVal.errMsg = 'error : can not get file index from specified term'
			retVal.ok = false
			return retVal
		end
		
		retVal.name = Str.Format("%1 %2", xECMFileIndex, term.pName)
	/*			
		Assoc result = $LLIAPI.NodeUtil.IsNameUnique( retVal, parent )
		if result.ok
			return retVal
		else
			retVal += ' '+PARAM.GetSetting("FileDuplicatePrefix")+' '
			String newName
			for i=1 to DAPI.NumSubNodes( parent )
				newName = retVal + Str.ValueToString(i)
				result = $LLIAPI.NodeUtil.IsNameUnique( newName, parent )
				if result.ok
					retVal = newName
					break
				end
			end
		end
	*/
		return retVal
	end

	/*
	Author: Oleg Khripko
	Purpose: ????????? ???????? ???????? "? ???? ????"
	*/
	
	public function String GenerateVolNum( Object prgCtx, DAPINODE parent, String fpNumField, unitId = -1)
		//**Class References Declaration
		Object		PARAM = $SAPDMUTILS.ParamUtils
		//**???????????? ????????
		String 		retVal = ""
		//**????????? ???????????? ?????? ???? ????. ???? ?? ?? ???????? ????? - ?????????? ?????????? ??????
		if 	parent.pSubtype!=$TypePhysicalItemContainer
			return retVal
		end
		//**???????? ???????? ??????????? ?????????? ? ??????????? ?? ? ???
		String		fpNumPrefix = PARAM.getParam(prgCtx,"FilePartNumberPrefix") //--???????, ??????? ?? ??????? ?????? ???????????? ??? ?????? ???? ????
		String		fpNumCurrentPrefix = fpNumPrefix
		String		fpNumPrefixOld = PARAM.getParam(prgCtx,"FilePartNumberOldPrefixList") //--????????, ??????? ?????-???? ????? ?????????????? ??? ?????? ???? ????
		List		fpNumPrefixList = List.SetAdd( Str.Elements(fpNumPrefixOld, ";"), fpNumPrefix )
		String		fpNumLengthStr = unitId==-1 ?PARAM.getParamForCurrentUnit(prgCtx,'LengthOfVolumeNumber') :PARAM.getParam(prgCtx,'LengthOfVolumeNumber',unitId)
		Integer		fpNumLengthTmp = Str.StringToInteger(fpNumLengthStr)
		Integer		fpNumLength = isDefined(fpNumLengthTmp) && (fpNumLengthTmp >0 && fpNumLengthTmp < 101) ?fpNumLengthTmp :0
		//**?????????? ?????? ???????? ???????? ? ???? ???? ??? ???? ????? ??? ?????? ????
		CAPICONNECT LLConnect = prgCtx.fDBConnect.fConnection
		String		sqlStr = "SELECT D.DATAID FROM DTREE D WHERE D.PARENTID=:A2 AND D.SUBTYPE = 411"
					sqlStr = Str.Format( "SELECT fieldvalue FP_NUM FROM physitemext WHERE fieldname=:A1 AND nodeid in (%1)", sqlStr )
		Dynamic		dbResults = CAPI.Exec(LLConnect, sqlStr, fpNumField, parent.pID)
		if isError(dbResults)
			return retVal
		end
		Integer		i, maxval
		String		newVal
		Integer		count = 1 //--?????????? ????? ???? ? ????
		for i=1 to length(dbResults)
	  		//**???????? ????? ???? ???? ??? ????? ???????? ? ??????????? ?? ??????? ?????????? ????? ???? ? ????
	  		for fpNumPrefix in fpNumPrefixList
	  			newVal = Str.Replace(dbResults[i].FP_NUM, fpNumPrefix, "")
	  			maxval = Str.StringToInteger(newVal)
	  			if isDefined(maxVal)
	  				count = maxval>=count ?maxval + 1 :count
	  				break
	  			end
	  		end
		end
	
		retVal = fpNumCurrentPrefix
		Integer	len = length(Str.ValueToString(count))
		retVal += fpNumLength-len > 0 ?Str.Set(fpNumLength-len, "0") :""
		retVal += Str.ValueToString(count)
	
		return retVal
	end

	/*
	Author: Oleg Khripko
	Purpose: ????????? ?????? ??????????????? ???? ????, ?????????? ? ????????? ?????
	*/
	
	public function Assoc GetBoxContent( Object prgCtx, Integer boxId )
		//**???????????? ????????
		Assoc 		retVal = Assoc.CreateAssoc()
					retVal.ok = false
					retVal.errMsg = ""
					retVal.content = List.Allocate(0)
		//**?????????? ?????? ?????? ????? ???, ?????????? ? ?????, ?? ???????	PhysItemCO
		CAPICONNECT	LLConnect = prgCtx.fDbConnect.fConnection
		Dynamic		dbResults = CAPI.Exec(LLConnect, "SELECT NodeID FROM PhysItemCO WHERE BoxID=:A1", BoxId )
		if !isError(dbResults)
			if length( dbResults ) > 0
				retVal.ok = true
				retVal.content = RecArray.ColumnToList(dbResults, "NodeID" )
			else
				retVal.errMsg = Str.Format("Box %1 contains no elements", Str.String(boxId))
			end
		else
			retVal.errMsg = ""
		end
		
		return retVal
	end

	/*
	Author: Oleg Khripko
	Purpose: returns field value for PhysicalItem (DB Table - physitemext; CS Module - Physical Objects)
	*/
	
	public function Dynamic GetFieldValue(Object prgCtx, DAPINODE node, String fieldName)
		//**????????? ????, ??? ??????? ????????? ???????? ???????? ????????: ???????? ????????? ?????? ??? ???????????? ????????
		if !( node.pSubType in {411,412,424} )
			return undefined
		end
		//**???????? ???????? ???? ????? ?????? ? ??
		CAPICONNECT LLConnect = prgCtx.fDBConnect.fConnection
		Dynamic		dbResults = CAPI.Exec(LLConnect,"SELECT * FROM PhysItemExt WHERE NodeID=:A1 AND FieldName=:A2", node.pID, fieldName )
	
		if !IsError( dbResults ) && Length( dbResults ) > 0
			return dbResults[1].FieldValue		
		end
	
		return undefined
	end

	/*
	Author: Oleg Khripko
	Purpose: ????????? ???????? ???????? ???? ???? ? ??????? ????
	*/
	
	public function Date GetFieldValueDate( Object prgCtx, DAPINODE node, String fieldName )
		//**Class References Declaration
		Object		PO = $SAPDMUTILS.POUtils
		//**???????????? ????????
		Date 		retVal
		//**???????? ???????? ?????????? ????????
		Dynamic		dateStr = PO.GetFieldValue( prgCtx, node, fieldName )	
		//**????????? ?????????????? ? ?????? ????
		if isDefined(dateStr)
			List 	dateList = Str.Elements(dateStr, ':')
			retVal = Date.StringToDate(dateList[1],'D/%Y/%m/%d' )
		end
		
		return retVal
	end

	/*
	Author: Oleg Khripko
	Purpose: ???????? ?????? ????????????? ???????? ?? ??????????????
	*/
	
	public function Assoc GetPhysItemData(Object prgCtx, Integer nodeId )
		//**???????????? ????????
		Assoc		retVal = Assoc.CreateAssoc()
					retVal.ok = false
					retVal.errMsg = ""
		//**?????????????? ??????? web-??????? PhysicalObjects
		Object 		poservice = $Service.ServiceRegistry.getItem( "PhysicalObjects" )
		Object 		poserviceTemp =( isDefined(poservice) ) ?OS.NewTemp( poservice ) :undefined
		
		if isDefined( poserviceTemp ) && IsDefined( prgCtx )
			poserviceTemp.SetProgramSession( prgCtx )
			retVal = poserviceTemp.PhysObjGetInfo( nodeId )
			if retVal.ok && !isDefined(retVal.Results)
				retVal.ok = false
				retVal.errMsg = "PhysObjGetInfo method returned empty content"
			end
			OS.Delete( poserviceTemp )
		else
			retVal.errMsg = "Error initializing PhysicalObjects Web-Service"
		end
		
		return retVal
	end

	/*
	Author: Oleg Khripko
	Purpose: Returns string value of specified physitem's property (if defined)
	*/
	
	public function String GetPhysItemProperty(Object prgCtx, DAPINODE node, String Property )
		String 		retval = ""
		Dynamic		value = "", i
		if !isdefined( Property )
			return retVal
		end
		Object 		poservice = $Service.ServiceRegistry.getItem( "PhysicalObjects" )
		Object 		poserviceTemp =( isDefined(poservice) ) ?OS.NewTemp( poservice ) :undefined
		
		if isDefined( poserviceTemp ) && IsDefined( prgCtx )
			poserviceTemp.SetProgramSession( prgCtx )
			Assoc 	PhysItemInfo = poserviceTemp.PhysObjGetInfo( node.pID )		
			if PhysItemInfo.OK && length(PhysItemInfo.Results) > 0
				Dynamic results = PhysItemInfo.Results
				for i=1 to length( results.fPhysicalProperties )
					if results.fPhysicalProperties[i].fFieldName == Property && isDefined(results.fPhysicalProperties[i].fFieldValue)
						value = results.fPhysicalProperties[i].fFieldValue
					end
				end
			end
			OS.Delete( poserviceTemp )
		end
		retVal = Type(value) != StringType ?Str.ValueToString(value) :value
		return retVal
	end

	script GetPrintObjects
	
		/*
		Author: Oleg Khripko
		Purpose: ???????????? ?????? ????? ???, ??????? ? ????????, ??? ??????? ?? ???????? ???????? ???????? ?????? ???????
		*/
		
		function Assoc GetPrintFileParts( Object prgCtx, RecArray recs, RecArray recsNotOk )
			//**???????????? ????????
			Assoc		retVal = $SAPDMUTILS.Utils.GetRetVal()
						retVal.fileParts = RecArray.Create( RecArray.FieldNames(recs) )
						retVal.fpUrl = ""
						retVal.boxes = RecArray.Create( RecArray.FieldNames(recs) )
						retVal.boxUrl = ""
						retVal.recsNonOK = isUnDefined(recsNotOk) ?RecArray.Create( RecArray.FieldNames(recs) ) :recsNotOk
			Assoc		checkVal
			Integer		i = 1
			while i <= length(recs)
				if recs[i].SUBTYPE == $TypePhysicalItem_non_Container
					checkVal = $SAPDMPATCHES.ReportUtils.PrintFilePartUrl(prgCtx, {recs[i].DATAID})
					if checkVal.ok
						RecArray.AddRecord( retVal.fileParts, RecArray.GetRecord(recs, i) )
						i += 1
					else
						RecArray.AddRecord( retVal.recsNonOK, RecArray.GetRecord(recs, i) )
						RecArray.DropRecord( recs, i )
					end
				elseif recs[i].SUBTYPE == $TypePhysicalItemBox
					checkVal = $SAPDMPATCHES.ReportUtils.PrintBoxUrl(prgCtx, {recs[i].DATAID})
					if checkVal.ok
						RecArray.AddRecord( retVal.boxes, RecArray.GetRecord(recs, i) )
						i += 1
					else
						RecArray.AddRecord( retVal.recsNonOK, RecArray.GetRecord(recs, i) )
						RecArray.DropRecord( recs, i )
					end
				else
					RecArray.AddRecord( retVal.recsNonOK, RecArray.GetRecord(recs, i) )
					RecArray.DropRecord( recs, i )
				end
			end
			//**????????? url ??? ?????? ????? ??? ? ???????
			if length(retVal.fileParts) > 0
				checkVal = $SAPDMPATCHES.ReportUtils.PrintFilePartUrl(prgCtx, RecArray.ColumnToList(retVal.fileParts, "DATAID"))
				retVal.fpUrl = checkVal.ok ?checkVal.url :retVal.fpUrl
			end
			if length(retVal.boxes) > 0
				checkVal = $SAPDMPATCHES.ReportUtils.PrintBoxUrl(prgCtx, RecArray.ColumnToList(retVal.boxes, "DATAID"))
				retVal.boxUrl = checkVal.ok ?checkVal.url :retVal.boxUrl
			end
			
			return retVal
		end
	
	endscript

	/*
	Author: Oleg Khripko
	Purpose: ????????????? ???????? ???? ???????? ???? ????
	*/
	
	public function Assoc SetClosedDate( Object prgCtx, DAPINODE node, Date cDateOld, String status )
		//**Class References Declaration
		Object		PO = $SAPDMUTILS.POUtils
		Object		PARAM = $SAPDMUTILS.ParamUtils
		Object		UTILS = $SAPDMUTILS.Utils
		Object		LOG = $SAPDMUTILS.LogUtils
		//**???????????? ????????
		Assoc 		retVal = UTILS.GetRetVal()
		//**Get current field value
		String		fieldName = PARAM.GetParam(prgCtx, "DOCIMPORT_CLOSEDATE_PROP_NAME") //--???????? ????????, ? ??????? ???????????? ???? ????????
		Boolean		needChange = false //--???????, ??????? ?????????? ????????????? ?????????? ???? ????????
		Date		newVal = Date.Now()
		String		cDate = Date.DateToString( newVal, 'D/%Y/%m/%d:%H:%M:%S' )
		//**????????????? ???? ????????, ???? ??? ?? ???????????
		if !isDefined(cDateOld)
			needChange = true
		//**?????????? ?? ?????????
		else
			retVal.ok = true
			retVal.dateClose = cDateOld
			LOG.LogMessage("SAPDMUTILS.POUtils" ,"SetClosedDate :: dateclose doesn't need changes. Current value="+Str.String(cDateOld), 4) //debug		
		end
		//**????????????? ????? ???????? ???? ???????? ? ???????????? ?????????
		if needChange
			retVal.ok = PO.SetFieldValue( prgCtx, node, fieldName, cDate )
			if retVal.ok
				retVal.dateClose = newVal
				LOG.LogMessage("SAPDMUTILS.POUtils" ,"SetClosedDate :: dateclose field successfuly changed. New value="+cDate, 4) //debug
			else
				retVal.errMsg = "Error on changing value for dateclose field. FilePartId=" + Str.String(node.pId)
				LOG.LogMessage("SAPDMUTILS.POUtils" ,"SetClosedDate :: "+retVal.errMsg, 1) //error
			end
		end
		
		return retVal
	end

	/*
	Author: Oleg Khripko
	Description: ????????? ????????? ??????? (???????? ????????????? ???????) ???????????? ?????????
	*/
	
	public function Boolean SetFieldValue(Object prgCtx, DAPINODE node, String fieldName, Dynamic fieldValue)
		//**????????? ????????? ??????, ??? ???????? ?????????? ???????? ???????? ????????
		if !isDefined(node) || !( node.pSubType in {411,412,424} )
			return false
		end	
	
		Dynamic 	oldValue
		Dynamic		dbResults
		CAPICONNECT LLConnect = prgCtx.fDBConnect.fConnection
			
		if !isError( CAPI.StartTransaction( LLConnect ) )
			//**?????????, ??????? ?? ??????? ???????? ????????
			dbResults = CAPI.Exec(LLConnect,"SELECT * FROM PhysItemExt WHERE NodeID=:A1 AND FieldName=:A2", node.pID, fieldName)
			if !IsError( dbResults ) && length( dbResults ) > 0
				//**???? ?? ??????? ?????? ??? ?????????? ???????? ??? ??????? ????????, ?? ?????????????? ??????? ???
				oldValue = dbResults[1].FieldValue
				CAPI.Exec(LLConnect, "DELETE FROM PhysItemExt WHERE NodeID=:A1 AND FieldName=:A2", node.pID, fieldName)
				CAPI.EndTransaction( LLConnect, CAPI.COMMIT )
			end
			//**????????? ????? ??????? ? ?????????? ?????????
			dbResults = CAPI.Exec(LLconnect, "INSERT INTO PhysItemExt (NodeID, FieldName, FieldValue) VALUES (:A1, :A2, :A3)", node.pID, fieldName, fieldValue)
			CAPI.EndTransaction( LLConnect, CAPI.COMMIT )
		end
		//**???? ??????? ??? ??????? - ????????? ?????? ? ??????? ????????? (????? ??????? CS)
		if isDefined( dbResults ) && !isError( dbResults )
			String	auditProperties = fieldName+" ["+Str.ValueToString(oldValue)+"] "+[PHYSOBJ_LABEL.ToSwitch]+" ["+Str.ValueToString(fieldValue)+"] "
			String	auditText = "'" + [PHYSOBJ_LABEL.PhysicalProperties] + "'" + [PHYSOBJ_LABEL.ChangedFrom] + ": " + auditProperties	
			$LLIAPI.AuditSubSystem.Audit( $AuditPOMetadataChanged, prgCtx, node, node.pSubType, Undefined, auditText )
			return true
		end
		
		return false
	end

	/*
	Author: Oleg Khripko
	Purpose: Generates and set all calculated fields in  physical object. Uses setting from sapdm_settings physobj_field_calculation_templates
			 physobj_field_calculation_templates has a structure
			{{'PO Object Type 1',{{'FieldName_1_1','FieldValueTemplate_1_1'},{'FieldName_1_2','FieldValueTemplate_1_2'}}},{'PO Object Type 2',{{'FieldName_2_1','FieldValueTemplate_2_1'},{'FieldName_2_2','FieldValueTemplate_2_2'}}}}
			Example:
			{{'FilePart',{{'FilePartIndex','%FilePartNumber%-%FileNumber%'}}}}
	*/
	
	public function Boolean SetFilePartAttributes( Object prgCtx, DAPINODE node, Integer unitId=-1 )
		//**Class References Declaration
		Object		PARAM = $SAPDMUTILS.ParamUtils
		//**???????????? ????????
		Boolean 	retVal = false
		//**????????? ???????????? ??????
		if !isDefined(node) || !( node.pSubType in {411,412,424} )
			return retVal
		end
		//**Set the volumenum field value
		DAPINODE 	parent = DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, node.pParentID)
		String 		fpNumField = PARAM.getParam(prgCtx,"DOCIMPORT_VOLUMENNUM_PROP_NAME") //--???????? ????????, ? ??????? ???????????? ????? ???? ????
		String 		FieldValue = .GenerateVolNum(prgctx, parent, fpNumField, unitId)
		retVal = .SetFieldValue(prgCtx, node, fpNumField, FieldValue)
		
		String 		tmpSelect ="SELECT d.name, d.dataId FROM DTree d, PhysItemData p WHERE d.DataID=p.MediaTypeID AND p.NodeID=:A1 "
		CAPICONNECT LLConnect = prgCtx.fDBConnect.fConnection
		RecArray 	tmpResult = CAPI.Exec(LLConnect, tmpSelect, node.pId)
	
		Integer 	nodeTypeDataID = !isError(tmpResult) ?tmpResult[1].dataID :undefined
		String 		nodeTypeName = !isError(tmpResult) ?tmpResult[1].name :undefined
		if !isDefined(nodeTypeName)
			return false
		end
		//**???????? ???????? ?????????, ? ??????? ???????????? ??? ???????, ?? ??????? ??? ????????????? ???? ??????? ??????????? ???????? ?????????
		String 		physItemTemplates
		if (unitId<0)
			physItemTemplates = PARAM.getParamForCurrentUnit(prgCtx,'physobj_field_calculation_templates')
		else
			physItemTemplates = PARAM.getParam(prgCtx,'physobj_field_calculation_templates',unitId)
		end
		if (physItemTemplates=='')
			return false
		end
		
		List		physItemTemplatesList = Str.StringToValue(physItemTemplates)
		List 		pair, pair2
		for pair in physItemTemplatesList
			if (Str.CmpI(pair[1],nodeTypeName)==0) || (Str.CmpI(pair[1],Str.ValueToString(nodeTypeDataID))==0)
				for pair2 in pair[2]
					String fieldName = pair2[1]
					String fieldValueTemplate = pair2[2]
					.generateAndSetPOFieldValue(prgCtx, node, fieldName, fieldValueTemplate)
				end
			end
		end
		
		return true
	end

	/*
	Author: Oleg Khripko
	Purpose: ????????? ?????????????? ???? ???? ?? ??????? "<???????????? ??????? ????????????> <? ???? ????>"
	*/
	
	public function Assoc SetFilePartName( Object prgCtx, DAPINODE node, Integer unitId=-1 )
		//**Class References Declaration
		Object		PARAM = $SAPDMUTILS.ParamUtils
		Object		PO = $SAPDMUTILS.POUtils
		Object		RM = $SAPDMUTILS.RMUtils
		Object		UTILS = $SAPDMUTILS.Utils
		//**???????????? ????????
	 	Assoc 	retVal = Assoc.CreateAssoc()
	 			retVal.ok = false
	 			retVal.errMsg = ""
	 			retVal.newName = ""
		//**????????? ???????????? ??????
		if !isDefined(node) || !( node.pSubType in {411,412,424} )
			retVal.errMsg = "Error setting filepart name :: node error"
			return retVal
		end
		//**1. ???????? ???????? ???????? "? ???? ????"
		String 		fpNumField = PARAM.getParam(prgCtx,"DOCIMPORT_VOLUMENNUM_PROP_NAME") //--???????? ????????, ? ??????? ???????????? ????? ???? ????
		String 		fpNum = PO.GetFieldValue(prgCtx, node, fpNumField)
		if !isDefined(fpNum) || length(fpNum) <= 0
			retVal.errMsg = "Error getting filepart number"
			return retVal
		end
		//**2. ???????? ?????? ????????????, ? ???????? ????????? ??????
		Integer		termId = RM.GetTermId(prgCtx, node.pId)
		DAPINODE 	term = DAPI.GetNodeById(prgCtx.DSession().fSession, termId)
		//**????????? ???????????? ???? ????
		retVal.newName = !isError(term) && isDefined(term) ?Str.Format("%1 %2", term.pName, fpNum) :node.pName
		if retVal.newName != node.pName
			//**3. ????????? ?????????????? ???? ????
			Assoc	checkVal = UTILS.renameObject(prgCtx, node, retVal.newName)
			retVal.ok = checkVal.ok
			retVal.errMsg = retVal.ok ?checkVal.errMsg :retVal.errMsg
		end
		
		return retVal
	end

	/*
	Author: Oleg Khripko
	Purpose: ????????????? ???? ???????? ???? ????
	*/
	
	public function Boolean SetOpenedDate( Object prgCtx, DAPINODE node )
		//**Class References Declaration
		Object		PO = $SAPDMUTILS.POUtils
		Object		PARAM = $SAPDMUTILS.ParamUtils
		//**???????????? ????????
		Boolean 	retVal = false
		//**??????? ???????? ??????? ???? ? ??????? ??? ?????? ? ???????? ???? ????????
		String		newVal = Date.DateToString(Date.Now(), "D/%Y/%m/%d:%H:%M:%S")
		//**???????? ??????? ???????? ???? ???????? <dateopen>
		String		oDateField = PARAM.GetParam(prgCtx, "DOCIMPORT_OPENDATE_PROP_NAME") //--???????? ????????, ? ??????? ???????????? ???? ????????
		Date		openedDate = PO.GetFieldValueDate( prgCtx, node, oDateField )
		//**???????? ??????? ???????? ???? ???????? <dateclose>
		String		cDateField = PARAM.GetParam(prgCtx, "DOCIMPORT_CLOSEDATE_PROP_NAME") //--???????? ????????, ? ??????? ???????????? ???? ????????
		Date		closedDate = PO.GetFieldValueDate( prgCtx, node, cDateField )
		if isDefined(openedDate)
			//**???? ???? ???????? ?? ?????? ???? ????????, ?? ????? ????? ???????? ???? ????????
			newVal = isDefined(closedDate) && closedDate < openedDate ?Date.DateToString(closedDate, "D/%Y/%m/%d:%H:%M:%S") :undefined
		elseif isDefined(closedDate)
			newVal = Date.DateToString(closedDate, "D/%Y/%m/%d:%H:%M:%S")
		end
		
		//**????????????? ????? ???????? ??? ???? ????????
		retVal = isDefined(newVal) ?PO.SetFieldValue( prgCtx, node, oDateField, newVal ) :false
	
		return retVal
	end

	/*
	Author: Alexey Goncharov
	Type: Function
	Name: generateAndSetOnFormAllCalculatedPOValues
	Description: Generates and set all calculated fields in  physical object
				Uses setting from opentext.ini physobj_field_calculation_templates
				physobj_field_calculation_templates has a structure
				{{'PO Object Type 1',{{'FieldName_1_1','FieldValueTemplate_1_1'},{'FieldName_1_2','FieldValueTemplate_1_2'}}},{'PO Object Type 2',{{'FieldName_2_1','FieldValueTemplate_2_1'},{'FieldName_2_2','FieldValueTemplate_2_2'}}}}
				Example
				{{'FilePart',{{'FilePartIndex','%FilePartNumber%-%FileNumber%'}}}}
	Parameters:
		prgCtx (Object) - session context object  PrgSession 	
		formItems
		mediaNodeId
		node - the volume (FilePart/"Tom Dela")
	returns formItems
		
	Returns: (String) parameter value 
	*/
	public function Dynamic  generateAndSetOnFormAllCalculatedPOValues(Object prgCtx,Dynamic formItems, integer mediaNodeId, DAPINODE parent)
	 CAPICONNECT LLConnect = prgCtx.fDBConnect.fConnection
		String nodeTypeName
		String tmpSelect ="SELECT DTree.Name AS Name,DTree.DataId as DataId  FROM DTree  WHERE DTree.DataID=:A1 "
		
		RecArray tmpResult = CAPI.Exec( LLConnect, tmpSelect, \
																	mediaNodeId\
															)
		Integer nodeTypeDataID													
		if ( !IsError( tmpResult ) )
			nodeTypeName =  tmpResult[1].Name
			nodeTypeDataID =  tmpResult[1].DataID
		end
		
		if (!IsDefined(nodeTypeName))
			$SAPDMUtils.LogUtils.LogCustomMessage('sapdmpoutils', 'nodeTypeName is not defined')
			Error.Abort()
			return formItems
		end
	
		String paramAllReplaceTemplatesForPhysObjType 
		paramAllReplaceTemplatesForPhysObjType = $sapdmutils.utils.getParamForCurrentUnit(prgCtx,'physobj_field_calculation_templates')
			
		if (paramAllReplaceTemplatesForPhysObjType=='')
			$SAPDMUtils.LogUtils.LogCustomMessage('sapdmpoutils', 'parameter "physobj_field_calculation_templates" is not defined for current Unit')
			Error.Abort()
			return formItems
		end
		List replaceTemplatesForPhysObjTypeList = Str.StringToValue(paramAllReplaceTemplatesForPhysObjType)
		List pair
		boolean found = false
		for pair in replaceTemplatesForPhysObjTypeList
			if (Str.CmpI(pair[1],nodeTypeName)==0) ||  (Str.CmpI(pair[1],Str.ValueToString(nodeTypeDataID))==0)
				
				List pair2
				for pair2 in pair[2]
					String fieldName = pair2[1]
					String fieldValueTemplate = pair2[2]
					Dynamic formItem
					for formItem in formItems
						if (Str.CmpI(formItem.FIELDNAME,fieldName)==0)
							formItem.DEFAULTVAL = .generateAndSetOnFormPOFieldValue( prgCtx,  formItems,  fieldName,  fieldValueTemplate, parent)
							found = true
						end
					end
					 
				end
			end
		end
		if (!found)
			$SAPDMUtils.LogUtils.LogCustomMessage('sapdmpoutils', 'Values in parameter physobj_field_calculation_templates are not correct')
			Error.Abort()
		end
		return formItems
	end

	/*
	Purpose: Generates and set property of PO
	*/
	
	public function String generateAndSetOnFormPOFieldValue(Object prgCtx, Dynamic formItems, String fieldName, String fieldValueTemplate, DAPINODE parent)
	
		String indexTemplate = fieldValueTemplate
	 	Dynamic rec
		for rec	in  formItems
			if (IsDefined(rec.FIELDNAME))
				if (IsDefined(rec.DEFAULTVAL))
					indexTemplate = Str.ReplaceAll(indexTemplate,"%"+rec.FIELDNAME+"%",rec.DEFAULTVAL)
				else
					indexTemplate = Str.ReplaceAll(indexTemplate,"%"+rec.FIELDNAME+"%",'')
				end	
			end
		end
		
		//**???????? ?????? ???? ??? ???????????? ??????? ???? ????
		Integer		termId = $SAPDMUTILS.RMUtils.GetTermId(prgCtx, parent.pId)
		String		fileIdx = termId > 0 ? $SAPDMUTILS.RMUtils.GetFileIndex(prgCtx, termId) :undefined	
		if isDefined(fileIdx)
			indexTemplate = Str.ReplaceAll(indexTemplate, "%RMFileNumber%", fileIdx)
		else
			indexTemplate = Str.ReplaceAll(indexTemplate, "%RMFileNumber%", "")
		end
		 
		return indexTemplate
	end

	/*
	Purpose: Generates and set property of PO
	*/
	
	public function String generateAndSetPOFieldValue(Object prgCtx, DAPINODE node, String fieldName, String fieldValueTemplate)
		//**????????? ???????????? ???????
		if isError(node) || !IsDefined(node)
			return undefined
		end
	
		String 		indexTemplate = fieldValueTemplate
		RecArray 	fields = $SAPDMUTILS.POUtils.getPOAllFieldValues(prgCtx, node)
		if !IsDefined(fields)
			return undefined
		end
		
		Record 		rec
		for rec	in fields
			if IsDefined(rec.FieldName)
				if IsDefined(rec.FieldValue)
					indexTemplate = Str.ReplaceAll(indexTemplate,"%"+rec.FieldName+"%",rec.FieldValue)
				else
					indexTemplate = Str.ReplaceAll(indexTemplate,"%"+rec.FieldName+"%",'')
				end	
			end
		end
		
		Integer		termId = $SAPDMUTILS.RMUtils.GetTermId(prgCtx, node.pId)
		String		fileIdx = termId > 0 ? $SAPDMUTILS.RMUtils.GetFileIndex(prgCtx, termId) :undefined	
		if isDefined(fileIdx)
			indexTemplate = Str.ReplaceAll(indexTemplate, "%RMFileNumber%", fileIdx)
		else
			indexTemplate = Str.ReplaceAll(indexTemplate, "%RMFileNumber%", "")
		end
		
		.SetFieldValue(prgCtx,node,fieldName,indexTemplate)
		
		return indexTemplate
	end

	/*
	Purpose: returns PO all field values
	*/
	
	public function RecArray getPOAllFieldValues(Object prgCtx, DAPINODE node)
		//**????????? ???????????? ??????
		if !isDefined(node) || !( node.pSubType in {411,412,424} )
			return undefined
		end
		CAPICONNECT LLConnect = prgCtx.fDBConnect.fConnection
		Dynamic		dbResults = CAPI.Exec(LLConnect,"SELECT * FROM PhysItemExt WHERE NodeID=:A1", node.pID )
		if !IsError( dbResults ) && Length( dbResults ) > 0
			return dbResults
		end
		
		return undefined
	end

	/*
	Author: Oleg Khripko
	Purpose: ?????????, ????????? ?? ? ??????? ?????????? ???? ?? ???? ?????? "??? ????" ???? "?????". ???? ?? - ?? ????? ???????? ?????? ?????? ????????
	*/
	
	public function Boolean isPrintButtonEnabled( Object prgCtx, Dynamic request )
	
		Integer 	nodeId =( isFeature(request, 'objId') ) ?request.objId :-1
		Dynamic		dbResults
		
		if nodeId == -1
			return false
		else
			String 	sqlStr = "select count(*) as count from dtree where subtype in (411, 424) and parentId=%1"
			dbResults = CAPI.Exec( prgCtx.fDBConnect.fConnection, Str.Format(sqlStr, nodeId) )
	
			if ( !IsError( dbResults ) )
				List StringList = RecArray.ColumnToList(dbResults, 'count')
				if StringList[1] > 0
					return true
				end
			end 
		end
		
		return false
	end

end
