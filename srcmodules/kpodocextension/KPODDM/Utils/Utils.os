package KPODDM::Utils

public Object Utils inherits KPODDM::KPODDMRoot
	public list containersSubTypes = {0,136,751,846} //$TypeFolder, $TypeCompoundDoc, $TypeEmailFolder, 846
	
	public function Assoc BuildLogContext(
		String source = "",
		Integer workID = undefined,
		Integer subWorkID = undefined,
		Integer taskID = undefined,
		Assoc extra = assoc{}
	)
		Assoc logContext = assoc{
			"SOURCE": $KPODDM.isNotEmpty(source) ? source : "KPO DDM process",
			"WFID": workID,
			"SUBWFID": subWorkID,
			"TASKID": taskID
		}
		
		if $KPODDM.isNotEmpty(extra)
			Assoc.Merge(logContext, extra)
		end
		
		return logContext
	end
	
	public function Assoc PrepareNotifyLogContext(Assoc logContext = assoc{})
		logContext = $KPODDM.ifNULL(logContext, assoc{})
		
		if $KPODDM.isEmpty(logContext, "SOURCE")
			logContext.SOURCE = "KPO DDM process"
		end
		
		return logContext
	end
	
	private function Assoc ExtendLogContext(Assoc logContext, Assoc extra = assoc{})
		Assoc result = Assoc.Copy(logContext)
		if $KPODDM.isNotEmpty(extra)
			Assoc.Merge(result, extra)
		end
		return result
	end
	
	public function assoc CheckError(object prgCtx, dynamic data, string errMsg = undefined)
		object dbConnect = prgCtx.fDBConnect
		string errDetail

		assoc res = dbConnect.CheckError( data )

		//	Is data an Error?
		if !res.ok
			errDetail = .GetErrorDetail(errMsg, data, res.errorList)
			return $KPODDM.err(errDetail)
		//	Is data an error Assoc?
		elseif ( Type( data ) == Assoc.AssocType and  data.ok == false and \
				 ( Assoc.IsKey( data, "errMsg" ) or Assoc.IsKey( data, "apiError" ) ) )

			res = dbConnect.CheckError( data.apiError )

			errMsg = isDefined( errMsg ) ? errMsg : data.errMsg

			//	Is apiError an Error?
			if !res.ok
				errDetail = .GetErrorDetail(errMsg, data.apiError, res.errorList)
				return $KPODDM.err(errDetail)
			end
		end

		return $KPODDM.ok()
	end
	
	private function string GetErrorDetail(String errMsg,  Dynamic apiError, List errorList)
		string detail
		//	Do we have an error list?
		if length( errorList ) > 0

			Assoc	element
			Integer	i
			detail = [WebLL_ErrMsg.ErrorStack] + Str.LF

			for ( i = 1; i <= Length( errorList ); i += 1 )

				element = errorList[ i ]

				detail += Str.Format( "----> %1)  %2:%3:%4%5", \
									  i, \
									  Str.ValueToString( element.error ), \
									  element.errMsg, \
									  element.detail, \
									  Str.LF )
			end
		end

		return detail
	end
	
	function shortRet(Assoc res, Object obj = Undefined)
		if !res.ok
			if IsDefined(obj)
				OS.Delete(obj)
			end
			return res
		end
	end
	
	public function Assoc readExcelToList(String path)
		
		Object	fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
		Assoc res = fileReader.openFile(path)
		if !res.ok
			OS.Delete(fileReader)
			return res
		end
			
		res = fileReader.readNextRow()
		if !res.ok
			return res
		end
			
		if IsUndefined(res.row)
			OS.Delete(fileReader)
			return $KPODDM.err([KPODDM_ERROR.ExcelFileIsEmpty])
		end
		
		List data
		
		while IsDefined(res.row)
			data = {@data, res.row}	
			res = fileReader.readNextRow()
			if !res.ok
				fileReader.closeFile()
				OS.Delete(fileReader)
				break
			end
		end //end of column reading
			
		fileReader.closeFile()
		OS.Delete(fileReader)
		
		return $KPODDM.ok(data)
	end
	
	public function Assoc prepareExcelTemplate(String path, Assoc dataDDM, List columns, List data, Integer disciplineColNum)		
		Object ExcelWorkbook = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelWorkbook)
		
		Assoc res = ExcelWorkbook.createWorkbook()
		.shortRet(res, ExcelWorkbook)
		
		res = ExcelWorkbook.createSheet('Document Distribution Matrix')
		
		Assoc titleStyleProps = Assoc{
			'font': Assoc{
				'bold': true,
				'size': 14,
				'font-family': 'Arial'
			},
			'valign': 'center'
		}
		res = ExcelWorkbook.createCellStyle(titleStyleProps)
		.shortRet(res, ExcelWorkbook)
		Dynamic titleStyle = res.style
		
		Assoc labelStyleProps = Assoc{
			'font': Assoc{
				'bold': true,
				'size': 12,
				'font-family': 'Arial'
			}
		}
		res = ExcelWorkbook.createCellStyle(labelStyleProps)
		.shortRet(res, ExcelWorkbook)
		Dynamic labelStyle = res.style
		
		Assoc legendStyleProps = Assoc{
			'border': Assoc{
				'around': 1, 
				'color': 'BLACK'
			},
			'font': Assoc{
				'bold': true,
				'size': 12,
				'font-family': 'Arial'
			},
			'background': 'YELLOW'
		}
		res = ExcelWorkbook.createCellStyle(legendStyleProps)
		.shortRet(res, ExcelWorkbook)
		Dynamic legendStyle = res.style
		
		Assoc generalDataStyleProps = Assoc{
			'font': Assoc{
				'size': 12,
				'font-family': 'Arial'
			}
		}
		res = ExcelWorkbook.createCellStyle(generalDataStyleProps)
		.shortRet(res, ExcelWorkbook)
		Dynamic generalDataStyle = res.style
		
		Assoc columnHeaderStyleProps = Assoc{
			'border': Assoc{
				'around': 1, 
				'color': 'BLACK'
			},
			'align': 'center',
			'valign': 'center', 
			'wrap': false,
			'font': Assoc{
				'bold': true,
				'size': 9,
				'font-family': 'Arial'
			}
		}
		res = ExcelWorkbook.createCellStyle(columnHeaderStyleProps)
		.shortRet(res, ExcelWorkbook)
		Dynamic columnHeaderStyle = res.style
		
		Assoc columnBlueHeaderStyleProps = Assoc{
			'border': Assoc{
				'around': 1, 
				'color': 'BLACK'
			},
			'align': 'center',
			'valign': 'center', 
			'wrap': true,
			'font': Assoc{
				'bold': true,
				'size': 9,
				'font-family': 'Arial'
			},
			'background': 'PALE_BLUE',
			'rotation': 90
		}
		res = ExcelWorkbook.createCellStyle(columnBlueHeaderStyleProps)
		.shortRet(res, ExcelWorkbook)
		Dynamic columnBlueHeaderStyle = res.style
	
		Assoc generalCellStyleProps = Assoc{
			'border': Assoc{
				'around': 1, 
				'color': 'BLACK'
			},
			'wrap': false,
			'font': Assoc{
				'size': 9,
				'font-family': 'Arial'
			}
		}
		res = ExcelWorkbook.createCellStyle(generalCellStyleProps)
		.shortRet(res, ExcelWorkbook)
		Dynamic generalCellStyle = res.style
		
		Assoc generalCellCenterStyleProps = Assoc{
			'border': Assoc{
				'around': 1, 
				'color': 'BLACK'
			},
			'align': 'center',
			'wrap': false,
			'font': Assoc{
				'size': 9,
				'font-family': 'Arial'
			}
		}
		res = ExcelWorkbook.createCellStyle(generalCellCenterStyleProps)
		.shortRet(res, ExcelWorkbook)
		Dynamic generalCellCenterStyle = res.style
		
		Assoc columnUpHeaderStyleProps = Assoc{
			'border': Assoc{
				'around': 1, 
				'color': 'BLACK'
			},
			'align': 'center',
			'valign': 'center', 
			'wrap': true,
			'font': Assoc{
				'size': 9,
				'font-family': 'Arial'
			},
			'rotation': 90
		}
		res = ExcelWorkbook.createCellStyle(columnUpHeaderStyleProps)
		.shortRet(res, ExcelWorkbook)
		Dynamic columnUpHeaderStyle = res.style
		
		//Title
		res = ExcelWorkbook.mergeCells(0, 0, 0, 0, 4)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellValue(0, 0, 0, 'MASTER DOCUMENT REGISTER')
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellStyle(0, 0, 0, titleStyle)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setRowHeight(0, 0, 700)
		.shortRet(res, ExcelWorkbook)
		
		//Contractor
		res = ExcelWorkbook.mergeCells(0, 1, 1, 1, 4)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellValue(0, 1, 0, 'Contractor:')
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellStyle(0, 1, 0, labelStyle)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellValue(0, 1, 1, dataDDM.contractorName)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellStyle(0, 1, 1, generalDataStyle)
		.shortRet(res, ExcelWorkbook)
			
		//Contract Number
		res = ExcelWorkbook.mergeCells(0, 2, 2, 1, 4)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellValue(0, 2, 0, 'Contract Number:')
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellStyle(0, 2, 0, labelStyle)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellValue(0, 2, 1, dataDDM.contractNumber)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellStyle(0, 2, 1, generalDataStyle)
		.shortRet(res, ExcelWorkbook)
		
		//Project Name
		res = ExcelWorkbook.mergeCells(0, 3, 3, 1, 4)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellValue(0, 3, 0, 'Project Name:')
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellStyle(0, 3, 0, labelStyle)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellValue(0, 3, 1, dataDDM.projectName)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellStyle(0, 3, 1, generalDataStyle)
		.shortRet(res, ExcelWorkbook)
		
		//Date
		String dDate
		Object adminCtx = $SSCommon.Utils.getAdminPrgCtx()
		res = $KPODDM.DDMUtils.GetDDMData(adminCtx, undefined, false, dataDDM)
		if !res.ok
			return res
		end
		.shortRet(res, ExcelWorkbook)
		if IsDefined(res.value.Date)
			dDate = Date.DateToString(res.value.Date, '%d/%m/%Y')
		elseif !IsFeature(dataDDM, 'date') || IsUndefined(dataDDM.date) || dataDDM.date == 'null' || dataDDM.date == ''
			dDate = Date.DateToString(Date.Now(), '%d/%m/%Y')
		else 
			dDate = dataDDM.date
		end
		res = ExcelWorkbook.mergeCells(0, 4, 4, 1, 4)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellValue(0, 4, 0, 'Date:')
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellStyle(0, 4, 0, labelStyle)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellValue(0, 4, 1, dDate)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellStyle(0, 4, 1, generalDataStyle)
		.shortRet(res, ExcelWorkbook)
		
		//Legend
		res = ExcelWorkbook.mergeCells(0, 5, 5, 0, 4)
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellValue(0, 5, 0, 'Legend: I = Information; R = Reviewer; A = Comment Consolidator, Approver/Focal Point')
		.shortRet(res, ExcelWorkbook)
		res = ExcelWorkbook.setCellStyle(0, 5, 0, legendStyle)
		.shortRet(res, ExcelWorkbook)
		
		//DDM Columns
		Integer i
		for i = 1 to disciplineColNum - 1
			res = ExcelWorkbook.setCellValue(0, 6, i - 1, columns[i])
			.shortRet(res, ExcelWorkbook)
			res = ExcelWorkbook.setCellStyle(0, 6, i - 1, columnHeaderStyle)
			.shortRet(res, ExcelWorkbook)
		end
		for i = disciplineColNum to Length(columns)
			res = ExcelWorkbook.setCellValue(0, 6, i - 1, columns[i])
			.shortRet(res, ExcelWorkbook)
			res = ExcelWorkbook.setCellStyle(0, 6, i - 1, columnBlueHeaderStyle)
			.shortRet(res, ExcelWorkbook)
			res = ExcelWorkbook.mergeCells(0, 0, 5, i - 1, i - 1)
			.shortRet(res, ExcelWorkbook)
			res = ExcelWorkbook.setCellStyle(0, 0, i - 1, columnUpHeaderStyle)
			.shortRet(res, ExcelWorkbook)
		end
		res = ExcelWorkbook.setRowHeight(0, 6, 2100)
		.shortRet(res, ExcelWorkbook)
		
		//Data
		Integer j
		for i = 1 to Length(data)
			for j = 1 to Length(data[i])
				res = ExcelWorkbook.setCellValue(0, i - 1 + 7, j - 1, data[i][j])
				.shortRet(res, ExcelWorkbook)
				res = ExcelWorkbook.setCellStyle(0, i - 1 + 7, j - 1, j >= disciplineColNum ? generalCellCenterStyle : generalCellStyle)
				.shortRet(res, ExcelWorkbook)
			end
		end
		for j = 1 to Length(columns)
			res = ExcelWorkbook.autoSizeColumn(0, j - 1)
			.shortRet(res, ExcelWorkbook)
		end
		
		res = ExcelWorkbook.setColWidth(0, 2, 13200)
		.shortRet(res, ExcelWorkbook)
		
		res = ExcelWorkbook.freezePane(0, 3, 7)
		.shortRet(res, ExcelWorkbook)
		
		res = ExcelWorkbook.hideColumns(0, 3, 4)
		.shortRet(res, ExcelWorkbook)
		
		res = $KPODDM.DDMUtils.getDocumentRoles(adminCtx)
		.shortRet(res, ExcelWorkbook)
		List values = res.value
		
		res = ExcelWorkbook.setDropDownListToRange(0, 7, 7 + Length(data) - 1, disciplineColNum - 1, Length(columns) - 1, values)
		.shortRet(res, ExcelWorkbook)
		
		res = ExcelWorkbook.saveWorkbookToFile(path)
		.shortRet(res, ExcelWorkbook)
		OS.Delete(ExcelWorkbook)
		
		return $KPODDM.ok()
	end
	
	function prepareExcelTemplate_test()
		String tempFolderPath = $Kernel.FileUtils.GetTempDirWithName('kpoddm')
		String path = Str.Format( '%1%2.xlsx', tempFolderPath, GUID.ToString(GUID.CreateRandom()))
		/*Assoc dataDDM = Assoc{
			'contractorName': 'Contractor Real Name Example',
			'contractNumber': 'CON-TR-ACT-NUM-BER',
			'projectName': 'Project Real Name Example wit long Name may be',
			'date': '3/11/2026'
		}*/
		Assoc dataDDM = Assoc{
//			'contractorName': 'ABB LLP',
//			'contractNumber': 'AP/D/08/2717',
//			'projectName': '2020_12_Test_Pilot'
			'contractorName': 'test',
			'contractNumber': 'test',
			'projectName': 'test'
		}
		List columns = {
			'Document Drawing Number / Ref.',
			'Discipline',
			'Document/Drawing Title',
			'Book index	Book number',
			'Document Status',
			'Discipline One', 
			'Discipline Two',
			'Discipline Three - Project Execution',
			'Discipline Four - Lead Project Execution Engineer'
		}
		List data = {
			{'B0492-6080-CE-AC-REP-00003', 'CIVIL/STRUCTURAL', 'Engineering - Soil Survey', 'A8QT-23C08615-250-CWP-00001-00', 'Draft', '', '', '', ''},
			{'B0492-6000-TC-GD-REG-00100', 'MANAGEMENT', 'CMMS', 'A8QT-23C08615-250-CWP-00001-00', 'In Progress', '', '', '', ''},
			{'B0492-6080-TC-HS-REP-00001', 'TECHNICAL SAFETY', 'Alarp demonstration Report', 'A8QT-23C08615-250-CWP-00001-00', 'Awaiting Approval', '', '', '', ''},
			{'B0492-6080-TC-HS-REP-00002', 'TECHNICAL SAFETY', 'SCE Identification Report', 'A8QT-23C08615-250-CWP-00001-00', 'Approved', '', '', '', ''},
			{'B0492-6080-TC-HS-DIS-00001', 'TECHNICAL SAFETY', 'Safety Equipment and Escape Route Layout - Well 9896', 'A8QT-23C08615-250-CWP-00001-00', 'Canceled', '', '', '', ''},
			{'B0492-6080-TC-HS-DIS-00002', 'TECHNICAL SAFETY', 'Safety Equipment and Escape Route Layout - RBVS 3', '', 'Archived', '', '', '', ''}
			
		}
		Integer disciplineColNum = 6
		
		Assoc res = .prepareExcelTemplate(path, dataDDM, columns, data, disciplineColNum)
		echo(res)
	end
	
	public function Assoc readFileToBytes(String filePath, boolean deleteAfterRead = false)
		File f = File.Open(filePath, File.ReadBinMode)
		if IsError(filePath)
			return $KPODDM.err('Failed to read file %1. Error:%2', {filePath, Str.string(f)})
		end

		Integer blockSize = 32000, blockIndex = 0

		Bytes destFileBytes = Bytes.Allocate(f.pSize)
		Bytes tmpBytes = File.ReadBytes(f, blockSize)

		while !IsError(tmpBytes)
			Bytes.PutBytes(destFileBytes, (blockIndex * blockSize), tmpBytes, Bytes.InPlace)
			tmpBytes = File.ReadBytes(f, blockSize)
			blockIndex += 1
		end
		File.Close(f)
		if deleteAfterRead
			File.Delete(filePath)
		end
		return $KPODDM.ok(destFileBytes)
	end

	public function assoc convertValueToInteger(dynamic value, boolean force = true)
		if $KPODDM.isEmpty(value)
			return force ? $KPODDM.err('value is empty') : $KPODDM.ok(undefined)
		end
		if $KPODDM.isList(value)
			value = value[length(value)]
		end
		if $KPODDM.isString(value)
			value = Str.StringToInteger(value)
			if isError(value) or isUndefined(value)
				return force ? $KPODDM.err('failed to convert value') : $KPODDM.ok(undefined)
			end
		end
		if $KPODDM.isReal(value)
			value = Str.StringToInteger(Str.String(value)) // Only for value ​without fractional part, otherwise result will be undefined
		end
		return $KPODDM.ok(value)
	end
	
	public function assoc convertValueListToIntegers(list values, boolean force = true)
		list outValues
		dynamic value
		for value in values
			assoc res = .convertValueToInteger(value, force)
			if !res.ok
				return res
			end
			outValues = {@outValues, res.value}
		end
		return $KPODDM.ok(outValues)
	end
	
	public function Dynamic unifyRECArray(Dynamic recs)
		if isDefined(recs) && Type(recs) == RecArray.RecArrayType
			List fieldNames = RecArray.FieldNames(recs)
			String fieldName
			for fieldName in fieldNames
				RecArray.RenameField(recs, fieldName, Str.Lower(fieldName))
			end
		elseif  isDefined(recs) && Type(recs) == RecArray.RecordType
			Assoc oldRec = Assoc.FromRecord(recs), newRec

			List fieldNames = Assoc.Keys(oldRec)
			String fieldName
			for fieldName in fieldNames
				newRec.(Str.Lower(fieldName)) = oldRec.(fieldName)
			end
			recs = Assoc.ToRecord(newRec)
		end
		return recs
	end
	
	function Assoc getKIniSettings(Object prgCtx, String IniSection, String IniKeyword, boolean force = true)
		Dynamic res = CAPI.IniGet(prgCtx.fDbConnect.fLogin, IniSection, IniKeyword)
		if isError(res)
			if !force
				return $KPODDM.ok(undefined)
			end
			return $KPODDM.err("Error getting settings for IniSection '%1', IniKeyword '%2': '%3'", {IniSection, IniKeyword, Error.ErrorToString(res)})
		end
		if $KPODDM.isEmpty(res)
			if !force
				return $KPODDM.ok(undefined)
			end
			return $KPODDM.err("Empty settings for IniSection '%1', IniKeyword '%2'", {IniSection, IniKeyword})
		end
		return $KPODDM.ok(res)
	end
	
	public function Date calculateDate(Date theDate, Integer offset)
		if ($KPODDM.isEmpty(theDate))
			return UNDEFINED
		end
		Integer dateDays = Date.DateInteger(theDate)
	    Integer calcDays = dateDays + offset
	    return Date.DateInteger(theDate, calcDays)
	end
	
	public function assoc getNode(object prgCtx, dynamic node)
		if $KPODDM.isEmpty(node)
			return $KPODDM.err("Node is empty")
		end

		dynamic nodeId
		if $KPODDM.isInteger(node)
			nodeId = node
			node = DAPI.GetNodeByID(prgCtx.DapiSess(), node)
		elseif $KPODDM.isDAPINode(node)
			nodeId = node.pId
		else
			return $KPODDM.err("Incorrect type of node")
		end

		if isError(node)
			return $KPODDM.err("Failed to get node, id %1", nodeId)
		end

		return $KPODDM.ok(node)
	end
	
	public function assoc getNodeByNickname(object prgCtx, string nickName)
		if $KPODDM.isEmpty(nickName)
			return $KPODDM.err("Failed to get node by nickname <%1>", {nickName})
		end

		string query = "select n.ID from Nickname n " +
			"join DTree dt on dt.DataID = n.ID " +
			"where n.Nickname = :A1"
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {nickName})
		if !res.ok
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err("Failed to get node by nickname %1", {nickName})
		end

		return .getNode(prgCtx, res.value[1].ID)
	end
	
	public function assoc getNodeChildren(object prgCtx, integer nodeId, dynamic subTypes = undefined, boolean recursive = false, boolean fromOwner = false)

		string query = "select DataID, SubType from DTree where "
		list params
		if fromOwner
			query += "OwnerID = :A1"
			params = {nodeId}
		else
			query += "ParentID in (:A1, :A2)"
			params = {nodeId, -nodeId}
		end

		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, params)
		if !res.ok
			return res
		end
		RecArray children = res.value

		if isDefined(subTypes)
			subTypes = $KPODDM.isInteger(subTypes) ? {subTypes} : ($KPODDM.isList(subTypes) ? subTypes : {})
		end
		list items = {}
		record child
		for child in children
			if recursive and (child.SubType in .containersSubTypes)
				res = .getNodeChildren(prgCtx, child.DataID, subTypes)
				if !res.ok
					return res
				end
				items = List.setUnion(items, res.value)
			end

			continueif $KPODDM.isNotEmpty(subTypes) and !(child.SubType in subTypes)
			items = {@items, child.DataID}
		end

		return $KPODDM.ok(items)
	end
	
	public function assoc createNewNode(object prgCtx, dynamic parentNode, string nodeName, integer subType = 144, assoc createinfo = assoc{}, boolean copyAcl = undefined, boolean withCB = true, boolean forcePermits = true)
		assoc res

		if isDefined(parentNode)
			res = $KPODDM.Utils.getNode(prgCtx, parentNode)
			if !res.ok
				return res
			end
			parentNode = res.value

			object parentLLNode = $LLIApi.LLNodeSubsystem.GetItem(parentNode.pSubType)
			if isError(parentLLNode)
				return $KPODDM.err(parentLLNode)
			end

			res = $LLIApi.NodeUtil.findDapiCtx(parentNode)
			if !res.ok
				return res
			end
			object dapiCtx = res.dapiCtx

			res = parentLLNode.isEditable(dapiCtx, parentNode, {$ReadAndAddChildren})
			boolean isEditable = res.ok

			if !isEditable and forcePermits
				object admCtx = $sscommon.Utils.getAdminPrgCtx()
				res = $KPODDM.Utils.setPermissions(admCtx, {parentNode.pid}, $ReadAndAddChildren, {prgCtx.getUserId()})
				if !res.ok
					return res
				end
				DAPI.RefreshNode(parentNode)
			end
		end

		object llNode = $LLIApi.LLNodeSubsystem.GetItem(subType)
		if isError(llNode)
			return $KPODDM.err(llNode)
		end

		boolean defaultCopyACLs = undefined
		copyAcl = isDefined(copyAcl) ? copyAcl : createinfo.copyAcl
		if withCB && isDefined(copyAcl)
			defaultCopyACLs = llNode.fCopyACLs
			llNode.fCopyACLs = copyAcl
		end

		dapisession dSession = prgCtx.dapiSess()
		dynamic result = DAPI.AllocNode(dSession)
		if isError(result)
			return $KPODDM.err(result)
		end

		dapinode newNode = result
		newNode.pName = $KPODDM.isEmpty(nodeName) ? 'New Node' : nodeName
		newNode.pSubType = subType

		if $KPODDM.isNotEmpty(createinfo, 'CatalogSetting')
			newNode.pCatalog = createinfo.CatalogSetting
		end

		createinfo.ParentUpdateAfterCreate = $KPODDM.ifNull(createinfo.ParentUpdateAfterCreate, false)
		createinfo.NoParentUpdate = $KPODDM.ifNull(createinfo.NoParentUpdate, true)

		if withCB
			res = llnode.NodeCreate(newNode, parentNode, createinfo)
			if isDefined(copyAcl)
				llNode.fCopyACLs = defaultCopyACLs
			end
			if !res.ok
				return res
			end
		else
			result = DAPI.CreateNode(newNode, parentNode)
			if IsError(result)
				return $KPODDM.err(result)
			end
		end

		return $KPODDM.ok(newNode)
	end
	
	public function assoc deleteNode(object prgCtx, dynamic node)

		assoc res = .getNode(prgCtx, node)
		if !res.ok
			return res
		end

		node = res.value

		object llNode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)

		if isError(llNode)
			return $KPODDM.err(llNode)
		end

		res = llNode.NodeDelete(node)
		return res
	end

	public function assoc deleteNodeChildren(object prgCtx, dynamic node, integer subType = undefined)

		integer nodeId = Type(node) == DAPI.DapiNodeType ? node.pId : node

		assoc res = .getNodeChildren(prgCtx, nodeId, subType)
		if !res.ok
			return res
		end

		list childrenIds = res.value

		integer childId
		for childId in childrenIds
			res = .deleteNode(prgCtx, childId)
			if !res.ok
				return res
			end
		end

		return $KPODDM.ok()
	end
	
	public function assoc setPermissions(object prgCtx, list nodes, integer permissions, list rightIds = {}, boolean assignedOnly = false, boolean merge = false, boolean add = false)
		dynamic node
		for node in nodes
			assoc res = .getNode(prgCtx, node)
			if !res.ok
				return res
			end
			node = res.value

			res = $LLIAPI.LLNode.NodeRightsGet(node)
			if !res.ok
				return res
			end
			list rights = res.Rights
			list missingRightIds = rightIds
			assoc nodeRight

			for nodeRight in rights
				continueif $KPODDM.isNotEmpty(rightIds) and !(nodeRight.rightID in rightIds)
				continueif assignedOnly and nodeRight.PermType > DAPI.PERMTYPE_ACL

				integer setPermissions = merge ? permissions | nodeRight.Permissions : permissions

				if nodeRight.Permissions == setPermissions and (!add or nodeRight.PermType == DAPI.PERMTYPE_ACL)
					missingRightIds = List.SetRemove(missingRightIds, nodeRight.RightID)
					continue
				end

				res = $LLIAPI.LLNode.NodeRightUpdate(node, nodeRight.PermType, nodeRight.RightID, setPermissions)
				if !res.ok
					return res
				end

				// Если добавляем права, то проверяем Назначеннный доступ отдельно
				if !add or nodeRight.PermType == DAPI.PERMTYPE_ACL
					missingRightIds = List.SetRemove(missingRightIds, nodeRight.RightID)
				end
			end

			if add and ($KPODDM.isEmpty(rights) or $KPODDM.isNotEmpty(missingRightIds))
				integer rId

				for rId in missingRightIds
					res = $LLIAPI.LLNode.NodeRightAdd(node, rId, permissions)
					if !res.ok
						return res
					end
				end
			end
		end

		return $KPODDM.ok()
	end
	
	public function integer convertDateToTimestamp(date d)
		return d - Date.StringToDate('01.01.1970 00:00:00', '%d.%m.%Y %H:%M:%S')
	end
	
	// TODO - not in use
	function String IncrementNameSuffix(String value)
		if $KPODDM.isEmpty(value)
			return value
		end
		
		String trimmedValue = Str.Trim(value)
		if $KPODDM.isEmpty(trimmedValue)
			return value
		end
		
		Integer openPos = Str.RChr(trimmedValue, "(")
		Integer closePos = Str.RChr(trimmedValue, ")")
		
		if $KPODDM.isNotEmpty(openPos) && $KPODDM.isNotEmpty(closePos) && closePos == Length(trimmedValue)
			String numberPartStr = trimmedValue[openPos + 1:closePos - 1]
			Integer numberPart = $KPODDM.Utils.convertValueToInteger(numberPartStr, /*force*/false).value
			
			if $KPODDM.isInteger(numberPart)
				numberPart += 1
				String baseValue = trimmedValue[1:openPos - 1]
				return baseValue + "(" + Str.ValueToString(numberPart) + ")"
			else
				return value
			end
		end
		
		return trimmedValue + " (1)"
	end
	
	function Assoc CheckUserExists(Object prgCtx, Integer UserID)
		String query = 'select ID from KUAF where ID = :A1 and Type = 0'
		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {UserID})
		if !res.ok
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err('User with id %1 not exists', UserID)
		end
		return $KPODDM.ok(true)
	end
	
	public function assoc getKuafEmail(object prgCtx, integer kuafId)
		list emails = {}
		RecArray user = UAPI.GetByID(prgCtx.USession().fSession, kuafId)
		if isError(user)
			return $KPODDM.err('Failed to get kuaf email by id %1', kuafId)
		end

		if user[1].Type == UAPI.USER
			emails = {user[1].MailAddress}
		else
			assoc res = $LLIAPI.UsersPkg.ExpandGroup(prgCtx, user[1])
			if res.ok
				record r
				for r in res.Members
					continueif $KPODDM.isEmpty(r.MailAddress)
					emails = List.setAdd(emails, r.MailAddress)
				end
			end
		end
		return $KPODDM.ok(emails)
	end
	
	public function assoc getKuafEmails(object prgCtx, list kuafIds)
		list emails = {}
		integer kuafId
		for kuafId in kuafIds
			assoc res = .getKuafEmail(prgCtx, kuafId)
			if !res.ok
				return res // continue
			end
			emails = List.setUnion(emails, res.value)
		end
		return $KPODDM.ok(emails)
	end
	
	public function assoc getKuafRecordDefinition(object prgCtx, Integer kuafId, boolean getPrivileges = false)
		string query = 'select	Birthday as "birth_date", MailAddress AS "business_email", Fax as "business_fax", ' +
								'Contact as "business_phone", CellularPhone as "cell_phone", Deleted as "deleted", ' +
								'FirstName as "first_name", Gender as "gender", GroupID as "group_id", ' +
								'HomeAddress1 as "home_address_1", HomeAddress2 as "home_address_2", HomeFax as "home_fax", ' +
								'HomePhone as "home_phone", ID as "id", LastName as "last_name", ' +
								'MiddleName as "middle_name", Name as "name", OfficeLocation as "office_location", ' +
								'Pager as "pager", PersonalEmail as "personal_email", Interests as "personal_interests", ' +
								'Favorites1 as "personal_url_1", Favorites2 as "personal_url_2", Favorites3 as "personal_url_3", ' +
								'Homepage as "personal_website", UserPrivileges as "privileges", ' +
								'TimeZone as "time_zone", Title as "title", Type as "type", LeaderID as "leader_id" ' +
						'from KUAF ' +
						'where ID = :A1 and Deleted = 0 '

		assoc res = $KPODDM.SQLUtils.execSQL(prgCtx, query, false, {kuafId})
		if !res.ok
			return res
		end
		if $KPODDM.isEmpty(res.value)
			return $KPODDM.err("Empty result for kuafId '%1'", {kuafId})
		end

		assoc definition = Assoc.FromRecord(res.value[1])
		definition.deleted = false

		if definition.type == UAPI.User
			definition.type_name = "User"
			definition.name_formatted = LLIAPI::UsersPkg.UserDisplayNameGet(prgCtx, definition.id)
			definition.photo_url = RESTAPI::RestAPIUtils.GetMemberPhotoURL(prgCtx, definition.id)
			Assoc.Delete(definition, 'leader_id')
		else
			definition.type_name = "Group"
			definition.name_formatted = definition.name
			definition.photo_url = undefined
		end
		
		if getPrivileges
			assoc privs = LLIAPI::UsersPkg.PrivsMaskToAssoc(definition.privileges)
			definition.privilege_login = privs.PrivLogin
			definition.privilege_modify_groups = privs.PrivGroups
			definition.privilege_modify_users = privs.PrivUsers
			definition.privilege_public_access = privs.PrivPermWorld
			definition.privilege_system_admin_rights = privs.PrivLivelink
			definition.privilege_user_admin_rights = privs.PrivAdmin
		end
		Assoc.Delete(definition, 'privileges')

		return $KPODDM.ok(definition)
	end
	
	// TODO - not in use
	public function assoc getNodeRights(object prgCtx, dynamic node, integer rightId = undefined, dynamic rightsData = undefined)
		prgCtx = ($KPODDM.isNotEmpty(prgCtx) && prgCtx.getUserId() == 1000) ? prgCtx : $sscommon.Utils.getAdminPrgCtx()

		if isUndefined(rightsData)
			assoc res = $KPODDM.Utils.getNode(prgCtx, node)
			if !res.ok
				return res
			end
			node = res.value

			rightsData = $LLIAPI.LLNode.NodeRightsGet(node)
		end

		if !rightsData.ok
			return $KPODDM.err([CORE.UtilsFailedGetNodeRightsErr], node.pID)
		end
		
		if $KPODDM.isEmpty(rightId)
			return $KPODDM.ok(rightsData) 
		end

		list rights = {}
		assoc right
		for right in rightsData.rights
			continueif right.RightID != rightID
			rights = {@rights, right}
		end

		return $KPODDM.ok(rights)
	end

	public function dynamic sendJSON(Dynamic context, Object obj, Dynamic res)
		string contentType = "Content-Type: application/json; charset=utf-8"
		string headerString = "Pragma: no-cache" + Web.CRLF + \
							  "Cache-Control: no-cache" + Web.CRLF + \
							  contentType + (Web.CRLF + Web.CRLF)
		
		string value
		if $KPODDM.isString(res)
			value = res
		else
			value = $WEBLL.JSONUtils.ToJSON(res)
		end

		Web.Write(context, headerString + value + (Web.CRLF + Web.CRLF))

		if Type(context) == Socket.SocketType
			Socket.Close(context)
			obj.fSocketClosed = TRUE
		end
		
		return undefined
	end
end
