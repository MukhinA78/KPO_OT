package KPOEDPM::Utils

public Object ImportUtils inherits KPOEDPM::KPOEDPMRoot
	
	
	function void _testGetHyperlinksXLSXColumnsFromIndex()
		
		Integer		regID = 9948254
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		Object		dapiCtx = prgCtx.DSession()
		DAPINODE	nodeReg
		dynamic		cs = .getHarvesrSettings( prgCtx )
		dynamic		xs = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
		DAPIVERSION	verReg
		Dynamic		status
		String		uuid, fmpath
		
		nodeReg = DAPI.GetNodeByID(dapiCtx.fSession, regID)
		verReg = DAPI.GetVersion(nodeReg, DAPI.VERSION_GET_CURRENT)
		uuid = KPOEXCELUTILS::Root::Utils.newUUID()
		fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
		status = DAPI.FetchVersion(verReg, fmpath)
		
		Assoc		fileInfo = Assoc{	'file' : fmpath,\
								'file_content_type' : verReg.pMIMETYPE, \
								'file_filelength' : verReg.pFILEDATASIZE, \
								'file_filename' : verReg.pFILENAME }
								
		assoc authData = $DIGITALCATALOG.HarvesterUtils.getAuthToken( prgCtx, cs.DocHarvesterUserID, cs.DocHarvesterUserSecret )
		
		integer headerRowIndex = xs.headerRowIndex
		
		String url = cs.DocHarvesterURL
		JavaObject  wsClient = JavaObject.New( "ru.kporestpackage.RestCall", {} )
		
		if IsError(wsClient)
			//return .err( "ru.kporestpackage.RestCall not finded." )
		end
		
		Object		sysPrefs = $Kernel.SystemPreferences
		String		uploadDir = sysPrefs.GetPathGeneral( 'UploadDirectory' )
		
		Dynamic jRes = wsClient.InvokeMethod( "call", {
			url + "/harvesterFileApi/v1/getXLSXColumnsFromIndex",
			//url + "/harvesterFileApi/v1/getXLSXDataFromIndex",
			assoc{ "Authorization" : authData.data.Authorization },
			"POST", 
			undefined,
			//assoc{ "rowIndex" : '0',"colIndexes":"[0,22]"},
			assoc{ "rowIndex" : "0", "colIndexes":"0,21" },
			assoc{ "file" : fileInfo.file },
			uploadDir} )
		if( !jRes.ok )
			//return jRes
		end
		
		
		Dynamic parseStr = Web.Unescape(jRes.data.body)
		Dynamic parsedData = Web.FromJSON( parseStr )
		if( isUndefined( parsedData ) )
			String errMessage = ""
			switch ( jRes.data.code )
				case ( 400 )
					errMessage = "HTTP Status 400 – Bad Request."
				end
			end
			//return assoc{ "ok" : false, "errMsg" : errMessage }
		end
		if( !parsedData.ok )
			//return parsedData
		end
		
		//return assoc{ "ok" : true, "data" : parsedData }
		integer int = 1
		
	end
	
	function Assoc GetHyperliksFromFile( Object prgCtx, Integer otFileID, Assoc properties )
		
		Assoc		retVal
		Object		dapiCtx = prgCtx.DSession()
		Object		sysPrefs = $Kernel.SystemPreferences
		DAPINODE	nodeReg
		DAPIVERSION	verReg
		Dynamic		cs = .getHarvesrSettings( prgCtx )
		Dynamic		xs = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
		Dynamic		status
		String		uuid, fmpath
		String		uploadDir = sysPrefs.GetPathGeneral( 'UploadDirectory' )
		
		retVal.ok = true
		
		nodeReg = DAPI.GetNodeByID(dapiCtx.fSession, otFileID)
		verReg = DAPI.GetVersion(nodeReg, DAPI.VERSION_GET_CURRENT)
		uuid = KPOEXCELUTILS::Root::Utils.newUUID()
		fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
		status = DAPI.FetchVersion(verReg, fmpath)
		
		Assoc		fileInfo = Assoc{	'file' : fmpath,\
								'file_content_type' : verReg.pMIMETYPE, \
								'file_filelength' : verReg.pFILEDATASIZE, \
								'file_filename' : verReg.pFILENAME }
								
		Assoc authData = $DIGITALCATALOG.HarvesterUtils.getAuthToken( prgCtx, cs.DocHarvesterUserID, cs.DocHarvesterUserSecret )
		
		String url = cs.DocHarvesterURL
		JavaObject  wsClient = JavaObject.New( "ru.kporestpackage.RestCall", {} )
		
		if IsError(wsClient)
			return assoc{ "ok" : false, "errMsg" : "ru.kporestpackage.RestCall not finded." }
		end
		
		Dynamic jRes = wsClient.InvokeMethod( "call", {
			url + "/harvesterFileApi/v1/getXLSXColumnsFromIndex",
			Assoc{ "Authorization" : authData.data.Authorization },
			"POST", 
			undefined,
			properties.requestParameters,
			Assoc{ "file" : fileInfo.file },
			uploadDir} )
		if( !jRes.ok )
			return jRes
		end
		
		Dynamic parseStr = Web.Unescape(jRes.data.body)
		Dynamic parsedData = Web.FromJSON( parseStr )
		if( isUndefined( parsedData ) )
			String errMessage = ""
			switch ( jRes.data.code )
				case ( 400 )
					errMessage = "HTTP Status 400 – Bad Request."
				end
			end
			return Assoc{ "ok" : false, "errMsg" : errMessage }
		end
		
		if( !parsedData.ok )
			retVal = parsedData
		else
			//some adaptation if it needed
			if isFeature(properties, "linksSettings") && isDefined(properties.linksSettings)
				//some code
				List	data = parsedData.data
				String	tmpHyperlink
				Assoc	tmpCol, colSet
				List	tmpStr
				Integer	fPosition
				
				for tmpStr in data
					for colSet in properties.linksSettings
						tmpCol = tmpStr[colSet.index]
						//tmpHyperlink = undefined
						if isDefined(tmpCol.hiperLink)
							tmpHyperlink = tmpCol.hiperLink
							fPosition = Str.LocateI(tmpHyperlink,colSet.folderPart)
							if isDefined(fPosition)
								tmpHyperlink = colSet.folderPath + tmpHyperlink[(fPosition + Length(colSet.folderPart)):]
							end
							tmpCol.hiperLink = Str.ReplaceAll(tmpHyperlink,'/','\')
						end
						
					end
				end
				
				retVal.data = data
			else
				retVal.data = parsedData.data
			end
			
		end
		
		return	retVal
		
	end
	
	function void _testHyperlinks()
		
		Integer		regID = 9948254 //register ID in OT
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		Dynamic		status
		Assoc		properties
		
		//set properties of request
		properties.requestParameters = Assoc{ "rowIndex" : "0", "colIndexes":"0,21" }
		//set properties for links adaptation
		properties.linksSettings = {
		Assoc{ "index":1, "folderPath":"\\Kpcfpa04\ep$\Eng\SQ-TQ DATABASE\02_Site Query Register\Electronic version of SQs 2014-2024", "folderPart":"Electronic version of SQs 2014-2024" },
		Assoc{ "index":2, "folderPath":"\\kio.kz\CorpRoot$\Operations\Engineering & Project Management\GP Eng Docs\Site Queries\SQ Scanned", "folderPart":"SQ Scanned" }
		}
		
		status = .GetHyperliksFromFile( prgCtx, regID, properties )
		
		integer i = 0
	end
	
	function Assoc getHarvesrSettings( Object prgCtx )
		return CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOEDPM', 'HarvestSettings' )
	end
	
	function Assoc getDataFromExcelFile( Object prgCtx, Integer regID, String methodType = 'ExcelTableFileReader')
		
		Assoc		retVal
		Object		dapiCtx = prgCtx.DSession()
		DAPINODE	nodeReg
		DAPIVERSION	verReg
		Dynamic		status
		Object		fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
		String		uuid, fmpath
		
		
		retVal.ok = true
		retVal.data = {}
		
		if methodType == "ExcelTableFileReader"
			
			//getting data from file
			nodeReg = DAPI.GetNodeByID(dapiCtx.fSession, regID)
			verReg = DAPI.GetVersion(nodeReg, DAPI.VERSION_GET_CURRENT)
			uuid = KPOEXCELUTILS::Root::Utils.newUUID()
			fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
			status = DAPI.FetchVersion(verReg, fmpath)
			status = fileReader.openFile(fmpath)
			
			retVal.data = List.SetUnion( fileReader.data, retVal.data )
			
			fileReader.closeFile()
			OS.Delete(fileReader)
			File.Delete(File.StringToFile( fmpath ) )
			
		elseif methodType == "Harvest"
			
			Dynamic		cs = .getHarvesrSettings( prgCtx )
			//Dynamic		xs = $DIGITALCATALOG.XLSXUtils.getXLSXUploaderSettings( prgCtx )
			
			//fix headerRowIndex
			Assoc xs = Assoc{"headerRowIndex":0}
			
			nodeReg = DAPI.GetNodeByID(dapiCtx.fSession, regID)
			verReg = DAPI.GetVersion(nodeReg, DAPI.VERSION_GET_CURRENT)
			uuid = KPOEXCELUTILS::Root::Utils.newUUID()
			fmpath = $KERNEL.SystemPreferences.GetPrefGeneral("OTHOME",".\\") + "\\temp\\" + uuid
			status = DAPI.FetchVersion(verReg, fmpath)
			
			Assoc		fileInfo = Assoc{	'file' : fmpath,\
								'file_content_type' : verReg.pMIMETYPE, \
								'file_filelength' : verReg.pFILEDATASIZE, \
								'file_filename' : verReg.pFILENAME }
			
			Assoc		authData = $DIGITALCATALOG.HarvesterUtils.getAuthToken( prgCtx, cs.DocHarvesterUserID, cs.DocHarvesterUserSecret )
			Assoc		xlsxResponse = $DIGITALCATALOG.HarvesterUtils.getXLSXDataFromIndex( prgCtx, authData.data.Authorization, fileInfo, cs, xs )
			
			if( !xlsxResponse.ok )
				return Assoc{"ok":true, "errMsg":xlsxResponse.errMsg }
			end
			
			retVal.data = xlsxResponse.data.data
			
		else
			retVal.errMsg = "Unexpected getting data method"
			retVal.ok = false
		end
		
		return retVal
		
	end
	
	function void test()
		
		Object		adminPrgCtx = $sscommon.Utils.getAdminPrgCtx()
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		//Object		prgCtx = $Sapdmutils.UserUtils.GetPrgCtx('TatarE') //prgCtx = $Transmittal.Utils.GetPrgCtx() //prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "TatarE", "pass" )
		Object		dapiCtx = prgCtx.DSession()
		Object		adminDapiCtx = prgCtx.DSession()
		DAPINODE	nodeParent, nodeTempComp
		Dynamic		status
		String		recName, tmpStr
		Assoc		newCompRes, templateCategories, reslocal, dataAttr, dictRow
		String		logFileName = "SQ_import_log.log"
		String		compoundName, revName
		List		data = {}, dataRec = {}, extComp, dates, hypData
		Assoc		createInfo
		Boolean		ok = true
		Integer		tmpInt
		Date		tmpDate
		List		categoriesInfo = {}
		Assoc		catRec, reqRec, linkProp
		Object		llNodeComp, llNodeDoc
		Assoc		properties
		
		//get settings
		Dynamic		iniSQSettings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpoedpm', 'SQClassifications' )
		
		//test test
		//OT constants
		/*Integer		importFolderID = 10480198, \
					compTemplID = 10480193, \*/
		Integer		importFolderID = iniSQSettings.mainfolderID, \
					compTemplID = iniSQSettings.sqTemplateID, \
					regID = 10480199 //register ID in OT
		
		//category info assoc: catID - ID category, req - assoc {<attrname>,<attribute ID>,<column number>,...}}
		//numbering
		Assoc	categoryNum = Assoc{
											//"catID": 10480174,
											"catID": iniSQSettings.SQCatNumberID,
											"req": {
											Assoc{"name":"Area Code", "attrID":3, "colNum":3, "type":"dict", "multy":false, "divider":'', "attr_dict":"Attr_Code", "constant":undefined},
											Assoc{"name":"Sequence Number", "attrID":28, "colNum":6, "type":"int", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Revision", "attrID":24, "colNum":7, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Historical", "attrID":18, "colNum":0, "type":"bool", "multy":false, "divider":'', "attr_dict":"", "constant":true}
											}
									}
		//historical
		Assoc	categoryHis = Assoc{
											//"catID": 10480172,
											"catID": iniSQSettings.SQHistCategory,
											"req": {
											Assoc{"name":"Originator Name", "attrID":2, "colNum":9, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Contractor Company / KPO Dept.", "attrID":3, "colNum":10, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Date received by Engineering", "attrID":6, "colNum":11, "type":"date", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Priority", "attrID":7, "colNum":12, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Title", "attrID":8, "colNum":13, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Key Words", "attrID":9, "colNum":0, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":""},
											Assoc{"name":"Discipline", "attrID":10, "colNum":14, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Category", "attrID":11, "colNum":15, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Response by", "attrID":12, "colNum":16, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Sent to Design Company", "attrID":13, "colNum":17, "type":"date", "multy":true, "divider":';', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Received from Design Company", "attrID":14, "colNum":18, "type":"date", "multy":true, "divider":';', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Approved by", "attrID":15, "colNum":19, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Status", "attrID":19, "colNum":20, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Engineering response date", "attrID":16, "colNum":21, "type":"date", "multy":true, "divider":';', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Ref to WKP/ SOW", "attrID":17, "colNum":23, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"TL No./ Comments", "attrID":18, "colNum":24, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined}
											}
									}
		
		//set properties of request
		properties.requestParameters = Assoc{ "rowIndex" : "1", "colIndexes":"0,21" }
		//set properties for links adaptation
		properties.linksSettings = {
									Assoc{ "index":1, "otCompoundName":"Site Query", "folderPath":"\\Kpcfpa04\ep$\Eng\SQ-TQ DATABASE\02_Site Query Register\Electronic version of SQs 2014-2024", "folderPart":"Electronic version of SQs 2014-2024" },
									Assoc{ "index":2, "otCompoundName":"SQ Answer", "folderPath":"\\kio.kz\CorpRoot$\Operations\Engineering & Project Management\GP Eng Docs\Site Queries\SQ Scanned", "folderPart":"SQ Scanned" }
									}
		
		categoriesInfo = { categoryNum, categoryHis }
		
		llNodeDoc = $LLIAPI.LLNodeSubSystem.GetItem( $TypeDocument )
		
		reslocal = .getDataFromExcelFile( prgCtx, regID, 'Harvest')
		
		
		if reslocal.ok
		
			data = reslocal.data
			.LOG( "import started", logFileName )
			
			status = .GetHyperliksFromFile( prgCtx, regID, properties )
			if !(status.ok)
				ok = false
				.LOG( "can't get hyperlinks from file", logFileName )
			else
				hypData = status.data
			end
			
			nodeParent = DAPI.GetNodeByID(dapiCtx.fSession, importFolderID)
			
			nodeTempComp = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, compTemplID )
			
			if IsError( nodeTempComp )
				.LOG( "Compound: template node not found", logFileName )
			else
				/*createInfo = Assoc.CreateAssoc()
				createInfo.useCompInfo = true//set to true
				
				if createInfo.useCompInfo*/
					templateCategories = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, nodeTempComp, true )
						
					if !templateCategories.ok
						.LOG( Str.Format( "can't get categories of template %1", templateCategories.ErrMsg ), logFileName )
						ok = false
					end
				/*end*/
				
				if ok
					for catRec in categoriesInfo
						//adding template attr data
						catRec.catAttrs = $SSCOMMON.Utils.GetAttrDefAndValues(templateCategories.AttrData, catRec.catID )
					end
					
					//temporary
					Integer i = 1, numStr = 0
					
					for dataRec in data
						
						numStr += 1
						///////////////////
						i += 1 //temporary
						/*if i > 15 //i < 10 || i > 65
							continue
						end*/
						/////////////////////
						
						recName = dataRec[1]
						
						if (recName == 'Site Query Number')
							continue
						end
						
						//attributes
						createInfo = Assoc.CreateAssoc()
						createInfo.useCompInfo = true//set to true
						
						/*if createInfo.useCompInfo
							templateCategories = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, nodeTempComp, true )
								
							if !templateCategories.ok
								.LOG( Str.Format( "can't get categories of template %1", templateCategories.ErrMsg ), logFileName )
								ok = false
							end
						end*/
							
						createInfo.AttrData = templateCategories.AttrData
						
						//compound name
						compoundName = Str.Format("%1-%2-%3-%4-%5", dataRec[2], dataRec[3], dataRec[4], dataRec[5], dataRec[6])
						
						//fix empty complete number
						//Integer	comleteNumberCatID = 10480174,completeNumberAttrID = 29
						Integer		comleteNumberCatID = iniSQSettings.SQCatNumberID,completeNumberAttrID = 29
						reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, comleteNumberCatID, completeNumberAttrID, compoundName )
						
						
						for catRec in categoriesInfo
							
							for reqRec in catRec.req
								
								if ( Str.ValueToString(dataRec[reqRec.colNum]) == 'null' || Str.String(dataRec[reqRec.colNum]) == 'null' ) && !( reqRec.colNum == 0 )
									//continue //skip empty value
									dataRec[reqRec.colNum] = undefined 
								end
								
								if ( reqRec.colNum == 0 )
									
									reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, reqRec.constant )
									if !reslocal.ok
										.LOG( Str.Format( "can't set attribute '%1' value '%2' in '%3'", Str.ValueToString(reqRec.Name), Str.ValueToString(reqRec.constant), recName ), logFileName )
									end
									
								else
									
									switch reqRec.type
										
										case "int"
											//need to add multy?
											reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, Str.StringToInteger(dataRec[reqRec.colNum]) )
											if !reslocal.ok
												.LOG( Str.Format( "can't set attribute '%1' value '%2' in '%3'", Str.ValueToString(reqRec.Name), Str.ValueToString(dataRec[reqRec.colNum]), recName ), logFileName )
											end
										end
										
										case "str"
											//need to add multy?
											reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, dataRec[reqRec.colNum] )
											if !reslocal.ok
												.LOG( Str.Format( "can't set attribute '%1' value '%2' in '%3'", Str.ValueToString(reqRec.Name), dataRec[reqRec.colNum], recName ), logFileName )
											end
										end
										
										case "bool"
											//need add
										end
										
										case "date"
											if reqRec.multy
												dates = Str.Elements(dataRec[reqRec.colNum],reqRec.divider)
												List	values = {}
												//if length(dates) > 0
													//List	values = {}
													for tmpStr in dates
														tmpDate = Date.StringToDate( Str.Trim(tmpStr), "%d/%m/%Y" )
														if isDefined(tmpDate)
															values = List.SetAdd( values, tmpDate )
														else
															.LOG( Str.Format( "can't get formatting date '%1' value '%2' for '%3'", Str.ValueToString(reqRec.Name), tmpStr, recName ), logFileName )
														end
													end
													if length(values) > 0
														reslocal = $KPOEDPM.Utils.SetListAttrValue( createInfo.AttrData, catRec.catID, reqRec.attrID, values )
														if !reslocal.ok
															.LOG( Str.Format( "can't set attribute '%1' value '%2' in '%3'", Str.ValueToString(reqRec.Name), Str.String(values), recName ), logFileName )
														end
													else
														reslocal = $KPOEDPM.Utils.SetListAttrValue( createInfo.AttrData, catRec.catID, reqRec.attrID, {undefined} )
													end
												/*else
													
												end*/
											else
												tmpDate = Date.StringToDate( Str.Trim(dataRec[reqRec.colNum]), "%d/%m/%Y" )
												if isDefined(tmpDate)
													reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, tmpDate )
													if !reslocal.ok
														.LOG( Str.Format( "can't set attribute '%1' value '%2' for '%3'", reqRec.Name, dataRec[reqRec.colNum], recName ), logFileName )
													end
												else
													reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, undefined ) //set empty
													.LOG( Str.Format( "can't get formatting date '%1' value '%2' for '%3'", reqRec.Name, dataRec[reqRec.colNum], recName ), logFileName )
												end
											end
											
										end
										
										case "dict"
											//need to add multy?
											dataAttr = catRec.catAttrs.(reqRec.attrID)
											if isDefined(dataAttr)
												dictRow = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(prgCtx, dataAttr.DictionaryTableName, reqRec.attr_dict, dataRec[reqRec.colNum])
												if(dictRow.ok)
													tmpInt = dictRow.value.Attr_RecordID
													reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, tmpInt )
												else
													reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, undefined ) //set empty
													.LOG( Str.Format( "can't get attribute '%1' id from dictionary for record %2", reqRec.Name, recName ), logFileName )
												end
											else
												.LOG( Str.Format( "can't get dictionary attribute '%1' from category for %2", Str.ValueToString(reqRec.Name), recName ), logFileName )
											end
										end
										
										default
											.LOG( Str.Format( "there are no rules for attribute '%1' from category for %2", Str.ValueToString(reqRec.Name), recName ), logFileName )
										end
										
									end
									
								end
							end
							
						end
						
						//search compound by name
						extComp = DAPI.ListSubNodes( nodeParent, Str.Format( " Name like '%1' ", compoundName ) )
						
						if ( Length(extComp) == 0 )
						
							//create compound
							newCompRes = $KPOEDPM.Utils.CreateCompoundByTempl( prgCtx, /*compTemplID, */nodeTempComp, importFolderID, compoundName, createInfo )
							
							if !newCompRes.ok
								.LOG( Str.Format("creation compound error: %1", newCompRes.errMsg), logFileName )
								continue
							end
							
							if isUndefined(dataRec[7]) || ( dataRec[7] == '' )
								revName = 'REV 00'
							else
								revName = dataRec[7]
							end
							
							//add documents
							List hyps = hypData[numStr]
							for linkProp in properties.linksSettings
								//check link
								if isUndefined( hyps[linkProp.index].hiperLink )
									.LOG( Str.Format("there is no link to '%2': compound - '%1'", recName, linkProp.otCompoundName ), logFileName )
									continue
								end
								if !( File.Exists(hyps[linkProp.index].hiperLink) )
									.LOG( Str.Format("'%3' file doesn't exist: link - '%1', compound - '%2'", hyps[linkProp.index].hiperLink, recName, linkProp.otCompoundName ), logFileName )
									continue
								end
								
								//find sub-compound
								List	subComp = DAPI.ListSubNodes( newCompRes.node, Str.Format( " Name like '%1' ", linkProp.otCompoundName ) )
								if Length(subComp) == 0
									.LOG( Str.Format("can't find subnode '%1' for '%2'", linkProp.otCompoundName , recName), logFileName )
									continue
								end
								
								if File.IsDir( hyps[linkProp.index].hiperLink )
									String	name
									Boolean	foundMaster = false
									for name in File.FileList(hyps[linkProp.index].hiperLink)
										
										if File.IsDir( name )
											.LOG( Str.Format("'%3' file is a folder and need manually uploading: link - '%1', compound - '%2'", name, recName, linkProp.otCompoundName ), logFileName )
											continue
										end
										
										//file info
										String	mimeType
										Integer	intExt
										Assoc	fileInfo
										Assoc	opts
										
										fileInfo.filename = File.GetName(name)
										intExt = Str.RChr( fileInfo.filename, "." )
										if ( IsDefined( intExt ) )
											fileInfo.fileType = fileInfo.filename[ intExt + 1 : ]
										else
											fileInfo.fileType = undefined
										end
										mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( fileInfo.fileType )
										fileInfo.mimeType = Str.Trim( mimeType )
										fileInfo.versionFile = WEB.decodeForURL( Str.ReplaceAll(name, '\\\\', '\') )
										fileInfo.inheritNode = subComp[1]
										fileInfo.platform = DAPI.PLATFORM_WINDOWS
										
										if isDefined( Str.LocateI(fileInfo.filename, compoundName) ) && !foundMaster
											foundMaster = true
											opts = Assoc{"inheritNode":subComp[1], "orderingOverride":0}
										else
											opts = Assoc{"inheritNode":subComp[1]}
										end
										
										status = llNodeDoc.NodeAlloc(
											subComp[1],
											Assoc{"en":fileInfo.filename},
											opts,
											Undefined
										)
										if !(status.ok)
											.LOG( Str.Format("can't alloc node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, name ), logFileName )
											continue
										end
										DAPINODE	allocNode = status.node
										status = llNodeDoc.NodeCreate(
											allocNode,
											subComp[1],
											fileInfo
										)
										if !(status.ok)
											.LOG( Str.Format("can't create node '%1' file '%3' for '%2' Error:'%4'", linkProp.otCompoundName , recName, name, status.errMsg ), logFileName )
											continue
										end
										
										//Add version
										Assoc versionInfo  = Assoc.CreateAssoc()
										versionInfo.filename = fileInfo.filename
										//versionInfo.fileType = fileInfo.fileType //determined automatically
										versionInfo.mimeType = fileInfo.mimeType
										versionInfo.VersionFile = fileInfo.versionFile
										versionInfo.platform = DAPI.PLATFORM_WINDOWS
										
										status = llNodeDoc.NodeAddVersion( allocNode, versionInfo )
										if !(status.ok)
											.LOG( Str.Format("can't create version '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, name ), logFileName )
											DAPI.DeleteNode(allocNode)
										end
										
									end
									DAPI.UpdateNode(subComp[1], false)
									if !foundMaster
										.LOG( Str.Format("can't find master file for '%1' in '%2'", linkProp.otCompoundName , recName ), logFileName )
									end
									//.LOG( Str.Format("'%3' is folder: link - '%1', compound - '%2'", hyps[linkProp.index].hiperLink, recName, linkProp.otCompoundName ), logFileName )
								else
									//file info
									String	mimeType
									Integer	intExt
									Assoc	fileInfo
									
									fileInfo.filename = File.GetName(hyps[linkProp.index].hiperLink)
									intExt = Str.RChr( fileInfo.filename, "." )
									if ( IsDefined( intExt ) )
										fileInfo.fileType = fileInfo.filename[ intExt + 1 : ]
									else
										fileInfo.fileType = undefined
									end
									mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( fileInfo.fileType )
									fileInfo.mimeType = Str.Trim( mimeType )
									fileInfo.versionFile = WEB.decodeForURL( Str.ReplaceAll(hyps[linkProp.index].hiperLink, '\\\\', '\') )
									fileInfo.inheritNode = subComp[1]
									fileInfo.platform = DAPI.PLATFORM_WINDOWS
									
									status = llNodeDoc.NodeAlloc(
										subComp[1],
										Assoc{"en":fileInfo.filename},
										Assoc{"inheritNode":subComp[1], "orderingOverride":0},
										Undefined
									)
									if !(status.ok)
										.LOG( Str.Format("can't alloc node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										continue
									end
									DAPINODE	allocNode = status.node
									status = llNodeDoc.NodeCreate(
										allocNode,
										subComp[1],
										fileInfo
									)
									if !(status.ok)
										.LOG( Str.Format("can't create node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										continue
									end
									
									//Add version
									Assoc versionInfo  = Assoc.CreateAssoc()
									versionInfo.filename = fileInfo.filename
									//versionInfo.fileType = fileInfo.fileType //determined automatically
									versionInfo.mimeType = fileInfo.mimeType
									versionInfo.VersionFile = fileInfo.versionFile
									versionInfo.platform = DAPI.PLATFORM_WINDOWS
									
									status = llNodeDoc.NodeAddVersion( allocNode, versionInfo )
									if !(status.ok)
										.LOG( Str.Format("can't create version '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										DAPI.DeleteNode(allocNode)
									end
								end
								
							end
							
							//create release
							status = $LLIAPI.ReleasePkg.ReleaseCreate( DAPI.GetNodeByID( adminDapiCtx.fSession, DAPI.BY_DATAID, newCompRes.nodeId ), $TypeRelease, Assoc{"en":revName, "ru_RU":''} )
							if !status.ok
								.LOG( Str.Format( "release creation error: compound - %1, release - %2", compoundName, revName ), logFileName )
							end
						
						else
							
							if isUndefined(dataRec[7]) || ( dataRec[7] == '' )
								revName = 'REV 00'
							else
								revName = dataRec[7]
							end
							
							llNodeComp = $LLIAPI.LLNodeSubsystem.GetItem( extComp[1].pSubType )
							
							//update comp node category
							status = llNodeComp.NodeCategoriesUpdate( extComp[1], createInfo.AttrData )
							if !status.ok
								.LOG( Str.Format( "update compound category error: '%1' compound - %2, release - %3", status.errMsg, compoundName, revName ), logFileName )
							end
							
							//delete files
							DAPINODE	oldFile
							DAPINODE	subCompOld
							for subCompOld in DAPI.ListSubNodes(extComp[1])
								for oldFile in DAPI.ListSubNodes(subCompOld)
									status = $LLIAPI.LLNodeSubsystem.GetItem( oldFile.pSubType ).NodeDelete( oldFile )
									if !status.ok
										.LOG( Str.Format( "can't delete previous file: '%1' compound - %2, release - %3", oldFile.pName, compoundName, revName ), logFileName )
									end
								end
								DAPI.UpdateNode(subCompOld, false)
							end
							
							DAPI.UpdateNode(extComp[1], false)
							
							//add documents
							List hyps = hypData[numStr]
							for linkProp in properties.linksSettings
								//check link
								if isUndefined( hyps[linkProp.index].hiperLink )
									.LOG( Str.Format("there is no link to '%2': compound - '%1'", recName, linkProp.otCompoundName ), logFileName )
									continue
								end
								if !( File.Exists(hyps[linkProp.index].hiperLink) )
									.LOG( Str.Format("'%3' file doesn't exist: link - '%1', compound - '%2'", hyps[linkProp.index].hiperLink, recName, linkProp.otCompoundName ), logFileName )
									continue
								end
								
								//find sub-compound
								List	subComp = DAPI.ListSubNodes( newCompRes.node, Str.Format( " Name like '%1' ", linkProp.otCompoundName ) )
								if Length(subComp) == 0
									.LOG( Str.Format("can't find subnode '%1' for '%2'", linkProp.otCompoundName , recName), logFileName )
									continue
								end
								
								if File.IsDir( hyps[linkProp.index].hiperLink )
									
									String	name
									Boolean	foundMaster = false
									for name in File.FileList(hyps[linkProp.index].hiperLink)
										
										if File.IsDir( name )
											.LOG( Str.Format("'%3' file is a folder and need manually uploading: link - '%1', compound - '%2'", name, recName, linkProp.otCompoundName ), logFileName )
											continue
										end
										
										//file info
										String	mimeType
										Integer	intExt
										Assoc	fileInfo
										Assoc	opts
										
										fileInfo.filename = File.GetName(name)
										intExt = Str.RChr( fileInfo.filename, "." )
										if ( IsDefined( intExt ) )
											fileInfo.fileType = fileInfo.filename[ intExt + 1 : ]
										else
											fileInfo.fileType = undefined
										end
										mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( fileInfo.fileType )
										fileInfo.mimeType = Str.Trim( mimeType )
										fileInfo.versionFile = WEB.decodeForURL( Str.ReplaceAll(name, '\\\\', '\') )
										fileInfo.inheritNode = subComp[1]
										fileInfo.platform = DAPI.PLATFORM_WINDOWS
										
										if isDefined( Str.LocateI(fileInfo.filename, compoundName) ) && !foundMaster
											foundMaster = true
											opts = Assoc{"inheritNode":subComp[1], "orderingOverride":0}
										else
											opts = Assoc{"inheritNode":subComp[1]}
										end
										
										status = llNodeDoc.NodeAlloc(
											subComp[1],
											Assoc{"en":fileInfo.filename},
											opts,
											Undefined
										)
										if !(status.ok)
											.LOG( Str.Format("can't alloc node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, name ), logFileName )
											continue
										end
										DAPINODE	allocNode = status.node
										status = llNodeDoc.NodeCreate(
											allocNode,
											subComp[1],
											fileInfo
										)
										if !(status.ok)
											.LOG( Str.Format("can't create node '%1' file '%3' for '%2' Error:'%4'", linkProp.otCompoundName , recName, name, status.errMsg ), logFileName )
											continue
										end
										
										//Add version
										Assoc versionInfo  = Assoc.CreateAssoc()
										versionInfo.filename = fileInfo.filename
										//versionInfo.fileType = fileInfo.fileType //determined automatically
										versionInfo.mimeType = fileInfo.mimeType
										versionInfo.VersionFile = fileInfo.versionFile
										versionInfo.platform = DAPI.PLATFORM_WINDOWS
										
										status = llNodeDoc.NodeAddVersion( allocNode, versionInfo )
										if !(status.ok)
											.LOG( Str.Format("can't create version '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, name ), logFileName )
											DAPI.DeleteNode(allocNode)
										end
										
									end
									DAPI.UpdateNode(subComp[1], false)
									if !foundMaster
										.LOG( Str.Format("can't find master file for '%1' in '%2'", linkProp.otCompoundName , recName ), logFileName )
									end
									//.LOG( Str.Format("'%3' is folder: link - '%1', compound - '%2'", hyps[linkProp.index].hiperLink, recName, linkProp.otCompoundName ), logFileName )
								else//if file isdir
									//file info
									String	mimeType
									Integer	intExt
									Assoc	fileInfo
									
									fileInfo.filename = File.GetName(hyps[linkProp.index].hiperLink)
									intExt = Str.RChr( fileInfo.filename, "." )
									if ( IsDefined( intExt ) )
										fileInfo.fileType = fileInfo.filename[ intExt + 1 : ]
									else
										fileInfo.fileType = undefined
									end
									mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( fileInfo.fileType )
									fileInfo.mimeType = Str.Trim( mimeType )
									fileInfo.versionFile = WEB.decodeForURL( Str.ReplaceAll(hyps[linkProp.index].hiperLink, '\\\\', '\') )
									fileInfo.inheritNode = subComp[1]
									fileInfo.platform = DAPI.PLATFORM_WINDOWS
									
									status = llNodeDoc.NodeAlloc(
										subComp[1],
										Assoc{"en":fileInfo.filename},
										Assoc{"inheritNode":subComp[1], "orderingOverride":0},
										Undefined
									)
									if !(status.ok)
										.LOG( Str.Format("can't alloc node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										continue
									end
									DAPINODE	allocNode = status.node
									status = llNodeDoc.NodeCreate(
										allocNode,
										subComp[1],
										fileInfo
									)
									if !(status.ok)
										.LOG( Str.Format("can't create node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										continue
									end
									
									//Add version
									Assoc versionInfo  = Assoc.CreateAssoc()
									versionInfo.filename = fileInfo.filename
									//versionInfo.fileType = fileInfo.fileType //determined automatically
									versionInfo.mimeType = fileInfo.mimeType
									versionInfo.VersionFile = fileInfo.versionFile
									versionInfo.platform = DAPI.PLATFORM_WINDOWS
									
									status = llNodeDoc.NodeAddVersion( allocNode, versionInfo )
									if !(status.ok)
										.LOG( Str.Format("can't create version '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										DAPI.DeleteNode(allocNode)
									end
									DAPI.UpdateNode(subComp[1], false)
								end
								
							end
							
							//create release
							status = $LLIAPI.ReleasePkg.ReleaseCreate( DAPI.GetNodeByID( adminDapiCtx.fSession, DAPI.BY_DATAID, extComp[1].pID ), $TypeRelease, Assoc{"en":revName, "ru_RU":''} )
							if !status.ok
								.LOG( Str.Format( "release creation error: compound - %1, release - %2", compoundName, revName ), logFileName )
							end
							//.LOG( Str.Format( "compound exists: compound - %1, release - %2", compoundName, revName ), logFileName )
						end
						
					end
				end
			end
			.LOG( "import finished", logFileName )
		else
			.LOG( "can't get data from excel file", logFileName )
		end
	end
	
	function void test2023()
		
		Object		adminPrgCtx = $sscommon.Utils.getAdminPrgCtx()
		Object		prgCtx = $sscommon.Utils.getAdminPrgCtx()
		//Object		prgCtx = $Sapdmutils.UserUtils.GetPrgCtx('TatarE') //prgCtx = $Transmittal.Utils.GetPrgCtx() //prgCtx = LLIAPI::APIObjects::PrgSession.GetPrgCtx( "TatarE", "pass" )
		Object		dapiCtx = prgCtx.DSession()
		Object		adminDapiCtx = prgCtx.DSession()
		DAPINODE	nodeParent, nodeTempComp
		Dynamic		status
		String		recName, tmpStr
		Assoc		newCompRes, templateCategories, reslocal, dataAttr, dictRow
		String		logFileName = "SQ_import_log2023.log"
		String		compoundName, revName
		List		data = {}, dataRec = {}, extComp, dates, hypData
		Assoc		createInfo
		Boolean		ok = true
		Integer		tmpInt
		Date		tmpDate
		List		categoriesInfo = {}
		Assoc		catRec, reqRec, linkProp
		Object		llNodeComp, llNodeDoc
		Assoc		properties
		
		//get settings
		Dynamic		iniSQSettings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpoedpm', 'SQClassifications' )
		
		//OT constants
		/*Integer		importFolderID = 10480198, \
					compTemplID = 10480193, \
					regID = 10480200 //register ID in OT*/
		
		Integer		importFolderID = iniSQSettings.mainfolderID, \
					compTemplID = iniSQSettings.sqTemplateID, \
					regID = 10480200
					
		//category info assoc: catID - ID category, req - assoc {<attrname>,<attribute ID>,<column number>,...}}
		//numbering
		Assoc	categoryNum = Assoc{
											//"catID": 10480174,
											"catID": iniSQSettings.SQCatNumberID,
											"req": {
											Assoc{"name":"Area Code", "attrID":3, "colNum":3, "type":"dict", "multy":false, "divider":'', "attr_dict":"Attr_Code", "constant":undefined},
											Assoc{"name":"Sequence Number", "attrID":28, "colNum":6, "type":"int", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Revision", "attrID":24, "colNum":7, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Historical", "attrID":18, "colNum":0, "type":"bool", "multy":false, "divider":'', "attr_dict":"", "constant":true}
											}
									}
		//historical
		Assoc	categoryHis = Assoc{
											//"catID": 10480172,
											"catID": iniSQSettings.SQHistCategory,
											"req": {
											Assoc{"name":"Originator Name", "attrID":2, "colNum":9, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Contractor Company / KPO Dept.", "attrID":3, "colNum":10, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Date received by Engineering", "attrID":6, "colNum":11, "type":"date", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Priority", "attrID":7, "colNum":12, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Title", "attrID":8, "colNum":13, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Key Words", "attrID":9, "colNum":8, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Discipline", "attrID":10, "colNum":14, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Category", "attrID":11, "colNum":15, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Response by", "attrID":12, "colNum":16, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Sent to Design Company", "attrID":13, "colNum":17, "type":"date", "multy":true, "divider":';', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Received from Design Company", "attrID":14, "colNum":18, "type":"date", "multy":true, "divider":';', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Approved by", "attrID":15, "colNum":19, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Status", "attrID":19, "colNum":20, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Engineering response date", "attrID":16, "colNum":21, "type":"date", "multy":true, "divider":';', "attr_dict":"", "constant":undefined},
											Assoc{"name":"Ref to WKP/ SOW", "attrID":17, "colNum":23, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined},
											Assoc{"name":"TL No./ Comments", "attrID":18, "colNum":24, "type":"str", "multy":false, "divider":'', "attr_dict":"", "constant":undefined}
											}
									}
		
		//set properties of request
		properties.requestParameters = Assoc{ "rowIndex" : "1", "colIndexes":"0,21" }
		//set properties for links adaptation
		properties.linksSettings = {
									Assoc{ "index":1, "otCompoundName":"Site Query", "folderPath":"\\Kpcfpa04\ep$\Eng\SQ-TQ DATABASE\02_Site Query Register\Electronic version of SQs 2014-2024", "folderPart":"Electronic version of SQs 2014-2021" },
									Assoc{ "index":2, "otCompoundName":"SQ Answer", "folderPath":"\\kio.kz\CorpRoot$\Operations\Engineering & Project Management\GP Eng Docs\Site Queries\SQ Scanned", "folderPart":"SQ Scanned" }
									}
		
		categoriesInfo = { categoryNum, categoryHis }
		
		llNodeDoc = $LLIAPI.LLNodeSubSystem.GetItem( $TypeDocument )
		
		reslocal = .getDataFromExcelFile( prgCtx, regID, 'Harvest')
		
		
		if reslocal.ok
		
			data = reslocal.data
			.LOG( "import started", logFileName )
			
			status = .GetHyperliksFromFile( prgCtx, regID, properties )
			if !(status.ok)
				ok = false
				.LOG( "can't get hyperlinks from file", logFileName )
			else
				hypData = status.data
			end
			
			nodeParent = DAPI.GetNodeByID(dapiCtx.fSession, importFolderID)
			
			nodeTempComp = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, compTemplID )
			
			if IsError( nodeTempComp )
				.LOG( "Compound: template node not found", logFileName )
			else
				/*createInfo = Assoc.CreateAssoc()
				createInfo.useCompInfo = true//set to true
				
				if createInfo.useCompInfo*/
					templateCategories = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, nodeTempComp, true )
						
					if !templateCategories.ok
						.LOG( Str.Format( "can't get categories of template %1", templateCategories.ErrMsg ), logFileName )
						ok = false
					end
				/*end*/
				
				if ok
					for catRec in categoriesInfo
						//adding template attr data
						catRec.catAttrs = $SSCOMMON.Utils.GetAttrDefAndValues(templateCategories.AttrData, catRec.catID )
					end
					
					//temporary
					Integer i = 1, numStr = 0
					
					for dataRec in data
						
						numStr += 1
						///////////////////
						i += 1 //temporary
						/*if i > 15 //i < 10 || i > 65
							continue
						end*/
						/////////////////////
						
						recName = dataRec[1]
						
						if (recName == 'Site Query Number')
							continue
						end
						
						//attributes
						createInfo = Assoc.CreateAssoc()
						createInfo.useCompInfo = true//set to true
						
						/*if createInfo.useCompInfo
							templateCategories = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, nodeTempComp, true )
								
							if !templateCategories.ok
								.LOG( Str.Format( "can't get categories of template %1", templateCategories.ErrMsg ), logFileName )
								ok = false
							end
						end*/
							
						createInfo.AttrData = templateCategories.AttrData
						
						//compound name
						compoundName = Str.Format("%1-%2-%3-%4-%5", dataRec[2], dataRec[3], dataRec[4], dataRec[5], dataRec[6])
						
						//fix empty complete number
						//Integer	comleteNumberCatID = 10480174,completeNumberAttrID = 29
						Integer		comleteNumberCatID = iniSQSettings.SQCatNumberID,completeNumberAttrID = 29
						reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, comleteNumberCatID, completeNumberAttrID, compoundName )
						
						
						for catRec in categoriesInfo
							
							for reqRec in catRec.req
								
								if ( Str.ValueToString(dataRec[reqRec.colNum]) == 'null' || Str.String(dataRec[reqRec.colNum]) == 'null' ) && !( reqRec.colNum == 0 )
									//continue //skip empty value
									dataRec[reqRec.colNum] = undefined 
								end
								
								if ( reqRec.colNum == 0 )
									
									reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, reqRec.constant )
									if !reslocal.ok
										.LOG( Str.Format( "can't set attribute '%1' value '%2' in '%3'", Str.ValueToString(reqRec.Name), Str.ValueToString(reqRec.constant), recName ), logFileName )
									end
									
								else
									
									switch reqRec.type
										
										case "int"
											//need to add multy?
											reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, Str.StringToInteger(dataRec[reqRec.colNum]) )
											if !reslocal.ok
												.LOG( Str.Format( "can't set attribute '%1' value '%2' in '%3'", Str.ValueToString(reqRec.Name), Str.ValueToString(dataRec[reqRec.colNum]), recName ), logFileName )
											end
										end
										
										case "str"
											//need to add multy?
											reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, dataRec[reqRec.colNum] )
											if !reslocal.ok
												.LOG( Str.Format( "can't set attribute '%1' value '%2' in '%3'", Str.ValueToString(reqRec.Name), dataRec[reqRec.colNum], recName ), logFileName )
											end
										end
										
										case "bool"
											//need add
										end
										
										case "date"
											if reqRec.multy
												dates = Str.Elements(dataRec[reqRec.colNum],reqRec.divider)
												List	values = {}
												//if length(dates) > 0
													//List	values = {}
													for tmpStr in dates
														tmpDate = Date.StringToDate( Str.Trim(tmpStr), "%d/%m/%Y" )
														if isDefined(tmpDate)
															values = List.SetAdd( values, tmpDate )
														else
															.LOG( Str.Format( "can't get formatting date '%1' value '%2' for '%3'", Str.ValueToString(reqRec.Name), tmpStr, recName ), logFileName )
														end
													end
													if length(values) > 0
														reslocal = $KPOEDPM.Utils.SetListAttrValue( createInfo.AttrData, catRec.catID, reqRec.attrID, values )
														if !reslocal.ok
															.LOG( Str.Format( "can't set attribute '%1' value '%2' in '%3'", Str.ValueToString(reqRec.Name), Str.String(values), recName ), logFileName )
														end
													else
														reslocal = $KPOEDPM.Utils.SetListAttrValue( createInfo.AttrData, catRec.catID, reqRec.attrID, {undefined} )
													end
												/*else
													
												end*/
											else
												tmpDate = Date.StringToDate( Str.Trim(dataRec[reqRec.colNum]), "%d/%m/%Y" )
												if isDefined(tmpDate)
													reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, tmpDate )
													if !reslocal.ok
														.LOG( Str.Format( "can't set attribute '%1' value '%2' for '%3'", reqRec.Name, dataRec[reqRec.colNum], recName ), logFileName )
													end
												else
													reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, undefined ) //set empty
													.LOG( Str.Format( "can't get formatting date '%1' value '%2' for '%3'", reqRec.Name, dataRec[reqRec.colNum], recName ), logFileName )
												end
											end
											
										end
										
										case "dict"
											//need to add multy?
											dataAttr = catRec.catAttrs.(reqRec.attrID)
											if isDefined(dataAttr)
												dictRow = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(prgCtx, dataAttr.DictionaryTableName, reqRec.attr_dict, dataRec[reqRec.colNum])
												if(dictRow.ok)
													tmpInt = dictRow.value.Attr_RecordID
													reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, tmpInt )
												else
													reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(createInfo.AttrData, catRec.catID, reqRec.attrID, undefined ) //set empty
													.LOG( Str.Format( "can't get attribute '%1' id from dictionary for record %2", reqRec.Name, recName ), logFileName )
												end
											else
												.LOG( Str.Format( "can't get dictionary attribute '%1' from category for %2", Str.ValueToString(reqRec.Name), recName ), logFileName )
											end
										end
										
										default
											.LOG( Str.Format( "there are no rules for attribute '%1' from category for %2", Str.ValueToString(reqRec.Name), recName ), logFileName )
										end
										
									end
									
								end
							end
							
						end
						
						//search compound by name
						extComp = DAPI.ListSubNodes( nodeParent, Str.Format( " Name like '%1' ", compoundName ) )
						
						if ( Length(extComp) == 0 )
						
							//create compound
							newCompRes = $KPOEDPM.Utils.CreateCompoundByTempl( prgCtx, /*compTemplID, */nodeTempComp, importFolderID, compoundName, createInfo )
							
							if !newCompRes.ok
								.LOG( Str.Format("creation compound error: %1", newCompRes.errMsg), logFileName )
								continue
							end
							
							if isUndefined(dataRec[7]) || ( dataRec[7] == '' )
								revName = 'REV 00'
							else
								revName = dataRec[7]
							end
							
							//add documents
							List hyps = hypData[numStr]
							for linkProp in properties.linksSettings
								//check link
								if isUndefined( hyps[linkProp.index].hiperLink )
									.LOG( Str.Format("there is no link to '%2': compound - '%1'", recName, linkProp.otCompoundName ), logFileName )
									continue
								end
								if !( File.Exists(hyps[linkProp.index].hiperLink) )
									.LOG( Str.Format("'%3' file doesn't exist: link - '%1', compound - '%2'", hyps[linkProp.index].hiperLink, recName, linkProp.otCompoundName ), logFileName )
									continue
								end
								
								//find sub-compound
								List	subComp = DAPI.ListSubNodes( newCompRes.node, Str.Format( " Name like '%1' ", linkProp.otCompoundName ) )
								if Length(subComp) == 0
									.LOG( Str.Format("can't find subnode '%1' for '%2'", linkProp.otCompoundName , recName), logFileName )
									continue
								end
								
								if File.IsDir( hyps[linkProp.index].hiperLink )
									String	name
									Boolean	foundMaster = false
									for name in File.FileList(hyps[linkProp.index].hiperLink)
										
										if File.IsDir( name )
											.LOG( Str.Format("'%3' file is a folder and need manually uploading: link - '%1', compound - '%2'", name, recName, linkProp.otCompoundName ), logFileName )
											continue
										end
										
										//file info
										String	mimeType
										Integer	intExt
										Assoc	fileInfo
										Assoc	opts
										
										fileInfo.filename = File.GetName(name)
										intExt = Str.RChr( fileInfo.filename, "." )
										if ( IsDefined( intExt ) )
											fileInfo.fileType = fileInfo.filename[ intExt + 1 : ]
										else
											fileInfo.fileType = undefined
										end
										mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( fileInfo.fileType )
										fileInfo.mimeType = Str.Trim( mimeType )
										fileInfo.versionFile = WEB.decodeForURL( Str.ReplaceAll(name, '\\\\', '\') )
										fileInfo.inheritNode = subComp[1]
										fileInfo.platform = DAPI.PLATFORM_WINDOWS
										
										if isDefined( Str.LocateI(fileInfo.filename, compoundName) ) && !foundMaster
											foundMaster = true
											opts = Assoc{"inheritNode":subComp[1], "orderingOverride":0}
										else
											opts = Assoc{"inheritNode":subComp[1]}
										end
										
										status = llNodeDoc.NodeAlloc(
											subComp[1],
											Assoc{"en":fileInfo.filename},
											opts,
											Undefined
										)
										if !(status.ok)
											.LOG( Str.Format("can't alloc node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, name ), logFileName )
											continue
										end
										DAPINODE	allocNode = status.node
										status = llNodeDoc.NodeCreate(
											allocNode,
											subComp[1],
											fileInfo
										)
										if !(status.ok)
											.LOG( Str.Format("can't create node '%1' file '%3' for '%2' Error:'%4'", linkProp.otCompoundName , recName, name, status.errMsg ), logFileName )
											continue
										end
										
										//Add version
										Assoc versionInfo  = Assoc.CreateAssoc()
										versionInfo.filename = fileInfo.filename
										//versionInfo.fileType = fileInfo.fileType //determined automatically
										versionInfo.mimeType = fileInfo.mimeType
										versionInfo.VersionFile = fileInfo.versionFile
										versionInfo.platform = DAPI.PLATFORM_WINDOWS
										
										status = llNodeDoc.NodeAddVersion( allocNode, versionInfo )
										if !(status.ok)
											.LOG( Str.Format("can't create version '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, name ), logFileName )
											DAPI.DeleteNode(allocNode)
										end
										
									end
									DAPI.UpdateNode(subComp[1], false)
									if !foundMaster
										.LOG( Str.Format("can't find master file for '%1' in '%2'", linkProp.otCompoundName , recName ), logFileName )
									end
									//.LOG( Str.Format("'%3' is folder: link - '%1', compound - '%2'", hyps[linkProp.index].hiperLink, recName, linkProp.otCompoundName ), logFileName )
								else
									//file info
									String	mimeType
									Integer	intExt
									Assoc	fileInfo
									
									fileInfo.filename = File.GetName(hyps[linkProp.index].hiperLink)
									intExt = Str.RChr( fileInfo.filename, "." )
									if ( IsDefined( intExt ) )
										fileInfo.fileType = fileInfo.filename[ intExt + 1 : ]
									else
										fileInfo.fileType = undefined
									end
									mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( fileInfo.fileType )
									fileInfo.mimeType = Str.Trim( mimeType )
									fileInfo.versionFile = WEB.decodeForURL( Str.ReplaceAll(hyps[linkProp.index].hiperLink, '\\\\', '\') )
									fileInfo.inheritNode = subComp[1]
									fileInfo.platform = DAPI.PLATFORM_WINDOWS
									
									status = llNodeDoc.NodeAlloc(
										subComp[1],
										Assoc{"en":fileInfo.filename},
										Assoc{"inheritNode":subComp[1], "orderingOverride":0},
										Undefined
									)
									if !(status.ok)
										.LOG( Str.Format("can't alloc node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										continue
									end
									DAPINODE	allocNode = status.node
									status = llNodeDoc.NodeCreate(
										allocNode,
										subComp[1],
										fileInfo
									)
									if !(status.ok)
										.LOG( Str.Format("can't create node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										continue
									end
									
									//Add version
									Assoc versionInfo  = Assoc.CreateAssoc()
									versionInfo.filename = fileInfo.filename
									//versionInfo.fileType = fileInfo.fileType //determined automatically
									versionInfo.mimeType = fileInfo.mimeType
									versionInfo.VersionFile = fileInfo.versionFile
									versionInfo.platform = DAPI.PLATFORM_WINDOWS
									
									status = llNodeDoc.NodeAddVersion( allocNode, versionInfo )
									if !(status.ok)
										.LOG( Str.Format("can't create version '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										DAPI.DeleteNode(allocNode)
									end
								end
								
							end
							
							//create release
							status = $LLIAPI.ReleasePkg.ReleaseCreate( DAPI.GetNodeByID( adminDapiCtx.fSession, DAPI.BY_DATAID, newCompRes.nodeId ), $TypeRelease, Assoc{"en":revName, "ru_RU":''} )
							if !status.ok
								.LOG( Str.Format( "release creation error: compound - %1, release - %2", compoundName, revName ), logFileName )
							end
						
						else
							
							if isUndefined(dataRec[7]) || ( dataRec[7] == '' )
								revName = 'REV 00'
							else
								revName = dataRec[7]
							end
							
							llNodeComp = $LLIAPI.LLNodeSubsystem.GetItem( extComp[1].pSubType )
							
							//update comp node category
							status = llNodeComp.NodeCategoriesUpdate( extComp[1], createInfo.AttrData )
							if !status.ok
								.LOG( Str.Format( "update compound category error: '%1' compound - %2, release - %3", status.errMsg, compoundName, revName ), logFileName )
							end
							
							//delete files
							DAPINODE	oldFile
							DAPINODE	subCompOld
							for subCompOld in DAPI.ListSubNodes(extComp[1])
								for oldFile in DAPI.ListSubNodes(subCompOld)
									status = $LLIAPI.LLNodeSubsystem.GetItem( oldFile.pSubType ).NodeDelete( oldFile )
									if !status.ok
										.LOG( Str.Format( "can't delete previous file: '%1' compound - %2, release - %3", oldFile.pName, compoundName, revName ), logFileName )
									end
								end
								DAPI.UpdateNode(subCompOld, false)
							end
							
							DAPI.UpdateNode(extComp[1], false)
							
							//add documents
							List hyps = hypData[numStr]
							for linkProp in properties.linksSettings
								//check link
								if isUndefined( hyps[linkProp.index].hiperLink )
									.LOG( Str.Format("there is no link to '%2': compound - '%1'", recName, linkProp.otCompoundName ), logFileName )
									continue
								end
								if !( File.Exists(hyps[linkProp.index].hiperLink) )
									.LOG( Str.Format("'%3' file doesn't exist: link - '%1', compound - '%2'", hyps[linkProp.index].hiperLink, recName, linkProp.otCompoundName ), logFileName )
									continue
								end
								
								//find sub-compound
								List	subComp = DAPI.ListSubNodes( newCompRes.node, Str.Format( " Name like '%1' ", linkProp.otCompoundName ) )
								if Length(subComp) == 0
									.LOG( Str.Format("can't find subnode '%1' for '%2'", linkProp.otCompoundName , recName), logFileName )
									continue
								end
								
								if File.IsDir( hyps[linkProp.index].hiperLink )
									
									String	name
									Boolean	foundMaster = false
									for name in File.FileList(hyps[linkProp.index].hiperLink)
										
										if File.IsDir( name )
											.LOG( Str.Format("'%3' file is a folder and need manually uploading: link - '%1', compound - '%2'", name, recName, linkProp.otCompoundName ), logFileName )
											continue
										end
										
										//file info
										String	mimeType
										Integer	intExt
										Assoc	fileInfo
										Assoc	opts
										
										fileInfo.filename = File.GetName(name)
										intExt = Str.RChr( fileInfo.filename, "." )
										if ( IsDefined( intExt ) )
											fileInfo.fileType = fileInfo.filename[ intExt + 1 : ]
										else
											fileInfo.fileType = undefined
										end
										mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( fileInfo.fileType )
										fileInfo.mimeType = Str.Trim( mimeType )
										fileInfo.versionFile = WEB.decodeForURL( Str.ReplaceAll(name, '\\\\', '\') )
										fileInfo.inheritNode = subComp[1]
										fileInfo.platform = DAPI.PLATFORM_WINDOWS
										
										if isDefined( Str.LocateI(fileInfo.filename, compoundName) ) && !foundMaster
											foundMaster = true
											opts = Assoc{"inheritNode":subComp[1], "orderingOverride":0}
										else
											opts = Assoc{"inheritNode":subComp[1]}
										end
										
										status = llNodeDoc.NodeAlloc(
											subComp[1],
											Assoc{"en":fileInfo.filename},
											opts,
											Undefined
										)
										if !(status.ok)
											.LOG( Str.Format("can't alloc node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, name ), logFileName )
											continue
										end
										DAPINODE	allocNode = status.node
										status = llNodeDoc.NodeCreate(
											allocNode,
											subComp[1],
											fileInfo
										)
										if !(status.ok)
											.LOG( Str.Format("can't create node '%1' file '%3' for '%2' Error:'%4'", linkProp.otCompoundName , recName, name, status.errMsg ), logFileName )
											continue
										end
										
										//Add version
										Assoc versionInfo  = Assoc.CreateAssoc()
										versionInfo.filename = fileInfo.filename
										//versionInfo.fileType = fileInfo.fileType //determined automatically
										versionInfo.mimeType = fileInfo.mimeType
										versionInfo.VersionFile = fileInfo.versionFile
										versionInfo.platform = DAPI.PLATFORM_WINDOWS
										
										status = llNodeDoc.NodeAddVersion( allocNode, versionInfo )
										if !(status.ok)
											.LOG( Str.Format("can't create version '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, name ), logFileName )
											DAPI.DeleteNode(allocNode)
										end
										
									end
									DAPI.UpdateNode(subComp[1], false)
									if !foundMaster
										.LOG( Str.Format("can't find master file for '%1' in '%2'", linkProp.otCompoundName , recName ), logFileName )
									end
									//.LOG( Str.Format("'%3' is folder: link - '%1', compound - '%2'", hyps[linkProp.index].hiperLink, recName, linkProp.otCompoundName ), logFileName )
								else//if file isdir
									//file info
									String	mimeType
									Integer	intExt
									Assoc	fileInfo
									
									fileInfo.filename = File.GetName(hyps[linkProp.index].hiperLink)
									intExt = Str.RChr( fileInfo.filename, "." )
									if ( IsDefined( intExt ) )
										fileInfo.fileType = fileInfo.filename[ intExt + 1 : ]
									else
										fileInfo.fileType = undefined
									end
									mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( fileInfo.fileType )
									fileInfo.mimeType = Str.Trim( mimeType )
									fileInfo.versionFile = WEB.decodeForURL( Str.ReplaceAll(hyps[linkProp.index].hiperLink, '\\\\', '\') )
									fileInfo.inheritNode = subComp[1]
									fileInfo.platform = DAPI.PLATFORM_WINDOWS
									
									status = llNodeDoc.NodeAlloc(
										subComp[1],
										Assoc{"en":fileInfo.filename},
										Assoc{"inheritNode":subComp[1], "orderingOverride":0},
										Undefined
									)
									if !(status.ok)
										.LOG( Str.Format("can't alloc node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										continue
									end
									DAPINODE	allocNode = status.node
									status = llNodeDoc.NodeCreate(
										allocNode,
										subComp[1],
										fileInfo
									)
									if !(status.ok)
										.LOG( Str.Format("can't create node '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										continue
									end
									
									//Add version
									Assoc versionInfo  = Assoc.CreateAssoc()
									versionInfo.filename = fileInfo.filename
									//versionInfo.fileType = fileInfo.fileType //determined automatically
									versionInfo.mimeType = fileInfo.mimeType
									versionInfo.VersionFile = fileInfo.versionFile
									versionInfo.platform = DAPI.PLATFORM_WINDOWS
									
									status = llNodeDoc.NodeAddVersion( allocNode, versionInfo )
									if !(status.ok)
										.LOG( Str.Format("can't create version '%1' file '%3' for '%2'", linkProp.otCompoundName , recName, hyps[linkProp.index].hiperLink ), logFileName )
										DAPI.DeleteNode(allocNode)
									end
									DAPI.UpdateNode(subComp[1], false)
								end
								
							end
							
							//create release
							status = $LLIAPI.ReleasePkg.ReleaseCreate( DAPI.GetNodeByID( adminDapiCtx.fSession, DAPI.BY_DATAID, extComp[1].pID ), $TypeRelease, Assoc{"en":revName, "ru_RU":''} )
							if !status.ok
								.LOG( Str.Format( "release creation error: compound - %1, release - %2", compoundName, revName ), logFileName )
							end
							//.LOG( Str.Format( "compound exists: compound - %1, release - %2", compoundName, revName ), logFileName )
						end
						
					end
				end
			end
			.LOG( "import finished", logFileName )
		else
			.LOG( "can't get data from excel file", logFileName )
		end
	end
	
end
